//// The stop for a root that has only the old settings file (engine record
//// 0048): which commands stop, and which run.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Report}
import emrys/settings
import gleam/list
import gleam/result
import gleam/string
import simplifile
import support/files.{files} as _
import support/spec.{feature}

const map = #("docs/feature-map.yml", "features: []\n")

const old = #("tools/settings.env", "NOW_LIMIT=1\n")

const new = #("emrys.toml", "now_limit = 3\n")

const old_words = [
  "tools/settings.env", "_LIMIT", "PULL_REQUESTS", "CREATE_TICKETS", "HAND_OFF",
  "BRANCH_PREFIX", "TICKET_SYSTEM", "TICKET_STAT", "REQUIRE_TICKET",
  "CONTRACT_COMPARE", "MODEL_DIR", "TESTS_STACK", "STACKS", "TRACKERS",
  "_ADAPTER", "_TRACKER", "_INSTALL", "_SPEC_FILES", "_FEATURE_ID",
]

pub fn tests() {
  describe(
    "a root with only the old settings file",
    feature("settings-file", [
      it(
        "a root with the old file alone, with two files, with emrys.toml, and with none: only the first one is old",
        fn() {
          [[map, old], [map, old, new], [map, new], [map]]
          |> list.map(fn(content) { settings.is_old(files(content)) })
          |> should
          |> be_equal([True, False, False, False])
          |> or_fail_with("only the old file alone stops a command")
        },
      ),
      it(
        "map list, ready, brief new and a word that is no command, in a root with only the old file: each gives the one fault",
        fn() {
          [["map", "list"], ["ready"], ["brief", "new", "x"], ["nothing"]]
          |> list.map(cli.run(_, files([map, old])))
          |> list.unique
          |> should
          |> be_equal([Report("FAIL  " <> settings.old_fault)])
          |> or_fail_with("each command should give the one fault")
        },
      ),
      it("map check, with the two files: runs", fn() {
        cli.run(["map", "check"], files([map, old, new]))
        |> cli.exit_code
        |> should
        |> be_equal(0)
        |> or_fail_with("only emrys check gives the fault of two files")
      }),
      it(
        "help and version, with an emrys.toml that is not correct TOML: each one runs, and map list does not",
        fn() {
          [["help"], ["version"], ["--version"], [], ["map", "list"]]
          |> list.map(fn(arguments) {
            cli.run(arguments, files([map, #("emrys.toml", "x =\n")]))
            |> cli.exit_code
          })
          |> should
          |> be_equal([0, 0, 0, 0, 1])
          |> or_fail_with("a person can ask for the version of a broken root")
        },
      ),
      it(
        "settings migrate, with a note of the team: the note is not copied",
        fn() {
          settings.to_toml("# Our limit, from the spring.\nNOW_LIMIT=4\n")
          |> should
          |> be_equal(Ok("now_limit = 4\n"))
          |> or_fail_with("only the settings move to the new file")
        },
      ),
      it(
        "the code of each module of emrys but the migration and its help: no name of the old settings file",
        fn() {
          let folder = "../app/src/emrys"
          let assert Ok(names) = simplifile.read_directory(folder)
          list.filter(names, fn(name) {
            let code =
              simplifile.read(folder <> "/" <> name)
              |> result.unwrap("")
              |> string.split("\n")
              |> list.filter(fn(line) {
                !string.starts_with(string.trim_start(line), "//")
              })
            list.any(old_words, fn(word) {
              list.any(code, string.contains(_, word))
            })
          })
          |> list.sort(string.compare)
          |> should
          |> be_equal(["commands.gleam", "settings.gleam"])
          |> or_fail_with("a message should name the setting of emrys.toml")
        },
      ),
    ]),
  )
}
