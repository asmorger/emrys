import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/list
import support/init.{Runs, in_new_folder}
import support/spec.{feature}

const map = #("docs/feature-map.yml", "features: []\n")

/// The section of emrys, as each specification reads it.
const section =
  "<!-- emrys:start -->\n<!-- emrys writes this section again: run \"emrys agents sync\". Write your own text outside it. -->\n## emrys\n\nThis repository uses emrys, a process where agents type and people approve.\n\nBefore the first command of emrys, run `emrys help --agent`, and read what it prints. Do not guess a command or an option.\n\n- **New or changed behavior starts with a brief, not with code.** Use the skill emrys-brief. Write no code for it before its brief has the status `specified`.\n- **A defect, or a change with no new behavior, needs no brief.**\n- **To continue work, ask emrys.** Run `emrys brief next <name>`, or `emrys map next` with no name, and do what it prints.\n- **Read the skill of a step before you do the step.** Each skill ends with one question for a person. Stop there.\n- **A person decides, and you type.** Type a status, a non-goal or an approval only on the explicit word of that person, and name them.\n- **Run `emrys check` after each small step.** Do not continue with a failed check.\n- **When a command, a skill or a rule is wrong, record a finding** with `emrys finding new <name>`. Do not go around it.\n<!-- emrys:end -->\n"

/// The section as the version before the rules wrote it: the two sentences only.
const section_of_two_sentences =
  "<!-- emrys:start -->\n<!-- emrys writes this section again: run \"emrys agents sync\". Write your own text outside it. -->\nThis repository uses emrys, a process where agents type and people approve.\n\nBefore the first command of emrys, run `emrys help --agent`, and read what it prints. Do not guess a command or an option.\n<!-- emrys:end -->\n"

const team =
  "# The instructions of the team\n\nRun the tests before each commit.\n"

pub fn tests() {
  describe(
    "emrys agents sync",
    feature("init", [
      it(
        "agents sync, in a root with no AGENTS.md: writes AGENTS.md with the title \"Agent instructions\", then between the lines <!-- emrys:start --> and <!-- emrys:end --> the heading \"emrys\", the two sentences and the seven rules, and says \"wrote AGENTS.md\", with exit code 0",
        fn() {
          sync([])
          |> should
          |> be_equal(#(
            #("ok    wrote AGENTS.md", 0),
            Ok("# Agent instructions\n\n" <> section),
          ))
          |> or_fail_with("the file should have the title and the section")
        },
      ),
      it(
        "agents sync, an AGENTS.md of the team with no marks: adds the section at the end of the file, each other line stays as it was, and says that it added the section of emrys, with exit code 0",
        fn() {
          sync([#("AGENTS.md", team)])
          |> should
          |> be_equal(#(
            #("ok    added the section of emrys to AGENTS.md", 0),
            Ok(team <> "\n" <> section),
          ))
          |> or_fail_with("the section should be after the text of the team")
        },
      ),
      it(
        "agents sync, the section is already that of this version: writes nothing, and says \"unchanged AGENTS.md\", with exit code 0",
        fn() {
          let file = team <> "\n" <> section <> "\nMore text of the team.\n"
          sync([#("AGENTS.md", file)])
          |> should
          |> be_equal(#(#("ok    unchanged AGENTS.md", 0), Ok(file)))
          |> or_fail_with("a section of this version should stay")
        },
      ),
      it(
        "agents sync, the text between the marks is old, or a person changed it: replaces it, says that it replaced the section of emrys, and each line outside the marks stays as it was",
        fn() {
          let after = "\nMore text of the team.\n"
          let old =
            "<!-- emrys:start -->\nRun emrys feature specs, and a line of a person.\n<!-- emrys:end -->\n"
          sync([#("AGENTS.md", team <> "\n" <> old <> after)])
          |> should
          |> be_equal(#(
            #("ok    replaced the section of emrys in AGENTS.md", 0),
            Ok(team <> "\n" <> section <> after),
          ))
          |> or_fail_with("only the lines between the marks should change")
        },
      ),
      it(
        "agents sync, an AGENTS.md whose section of emrys has the two sentences only, as an older version wrote it: replaces the section with the heading \"emrys\", the two sentences and the seven rules, says that it replaced the section of emrys, and each line outside the marks stays as it was",
        fn() {
          let after = "\nMore text of the team.\n"
          sync([
            #("AGENTS.md", team <> "\n" <> section_of_two_sentences <> after),
          ])
          |> should
          |> be_equal(#(
            #("ok    replaced the section of emrys in AGENTS.md", 0),
            Ok(team <> "\n" <> section <> after),
          ))
          |> or_fail_with("the section of two sentences should be replaced")
        },
      ),
      it(
        "agents sync, an AGENTS.md of the team with its own heading \"emrys\" and no marks: does not change the heading of the team, and adds the section at the end, so the file has two headings \"emrys\"",
        fn() {
          let own = "# The team\n\n## emrys\n\nWe use emrys for each feature.\n"
          sync([#("AGENTS.md", own)])
          |> should
          |> be_equal(#(
            #("ok    added the section of emrys to AGENTS.md", 0),
            Ok(own <> "\n" <> section),
          ))
          |> or_fail_with("the heading of the team should stay")
        },
      ),
      it(
        "agents sync, an AGENTS.md with a start mark and no end mark, or with two sections of emrys: changes nothing, names the line of the mark, and fails with exit code 1",
        fn() {
          let no_end = team <> "<!-- emrys:start -->\nA text.\n"
          let two = section <> team <> section
          #(sync([#("AGENTS.md", no_end)]), sync([#("AGENTS.md", two)]))
          |> should
          |> be_equal(#(
            #(
              #(
                "FAIL  AGENTS.md, line 4: the mark <!-- emrys:start --> has no <!-- emrys:end --> after it. emrys changed nothing. Correct the marks, and run emrys agents sync again.",
                1,
              ),
              Ok(no_end),
            ),
            #(
              #(
                "FAIL  AGENTS.md, line 20: a second section of emrys starts here. A file has one section. emrys changed nothing. Correct the marks, and run emrys agents sync again.",
                1,
              ),
              Ok(two),
            ),
          ))
          |> or_fail_with("marks that are not one section should be a fault")
        },
      ),
      it(
        "agents sync, an AGENTS.md that is exactly the file that an older emrys init wrote, the title and the two sentences with no marks: writes it again with the marks and the section of this version, and the two sentences are there one time",
        fn() {
          sync([
            #(
              "AGENTS.md",
              "# Agent instructions\n\nThis repository uses emrys, a process where agents type and people approve.\n\nBefore the first command of emrys, run `emrys help --agent`, and read what it prints. Do not guess a command or an option.\n",
            ),
          ])
          |> should
          |> be_equal(#(
            #(
              "ok    wrote AGENTS.md again, with the marks of the section of emrys",
              0,
            ),
            Ok("# Agent instructions\n\n" <> section),
          ))
          |> or_fail_with("the old file should get the marks, and no copy")
        },
      ),
      it(
        "agents sync, in a folder that is not a root of emrys: writes nothing, fails with exit code 1, and names emrys init",
        fn() {
          let Runs(outcomes:, files:) =
            in_new_folder([#("AGENTS.md", team)], [["agents", "sync"]])
          #(list.map(outcomes, result), files)
          |> should
          |> be_equal(
            #(
              [
                #(
                  "FAIL  docs/feature-map.yml does not exist: this folder is not a root of emrys. Start one with: emrys init",
                  1,
                ),
              ],
              [#("AGENTS.md", team)],
            ),
          )
          |> or_fail_with("outside a root, nothing should be written")
        },
      ),
    ]),
  )
}

/// Run `emrys agents sync` in a new root with these files: what it said, and
/// the AGENTS.md after the run.
fn sync(
  before: List(#(String, String)),
) -> #(#(String, Int), Result(String, Nil)) {
  let Runs(outcomes:, files:) =
    in_new_folder([map, ..before], [["agents", "sync"]])
  let assert [outcome] = outcomes
  #(result(outcome), list.key_find(files, "AGENTS.md"))
}

fn result(outcome: cli.Outcome) -> #(String, Int) {
  case outcome {
    cli.Answer(text:) | cli.Report(text:) | cli.Refusal(text:) -> #(
      text,
      cli.exit_code(outcome),
    )
  }
}
