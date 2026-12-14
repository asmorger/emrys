import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import gleam/list
import gleam/result
import gleam/string
import support/install.{
  Installed, install, skills_in, uninstall, where, which, wrote,
}
import support/spec.{feature}

const map = #("repository/docs/feature-map.yml", "features: []\n")

pub fn tests() {
  describe(
    "emrys skills install",
    feature("skills", [
      it(
        "skills install, profile and .claude: writes emrys-brief, emrys-plan, emrys-specify, emrys-implement, emrys-close, emrys-fast-forward, emrys-discover, emrys-survey and emrys-recover to ~/.claude/skills/emrys-<name>/SKILL.md, makes the missing folders, prints one ok line for each file and then a line that names the folder, with exit code 0, and changes nothing outside ~/.claude/skills",
        fn() {
          install([], "repository", [Ok("profile"), Ok(".claude")])
          |> should
          |> be_equal(Installed(
            seen: where <> "profile\n" <> which <> ".claude\n",
            text: wrote("home/.claude/skills")
              <> "\nThe skills of emrys are in <root>/home/.claude/skills",
            exit_code: 0,
            files: skills_in("home/.claude/skills") |> sorted,
          ))
          |> or_fail_with(
            "the five skills should be in ~/.claude/skills, and nothing else",
          )
        },
      ),
      it(
        "skills install, project and .agents, at the root of a repository: writes the nine skills to ./.agents/skills/emrys-<name>/SKILL.md in the current folder, with the output of the profile and exit code 0, and commits nothing",
        fn() {
          // The test fails at any call of git.
          install([map], "repository", [Ok("2"), Ok("1")])
          |> should
          |> be_equal(Installed(
            seen: where <> "2\n" <> which <> "1\n",
            text: wrote("repository/.agents/skills")
              <> "\nThe skills of emrys are in <root>/repository/.agents/skills",
            exit_code: 0,
            files: [map, ..skills_in("repository/.agents/skills")] |> sorted,
          ))
          |> or_fail_with(
            "the five skills should be in the .agents/skills of the current folder",
          )
        },
      ),
      it(
        "skills install, project, in the subfolder repo/app of a repository: writes the nine skills to repo/app/.agents/skills, the current folder, and not to the root of the repository",
        fn() {
          let installed =
            install([map], "repository/app", [Ok("project"), Ok(".agents")])
          #(installed.files, installed.exit_code)
          |> should
          |> be_equal(#(
            [map, ..skills_in("repository/app/.agents/skills")] |> sorted,
            0,
          ))
          |> or_fail_with(
            "the skills should be in repository/app/.agents/skills",
          )
        },
      ),
      it(
        "skills install, emrys-brief/SKILL.md already the same as the skill of emrys: keeps it and prints \"ok    unchanged\" for it, with exit code 0",
        fn() {
          let assert [brief, ..] = skills_in("home/.claude/skills")
          let installed = install([brief], "repository", [Ok("1"), Ok("2")])
          #(first_line(installed.text), installed.exit_code)
          |> should
          |> be_equal(#(
            "ok    unchanged <root>/home/.claude/skills/emrys-brief/SKILL.md",
            0,
          ))
          |> or_fail_with(
            "the same skill should be unchanged, with no question",
          )
        },
      ),
      it(
        "skills install, emrys-brief/SKILL.md different from the skill of emrys, and the answer y to \"replace it? (y/N)\": writes the skill of emrys, with exit code 0",
        fn() {
          let installed =
            install(
              [#("home/.claude/skills/emrys-brief/SKILL.md", "my own brief\n")],
              "repository",
              [Ok("1"), Ok("2"), Ok("y")],
            )
          #(installed.seen, installed.files, installed.exit_code)
          |> should
          |> be_equal(#(
            where
              <> "1\n"
              <> which
              <> "2\n<root>/home/.claude/skills/emrys-brief/SKILL.md is different from the skill of emrys.\nReplace it? (y/N): y\n",
            skills_in("home/.claude/skills") |> sorted,
            0,
          ))
          |> or_fail_with("the answer y should replace the file")
        },
      ),
      it(
        "skills install, emrys-brief/SKILL.md different from the skill of emrys, and the answer n or an empty answer to \"replace it? (y/N)\": keeps the file, prints \"kept\" for it, and installs the next skill, with exit code 0",
        fn() {
          let own = #("home/.claude/skills/emrys-brief/SKILL.md", "my own\n")
          let assert [_, ..others] = skills_in("home/.claude/skills")
          list.map(["n", ""], fn(answer) {
            let installed =
              install([own], "repository", [Ok("1"), Ok("2"), Ok(answer)])
            #(first_line(installed.text), installed.files, installed.exit_code)
          })
          |> should
          |> be_equal(list.repeat(
            #(
              "kept  <root>/home/.claude/skills/emrys-brief/SKILL.md",
              [own, ..others] |> sorted,
              0,
            ),
            2,
          ))
          |> or_fail_with("n and an empty answer should keep the file")
        },
      ),
      it(
        "skills install, a folder brief with no prefix at the target: does not touch it, does not name it, and installs emrys-brief next to it, with exit code 0",
        fn() {
          let other = #("home/.claude/skills/brief/SKILL.md", "another brief\n")
          let installed = install([other], "repository", [Ok("1"), Ok("2")])
          installed
          |> should
          |> be_equal(
            Installed(
              ..installed,
              text: wrote("home/.claude/skills")
                <> "\nThe skills of emrys are in <root>/home/.claude/skills",
              exit_code: 0,
              files: [other, ..skills_in("home/.claude/skills")] |> sorted,
            ),
          )
          |> or_fail_with("the folder brief should stay, and not be named")
        },
      ),
      it(
        "skills install, the answer 3 or home to a question: says that the answer is not one of the choices, lists the choices, and asks the same question again; nothing is written before both questions have an answer",
        fn() {
          let installed =
            install([], "repository", [
              Ok("3"),
              Ok("home"),
              Ok("1"),
              Ok("home"),
              Error(Nil),
            ])
          #(installed.seen, installed.files, installed.exit_code)
          |> should
          |> be_equal(#(
            where
              <> "3\n\"3\" is not one of the choices: 1, profile, 2, project.\n"
              <> where
              <> "home\n\"home\" is not one of the choices: 1, profile, 2, project.\n"
              <> where
              <> "1\n"
              <> which
              <> "home\n\"home\" is not one of the choices: 1, .agents, 2, .claude.\n"
              <> which
              <> "^D\n",
            [],
            1,
          ))
          |> or_fail_with("a wrong answer should ask again, and write nothing")
        },
      ),
      it(
        "skills install, an empty answer or the end of input (Ctrl-D) to the question of the place or of the folder: writes nothing, with exit code 1",
        fn() {
          [
            [Ok("")],
            [Error(Nil)],
            [Ok("1"), Ok("")],
            [Ok("1"), Error(Nil)],
          ]
          |> list.map(fn(answers) {
            let installed = install([], "repository", answers)
            #(installed.text, installed.files, installed.exit_code)
          })
          |> should
          |> be_equal(list.repeat(
            #("FAIL  No answer: nothing is written.", [], 1),
            4,
          ))
          |> or_fail_with("no answer should write nothing")
        },
      ),
      it(
        "skills install, profile and .claude: writes emrys-discover as the seventh skill, to ~/.claude/skills/emrys-discover/SKILL.md, after emrys-fast-forward, and skills remove removes it with the other eight",
        fn() {
          let installed =
            install([], "repository", [Ok("profile"), Ok(".claude")])
          let uninstalled =
            uninstall(installed.files, "repository", [
              Ok("profile"),
              Ok(".claude"),
            ])
          #(
            string.split(installed.text, "\n") |> list.drop(5) |> list.take(2),
            list.key_find(
              installed.files,
              "home/.claude/skills/emrys-discover/SKILL.md",
            )
              |> result.is_ok,
            string.split(uninstalled.text, "\n")
              |> list.filter(string.starts_with(_, "ok    removed")),
            uninstalled.files,
          )
          |> should
          |> be_equal(
            #(
              [
                "ok    wrote <root>/home/.claude/skills/emrys-fast-forward/SKILL.md",
                "ok    wrote <root>/home/.claude/skills/emrys-discover/SKILL.md",
              ],
              True,
              list.map(
                [
                  "emrys-brief", "emrys-plan", "emrys-specify",
                  "emrys-implement", "emrys-close", "emrys-fast-forward",
                  "emrys-discover", "emrys-survey", "emrys-recover",
                ],
                fn(name) { "ok    removed <root>/home/.claude/skills/" <> name },
              ),
              [],
            ),
          )
          |> or_fail_with(
            "emrys-discover should be the seventh skill, and uninstall should remove it",
          )
        },
      ),
    ]),
  )
}

fn sorted(files: List(#(String, String))) -> List(#(String, String)) {
  list.sort(files, fn(a, b) { string.compare(a.0, b.0) })
}

fn first_line(text: String) -> String {
  case string.split_once(text, "\n") {
    Ok(#(line, _)) -> line
    Error(Nil) -> text
  }
}
