import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/starting_files
import gleam/list
import gleam/string
import support/init.{Runs, in_new_folder}
import support/spec.{feature}

const wrote =
  "ok    wrote docs/feature-map.yml
ok    wrote templates/brief.md
ok    wrote templates/record.md
ok    wrote templates/finding.md
ok    wrote templates/discovery.md
ok    wrote templates/foundation-stack.md
ok    wrote templates/foundation-project.md
ok    wrote templates/report.html
ok    wrote tools/settings.env
ok    wrote docs/briefs/.gitkeep
ok    wrote docs/findings/.gitkeep
ok    wrote docs/discovery/.gitkeep
ok    wrote AGENTS.md
Next: emrys ready"

/// Each starting file, with its text, by its path.
fn started() -> List(#(String, String)) {
  [
    #("AGENTS.md", starting_files.agents),
    #("docs/briefs/.gitkeep", ""),
    #("docs/discovery/.gitkeep", ""),
    #("docs/feature-map.yml", starting_files.map),
    #("docs/findings/.gitkeep", ""),
    #("templates/brief.md", starting_files.brief),
    #("templates/discovery.md", starting_files.discovery),
    #("templates/finding.md", starting_files.finding),
    #("templates/foundation-project.md", starting_files.foundation_project),
    #("templates/foundation-stack.md", starting_files.foundation_stack),
    #("templates/record.md", starting_files.record),
    #("templates/report.html", starting_files.report),
    #("tools/settings.env", starting_files.settings),
  ]
}

fn result(outcome: cli.Outcome) -> #(String, Int) {
  case outcome {
    cli.Answer(text:) | cli.Report(text:) | cli.Refusal(text:) -> #(
      text,
      cli.exit_code(outcome),
    )
  }
}

pub fn tests() {
  describe(
    "The start of a root of emrys",
    feature("init", [
      it(
        "init, in an empty folder: writes docs/feature-map.yml, templates/brief.md, templates/record.md, templates/finding.md, templates/discovery.md, templates/foundation-stack.md, templates/foundation-project.md, templates/report.html, tools/settings.env, docs/briefs/.gitkeep, docs/findings/.gitkeep, docs/discovery/.gitkeep and AGENTS.md, with one ok line for each file, then \"Next: emrys ready\", with exit code 0",
        fn() {
          let Runs(outcomes:, files:) = in_new_folder([], [["init"]])
          #(list.map(outcomes, result), files)
          |> should
          |> be_equal(#([#(wrote, 0)], started()))
          |> or_fail_with("init should write each starting file")
        },
      ),
      it(
        "init, then brief new first-change: creates docs/briefs/first-change.md from the template that init wrote",
        fn() {
          let Runs(outcomes:, files:) =
            in_new_folder([], [["init"], ["brief", "new", "first-change"]])
          let assert [_, created] = outcomes
          let assert Ok(brief) =
            list.key_find(files, "docs/briefs/first-change.md")
          #(
            result(created),
            string.starts_with(brief, "# Brief: first-change\n"),
            string.contains(brief, "<!-- PART 1: INTENT."),
          )
          |> should
          |> be_equal(#(
            #(
              "ok    created docs/briefs/first-change.md\n      Next: the Product Owner writes Part 1 with the skill emrys-brief.",
              0,
            ),
            True,
            True,
          ))
          |> or_fail_with("brief new should create the brief from the template")
        },
      ),
      it(
        "init, then map check: passes with \"docs/feature-map.yml (0 features, 0 now)\"",
        fn() {
          let Runs(outcomes:, ..) =
            in_new_folder([], [["init"], ["map", "check"]])
          list.map(outcomes, result)
          |> list.drop(1)
          |> should
          |> be_equal([#("ok    docs/feature-map.yml (0 features, 0 now)", 0)])
          |> or_fail_with("the map that init wrote should pass")
        },
      ),
      it(
        "init, then ready: no line asks for the map, the templates or the settings file, and the todo lines name git when the folder is not a git repository, the specifications, the adapters, the records and the architecture model, and the gate is not run",
        fn() {
          let Runs(outcomes:, ..) = in_new_folder([], [["init"], ["ready"]])
          list.map(outcomes, result)
          |> list.drop(1)
          |> should
          |> be_equal([
            #(
              "The repository\nok    git is installed\ntodo  This folder is not a git repository. Run: git init -b main\ntodo  No commit on a branch named main.\nThe specifications\ntodo  No specification file in specs/test/core or specs/test/command.\nThe adapters\ntodo  tools/settings.env has no ENGINE_ADAPTER.\ntodo  tools/settings.env has no CLIENT_ADAPTER.\nThe records\ntodo  docs/records/engine has no record.\ntodo  No record in docs/records/engine says how to write a feature id and a pending specification. The skill emrys-specify needs it.\ntodo  docs/records/client has no record.\ntodo  No record in docs/records/client says how to write a feature id and a pending specification. The skill emrys-specify needs it.\nThe architecture model\ntodo  docs/architecture has no file of the architecture model. Write the model, or set MODEL_DIR in tools/settings.env.\nThe gate\n      The gate is not run until the items above are complete.\n\n10 item(s) to do.",
              1,
            ),
          ])
          |> or_fail_with(
            "ready should list only the technical foundation and git",
          )
        },
      ),
      it(
        "init, in a folder that has docs/feature-map.yml: refused with \"docs/feature-map.yml exists: this folder is a root of emrys already.\", writes nothing, with exit code 1",
        fn() {
          let map = #("docs/feature-map.yml", "features: []\n")
          let Runs(outcomes:, files:) = in_new_folder([map], [["init"]])
          #(list.map(outcomes, result), files)
          |> should
          |> be_equal(
            #(
              [
                #(
                  "FAIL  docs/feature-map.yml exists: this folder is a root of emrys already.",
                  1,
                ),
              ],
              [map],
            ),
          )
          |> or_fail_with("init should write nothing in a root")
        },
      ),
      it(
        "init, in a folder with templates/brief.md of the team and no map: writes the other files, and says \"kept templates/brief.md\", whose text does not change",
        fn() {
          let team = #("templates/brief.md", "# The brief of the team\n")
          let Runs(outcomes:, files:) = in_new_folder([team], [["init"]])
          #(list.map(outcomes, result), files)
          |> should
          |> be_equal(#(
            [
              #(
                string.replace(
                  wrote,
                  "ok    wrote templates/brief.md",
                  "kept  templates/brief.md",
                ),
                0,
              ),
            ],
            list.key_set(started(), team.0, team.1),
          ))
          |> or_fail_with("init should keep the template of the team")
        },
      ),
      it(
        "init, in an empty folder: also writes AGENTS.md, with the line \"ok    wrote AGENTS.md\". The file has the title \"Agent instructions\", and between the lines <!-- emrys:start --> and <!-- emrys:end --> the heading \"emrys\", the two sentences \"This repository uses emrys, a process where agents type and people approve.\" and \"Before the first command of emrys, run `emrys help --agent`, and read what it prints. Do not guess a command or an option.\", and seven rules that start with: \"New or changed behavior starts with a brief, not with code.\", \"A defect, or a change with no new behavior, needs no brief.\", \"To continue work, ask emrys.\", \"Read the skill of a step before you do the step.\", \"A person decides, and you type.\", \"Run `emrys check` after each small step.\" and \"When a command, a skill or a rule is wrong, record a finding\"",
        fn() {
          let Runs(outcomes:, files:) = in_new_folder([], [["init"]])
          #(
            list.map(outcomes, fn(outcome) {
              string.contains(result(outcome).0, "\nok    wrote AGENTS.md\n")
            }),
            list.key_find(files, "AGENTS.md"),
          )
          |> should
          |> be_equal(#(
            [True],
            Ok(
              "# Agent instructions\n\n<!-- emrys:start -->\n<!-- emrys writes this section again: run \"emrys agents sync\". Write your own text outside it. -->\n## emrys\n\nThis repository uses emrys, a process where agents type and people approve.\n\nBefore the first command of emrys, run `emrys help --agent`, and read what it prints. Do not guess a command or an option.\n\n- **New or changed behavior starts with a brief, not with code.** Use the skill emrys-brief. Write no code for it before its brief has the status `specified`.\n- **A defect, or a change with no new behavior, needs no brief.**\n- **To continue work, ask emrys.** Run `emrys brief next <name>`, or `emrys map next` with no name, and do what it prints.\n- **Read the skill of a step before you do the step.** Each skill ends with one question for a person. Stop there.\n- **A person decides, and you type.** Type a status, a non-goal or an approval only on the explicit word of that person, and name them.\n- **Run `emrys check` after each small step.** Do not continue with a failed check.\n- **When a command, a skill or a rule is wrong, record a finding** with `emrys finding new <name>`. Do not go around it.\n<!-- emrys:end -->\n",
            ),
          ))
          |> or_fail_with("init should write the instructions of an agent")
        },
      ),
      it(
        "init, in a folder with an AGENTS.md of the team and no map: says \"kept  AGENTS.md\", its text does not change, and below that line: Run \"emrys agents sync\" to add the section of emrys to AGENTS.md.",
        fn() {
          let team = #("AGENTS.md", "# The instructions of the team\n")
          let Runs(outcomes:, files:) = in_new_folder([team], [["init"]])
          #(list.map(outcomes, result), files)
          |> should
          |> be_equal(#(
            [
              #(
                string.replace(
                  wrote,
                  "ok    wrote AGENTS.md",
                  "kept  AGENTS.md\n      Run \"emrys agents sync\" to add the section of emrys to AGENTS.md.",
                ),
                0,
              ),
            ],
            list.key_set(started(), team.0, team.1),
          ))
          |> or_fail_with("init should keep the instructions of the team")
        },
      ),
      it(
        "init, in an empty folder: also writes templates/discovery.md and docs/discovery/.gitkeep, with the lines \"ok    wrote templates/discovery.md\" and \"ok    wrote docs/discovery/.gitkeep\"",
        fn() {
          let Runs(outcomes:, files:) = in_new_folder([], [["init"]])
          let assert [outcome] = outcomes
          let #(text, _) = result(outcome)
          #(
            list.filter(string.split(text, "\n"), string.contains(
              _,
              "discovery",
            )),
            list.key_find(files, "templates/discovery.md"),
            list.key_find(files, "docs/discovery/.gitkeep"),
          )
          |> should
          |> be_equal(#(
            [
              "ok    wrote templates/discovery.md",
              "ok    wrote docs/discovery/.gitkeep",
            ],
            Ok(starting_files.discovery),
            Ok(""),
          ))
          |> or_fail_with("init should write the files of the discovery notes")
        },
      ),
      it(
        "init, in an empty folder: also writes templates/foundation-stack.md and templates/foundation-project.md, with the lines \"ok    wrote templates/foundation-stack.md\" and \"ok    wrote templates/foundation-project.md\", and writes no checklist: emrys ready after it has no section of the foundation",
        fn() {
          let Runs(outcomes:, files:) = in_new_folder([], [["init"]])
          let assert [outcome] = outcomes
          let #(text, _) = result(outcome)
          #(
            list.filter(string.split(text, "\n"), string.contains(
              _,
              "foundation",
            )),
            list.filter(files, fn(file) {
              string.starts_with(file.0, "docs/foundation")
            }),
            list.key_find(files, "templates/foundation-stack.md"),
            list.key_find(files, "templates/foundation-project.md"),
          )
          |> should
          |> be_equal(#(
            [
              "ok    wrote templates/foundation-stack.md",
              "ok    wrote templates/foundation-project.md",
            ],
            [],
            Ok(starting_files.foundation_stack),
            Ok(starting_files.foundation_project),
          ))
          |> or_fail_with(
            "init should write the two templates and no checklist",
          )
        },
      ),
      it(
        "init, in an empty folder: also writes templates/report.html, with the line \"ok    wrote templates/report.html\"",
        fn() {
          let Runs(outcomes:, files:) = in_new_folder([], [["init"]])
          let assert [outcome] = outcomes
          let #(text, _) = result(outcome)
          #(
            list.filter(string.split(text, "\n"), string.contains(_, "report")),
            list.key_find(files, "templates/report.html"),
          )
          |> should
          |> be_equal(#(
            ["ok    wrote templates/report.html"],
            Ok(starting_files.report),
          ))
          |> or_fail_with("init should write the template of the report")
        },
      ),
      it("init now: refused with \"Use: emrys init\", with exit code 2", fn() {
        let Runs(outcomes:, files:) = in_new_folder([], [["init", "now"]])
        #(list.map(outcomes, result), files)
        |> should
        |> be_equal(#([#("Use: emrys init", 2)], []))
        |> or_fail_with("init takes no word")
      }),
    ]),
  )
}
