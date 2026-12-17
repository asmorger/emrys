//// emrys.toml is the one settings file (engine record 0048).

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Report}
import emrys/files.{Files} as _
import emrys/init
import emrys/paths
import emrys/settings
import emrys/skill_texts
import emrys/stack_templates
import gleam/list
import gleam/option.{Some}
import gleam/result
import gleam/string
import support/files.{files} as _
import support/init.{Runs, in_new_folder} as _
import support/spec.{feature}

const old_path = "tools/settings.env"

const stopped =
  "FAIL  emrys does not read tools/settings.env. Run \"emrys settings migrate\": it writes emrys.toml."

/// The names of the old file that a text of emrys could have.
const old_names = [
  "NOW_LIMIT", "PO_LOAD_LIMIT", "BRIEF_LIMIT", "REQUIRE_TICKET",
  "CONTRACT_COMPARE", "PULL_REQUESTS", "CREATE_TICKETS", "HAND_OFF",
  "BRANCH_PREFIX", "TICKET_SYSTEM", "TICKET_STATUS", "TICKET_STATE", "MODEL_DIR",
  "TESTS_STACK", "STACKS", "TRACKERS", "_DIR=", "_ADAPTER=", "_FEATURE_ID",
  "_SPEC_FILES", "_INSTALL=", "GATE=",
]

/// A root with only the old file, and the draft brief x.
fn old() -> List(#(String, String)) {
  [
    #(
      "docs/feature-map.yml",
      "features:\n  - id: a\n    name: A\n    horizon: now\n",
    ),
    #("docs/briefs/x.md", "# Brief: x\n\nStatus: draft\nFeature: a\n"),
    #(old_path, "PULL_REQUESTS=yes\n"),
  ]
}

/// The settings with one name for the repository that have no note above
/// them. Two settings can share one note.
fn with_no_note(text: String) -> List(String) {
  string.split(text, "\n\n")
  |> list.filter(fn(block) {
    case string.split(block, "\n") {
      [first, ..] -> string.ends_with(first, " =")
      [] -> False
    }
  })
}

pub fn tests() {
  describe(
    "One settings file",
    feature("settings-file", [
      it(
        "check, in a root with tools/settings.env and no emrys.toml: \"FAIL  emrys does not read tools/settings.env. Run \"emrys settings migrate\": it writes emrys.toml.\", with exit code 1",
        fn() {
          cli.run(["check"], files(old()))
          |> should
          |> be_equal(Report(stopped))
          |> or_fail_with("the check should name the migration")
        },
      ),
      it(
        "brief advance x --by P, for the draft x in a root with PULL_REQUESTS=yes in tools/settings.env and no emrys.toml: the fault that names \"emrys settings migrate\", with exit code 1, the brief stays a draft, and emrys does not start git",
        fn() {
          // A write or a start of git stops this test.
          cli.run(
            ["brief", "advance", "x", "--by", "P"],
            Files(..files(old()), git: fn(words) {
              panic as { "git " <> string.join(words, " ") }
            }),
          )
          |> should
          |> be_equal(Report(stopped))
          |> or_fail_with("no decision should run with the defaults")
        },
      ),
      it(
        "help, version and settings migrate, in a root with tools/settings.env and no emrys.toml: each one runs, with exit code 0",
        fn() {
          let Runs(outcomes:, ..) =
            in_new_folder(old(), [
              ["help"],
              ["brief", "--help"],
              ["version"],
              ["--version"],
              ["settings", "migrate"],
            ])
          list.map(outcomes, cli.exit_code)
          |> should
          |> be_equal([0, 0, 0, 0, 0])
          |> or_fail_with("these commands should run")
        },
      ),
      it(
        "init, in an empty folder: writes emrys.toml, where each setting has a note and no value, with the line \"ok    wrote emrys.toml\", and writes no tools/settings.env",
        fn() {
          let Runs(outcomes:, files:) = in_new_folder([], [["init"]])
          let text = list.key_find(files, "emrys.toml") |> result.unwrap("")
          #(
            list.map(outcomes, fn(outcome) {
              string.contains(outcome.text, "ok    wrote emrys.toml\n")
            }),
            with_no_note(text),
            string.split(text, "\n")
              |> list.filter(fn(line) {
                line != "" && !string.starts_with(line, "#")
              }),
            list.key_find(files, old_path),
          )
          |> should
          |> be_equal(#([True], [], [], Error(Nil)))
          |> or_fail_with("init should explain each setting of emrys.toml")
        },
      ),
      it(
        "stack new api bobcat, in a root with no settings file: writes emrys.toml with a table [[stacks]] for api, says \"ok    added the stack api to emrys.toml\", and writes no tools/settings.env",
        fn() {
          let Runs(outcomes:, files:) =
            in_new_folder([#("docs/feature-map.yml", "features: []\n")], [
              ["stack", "new", "api", "bobcat"],
            ])
          let env =
            list.key_find(files, "emrys.toml")
            |> result.unwrap("")
            |> settings.parse
          #(
            list.map(outcomes, fn(outcome) {
              string.contains(
                outcome.text,
                "ok    added the stack api to emrys.toml\n",
              )
            }),
            settings.stack_names(env),
            settings.faults(env),
            list.key_find(files, old_path),
          )
          |> should
          |> be_equal(#([True], Some(["api"]), [], Error(Nil)))
          |> or_fail_with("stack new should write emrys.toml")
        },
      ),
      it(
        "check, with create_tickets = true and no ticket_system in emrys.toml: \"FAIL  emrys.toml: create_tickets is true, but emrys creates a ticket only with ticket_system = \"github-issues\".\"",
        fn() {
          let assert Report(shown) =
            cli.run(
              ["check"],
              files([
                #("docs/feature-map.yml", "features: []\n"),
                #("emrys.toml", "create_tickets = true\n"),
              ]),
            )
          string.contains(
            shown,
            "FAIL  emrys.toml: create_tickets is true, but emrys creates a ticket only with ticket_system = \"github-issues\".\n",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with(shown)
        },
      ),
      it(
        "settings migrate, with a correct tools/settings.env: before the line \"Next\", \"note  emrys 0.9.0 and earlier do not read emrys.toml. Each person of the team needs a later version before you commit.\"",
        fn() {
          let Runs(outcomes:, ..) =
            in_new_folder(old(), [["settings", "migrate"]])
          list.map(outcomes, fn(outcome) {
            string.ends_with(
              outcome.text,
              "\nnote  emrys 0.9.0 and earlier do not read emrys.toml. Each person of the team needs a later version before you commit.\nNext: read emrys.toml, run emrys check, and commit.",
            )
          })
          |> should
          |> be_equal([True])
          |> or_fail_with("the migration should name the versions")
        },
      ),
      it(
        "the skills of emrys, the files that init writes and the files that stack new writes: no text has tools/settings.env or a name of a setting of that file, such as PULL_REQUESTS",
        fn() {
          list.flatten([
            skill_texts.all,
            init.all,
            list.flat_map(stack_templates.all, fn(template) {
              let api = stack_templates.New("api", "specs/api")
              [
                #(
                  "settings",
                  stack_templates.settings(template, api, paths.at_root()),
                ),
                ..stack_templates.files(
                  template,
                  api,
                  paths.at_root(),
                  "2026-12-17",
                )
              ]
            }),
          ])
          |> list.filter(fn(file) {
            list.any([old_path, ..old_names], string.contains(file.1, _))
          })
          |> list.map(fn(file) { file.0 })
          |> should
          |> be_equal([])
          |> or_fail_with("each text should have the names of emrys.toml")
        },
      ),
    ]),
  )
}
