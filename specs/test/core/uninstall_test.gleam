import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import gleam/list
import gleam/string
import support/install.{
  Uninstalled, removed, skills_in, uninstall, where_are, which,
}
import support/spec.{feature}

const skills = "home/.claude/skills"

const settings = #("home/.claude/settings.json", "{}\n")

pub fn tests() {
  describe(
    "emrys skills remove",
    feature("skills", [
      it(
        "skills remove, profile and .claude, the nine skills the same as the skills of emrys: removes the nine folders ~/.claude/skills/emrys-<name>, prints one ok line for each removed skill and then a line that names the folder, with exit code 0, and changes nothing outside those nine folders",
        fn() {
          uninstall([settings, ..skills_in(skills)], "repository", [
            Ok("profile"),
            Ok(".claude"),
          ])
          |> should
          |> be_equal(
            Uninstalled(
              seen: where_are <> "profile\n" <> which <> ".claude\n",
              text: removed(skills)
                <> "\nThe skills of emrys are removed from <root>/home/.claude/skills",
              exit_code: 0,
              files: [settings],
              folders: ["home", "home/.claude", skills, "repository"],
            ),
          )
          |> or_fail_with(
            "the five folders should be removed, and nothing else",
          )
        },
      ),
      it(
        "skills remove, emrys-brief/SKILL.md different from the skill of emrys: asks \"remove it? (y/N)\"; with y, removes the folder; with n or an empty answer, keeps it, prints \"kept\" for it, and goes on with the next skill; exit code 0",
        fn() {
          let own = #(skills <> "/emrys-brief/SKILL.md", "my own brief\n")
          let assert [_, ..others] = skills_in(skills)
          list.map(["y", "n", ""], fn(answer) {
            let uninstalled =
              uninstall([own, ..others], "repository", [
                Ok("1"),
                Ok("2"),
                Ok(answer),
              ])
            #(
              first_line(uninstalled.seen, where_are <> "1\n" <> which <> "2\n"),
              first_line(uninstalled.text, ""),
              uninstalled.files,
              uninstalled.exit_code,
            )
          })
          |> should
          |> be_equal([
            #(
              "<root>/home/.claude/skills/emrys-brief/SKILL.md is different from the skill of emrys.",
              "ok    removed <root>/home/.claude/skills/emrys-brief",
              [],
              0,
            ),
            #(
              "<root>/home/.claude/skills/emrys-brief/SKILL.md is different from the skill of emrys.",
              "kept  <root>/home/.claude/skills/emrys-brief",
              [own],
              0,
            ),
            #(
              "<root>/home/.claude/skills/emrys-brief/SKILL.md is different from the skill of emrys.",
              "kept  <root>/home/.claude/skills/emrys-brief",
              [own],
              0,
            ),
          ])
          |> or_fail_with(
            "y should remove the changed skill, and n or no answer keep it",
          )
        },
      ),
      it(
        "skills remove, the folder emrys-brief holds another file next to SKILL.md: removes only SKILL.md, keeps the folder and the other file, and says that the folder was kept because it holds other files, with exit code 0",
        fn() {
          let notes = #(skills <> "/emrys-brief/notes.md", "my notes\n")
          let uninstalled =
            uninstall([notes, ..skills_in(skills)], "repository", [
              Ok("1"),
              Ok("2"),
            ])
          #(
            string.split(uninstalled.text, "\n") |> list.take(2),
            uninstalled.files,
            list.contains(uninstalled.folders, skills <> "/emrys-brief"),
            uninstalled.exit_code,
          )
          |> should
          |> be_equal(#(
            [
              "ok    removed <root>/home/.claude/skills/emrys-brief/SKILL.md",
              "kept  <root>/home/.claude/skills/emrys-brief: the folder holds other files",
            ],
            [notes],
            True,
            0,
          ))
          |> or_fail_with(
            "only SKILL.md should go, and the folder with notes.md stay",
          )
        },
      ),
      it(
        "skills remove, no skill of emrys in the chosen folder: removes nothing, says that the folder (named) has no skill of emrys, with exit code 0",
        fn() {
          let other = #(skills <> "/brief/SKILL.md", "another brief\n")
          let uninstalled = uninstall([other], "repository", [Ok("1"), Ok("2")])
          #(uninstalled.text, uninstalled.files, uninstalled.exit_code)
          |> should
          |> be_equal(#(
            "ok    No skill of emrys is in <root>/home/.claude/skills",
            [other],
            0,
          ))
          |> or_fail_with("with no skill of emrys, nothing should change")
        },
      ),
      it(
        "skills remove, the skills folder is empty after the nine are removed: keeps the empty skills folder and its parents, with exit code 0",
        fn() {
          let uninstalled =
            uninstall(skills_in("repository/.agents/skills"), "repository", [
              Ok("project"),
              Ok(".agents"),
            ])
          #(uninstalled.files, uninstalled.folders, uninstalled.exit_code)
          |> should
          |> be_equal(#(
            [],
            ["repository", "repository/.agents", "repository/.agents/skills"],
            0,
          ))
          |> or_fail_with("the empty folder skills should stay")
        },
      ),
      it(
        "skills remove, an empty answer or the end of input (Ctrl-D) to the question of the place or of the folder: removes nothing, with exit code 1",
        fn() {
          let before = skills_in(skills) |> sorted
          [
            [Ok("")],
            [Error(Nil)],
            [Ok("1"), Ok("")],
            [Ok("1"), Error(Nil)],
          ]
          |> list.map(fn(answers) {
            let uninstalled = uninstall(before, "repository", answers)
            #(uninstalled.text, uninstalled.files, uninstalled.exit_code)
          })
          |> should
          |> be_equal(list.repeat(
            #("FAIL  No answer: nothing is removed.", before, 1),
            4,
          ))
          |> or_fail_with("no answer should remove nothing")
        },
      ),
    ]),
  )
}

/// The first line of a text, after this start.
fn first_line(text: String, start: String) -> String {
  let assert Ok(line) =
    string.replace(text, start, "") |> string.split("\n") |> list.first
  line
}

fn sorted(files: List(#(String, String))) -> List(#(String, String)) {
  list.sort(files, fn(a, b) { string.compare(a.0, b.0) })
}
