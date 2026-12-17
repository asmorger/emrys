import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/list
import gleam/string
import support/init.{Runs, in_new_folder}
import support/spec.{feature}

const full =
  "NOW_LIMIT=1\nPULL_REQUESTS=yes\nGATE='bash tools/precommit'\nSTACKS='engine client'\nENGINE_ADAPTER='node a.mjs engine'\nCLIENT_ADAPTER='node a.mjs client'\nTRACKERS='beads'\nBEADS_TRACKER='node t.mjs'\n"

/// What a run of the command left: its exit code, what it said, and the two
/// files of the settings after it.
type Run {
  Run(
    exit_code: Int,
    text: String,
    toml: Result(String, Nil),
    env: Result(String, Nil),
  )
}

/// emrys settings migrate, in a new root on the disk with these files.
fn in_root(before: List(#(String, String))) -> Run {
  let Runs(outcomes:, files:) =
    in_new_folder([#("docs/feature-map.yml", "features: []\n"), ..before], [
      ["settings", "migrate"],
    ])
  let assert [outcome] = outcomes
  Run(
    exit_code: cli.exit_code(outcome),
    text: outcome.text,
    toml: list.key_find(files, "emrys.toml"),
    env: list.key_find(files, "tools/settings.env"),
  )
}

/// The same, in a root with this text of tools/settings.env.
fn migrated(env: String) -> Run {
  in_root([#("tools/settings.env", env)])
}

pub fn tests() {
  describe(
    "The settings, migrated to emrys.toml",
    feature("base-folder", [
      it(
        "settings migrate, with NOW_LIMIT=1, PULL_REQUESTS=yes, GATE='bash tools/precommit', STACKS='engine client', ENGINE_ADAPTER='node a.mjs engine', CLIENT_ADAPTER='node a.mjs client', TRACKERS='beads' and BEADS_TRACKER='node t.mjs' in tools/settings.env: writes emrys.toml with now_limit = 1, pull_requests = true, gate = 'bash tools/precommit', a table [[stacks]] for engine and for client with each adapter, and a table [[trackers]] for beads with command = 'node t.mjs', and answers \"ok    wrote emrys.toml from tools/settings.env\"",
        fn() {
          let run = migrated(full)
          #(run.exit_code, run.toml, list.first(split_lines(run.text)))
          |> should
          |> be_equal(#(
            0,
            Ok(
              "now_limit = 1\npull_requests = true\ngate = 'bash tools/precommit'\n\n[[stacks]]\nname = 'engine'\nadapter = 'node a.mjs engine'\n\n[[stacks]]\nname = 'client'\nadapter = 'node a.mjs client'\n\n[[trackers]]\nname = 'beads'\ncommand = 'node t.mjs'\n",
            ),
            Ok("ok    wrote emrys.toml from tools/settings.env"),
          ))
          |> or_fail_with("emrys.toml should have each setting")
        },
      ),
      it(
        "settings migrate, with the same tools/settings.env: deletes tools/settings.env, and answers \"ok    deleted tools/settings.env\", the note about older versions of emrys, and then \"Next: read emrys.toml, run emrys check, and commit.\"",
        fn() {
          let run = migrated(full)
          #(run.env, run.text)
          |> should
          |> be_equal(#(
            Error(Nil),
            "ok    wrote emrys.toml from tools/settings.env\nok    deleted tools/settings.env\nnote  emrys 0.9.0 and earlier do not read emrys.toml. Each person of the team needs a later version before you commit.\nNext: read emrys.toml, run emrys check, and commit.",
          ))
          |> or_fail_with("the old file should be deleted")
        },
      ),
      it(
        "settings migrate, with no STACKS line, ENGINE_DIR=specs/test/core and CLIENT_ADAPTER='node a.mjs client': writes a table [[stacks]] for engine with folder = 'specs/test/core', and then a table [[stacks]] for client with adapter = 'node a.mjs client'",
        fn() {
          migrated(
            "ENGINE_DIR=specs/test/core\nCLIENT_ADAPTER='node a.mjs client'\n",
          )
          |> fn(run) { #(run.exit_code, run.toml) }
          |> should
          |> be_equal(#(
            0,
            Ok(
              "[[stacks]]\nname = 'engine'\nfolder = 'specs/test/core'\n\n[[stacks]]\nname = 'client'\nadapter = 'node a.mjs client'\n",
            ),
          ))
          |> or_fail_with("the two stacks should stay")
        },
      ),
      it(
        "settings migrate, with STACKS='web-app' and WEB_APP_DIR=specs/web: writes one table [[stacks]] with name = 'web-app' and folder = 'specs/web'",
        fn() {
          migrated("STACKS='web-app'\nWEB_APP_DIR=specs/web\n")
          |> fn(run) { #(run.exit_code, run.toml) }
          |> should
          |> be_equal(#(
            0,
            Ok("[[stacks]]\nname = 'web-app'\nfolder = 'specs/web'\n"),
          ))
          |> or_fail_with("the name of the stack should keep its hyphen")
        },
      ),
      it(
        "settings migrate, with NOW_LIMIT=2, a note line that starts with # and GATE= with no value: writes an emrys.toml that has only now_limit = 2",
        fn() {
          migrated(
            "# The largest number of features at now.\nNOW_LIMIT=2\n\n# GATE='x'\nGATE=\n",
          )
          |> fn(run) { #(run.exit_code, run.toml) }
          |> should
          |> be_equal(#(0, Ok("now_limit = 2\n")))
          |> or_fail_with("a note and an empty setting should be left out")
        },
      ),
      it(
        "settings migrate, with NOW_LIMT=2, a name that emrys does not know: gives the fault \"tools/settings.env: emrys does not know \"NOW_LIMT\". Correct the name, or delete the line.\", with exit code 1, writes nothing, and keeps tools/settings.env",
        fn() {
          in_root([#("tools/settings.env", "NOW_LIMT=2\n")])
          |> fn(run) { #(run.exit_code, run.text, run.toml, run.env) }
          |> should
          |> be_equal(#(
            1,
            "FAIL  tools/settings.env: emrys does not know \"NOW_LIMT\". Correct the name, or delete the line.",
            Error(Nil),
            Ok("NOW_LIMT=2\n"),
          ))
          |> or_fail_with("an unknown name should stop the command")
        },
      ),
      it(
        "settings migrate, with NOW_LIMIT=three and HAND_OFF=true: gives the faults \"tools/settings.env: NOW_LIMIT is \"three\". Write a number.\" and \"tools/settings.env: HAND_OFF is \"true\". Write yes or no.\", with exit code 1, and writes nothing",
        fn() {
          in_root([#("tools/settings.env", "NOW_LIMIT=three\nHAND_OFF=true\n")])
          |> fn(run) { #(run.exit_code, run.text, run.toml, run.env) }
          |> should
          |> be_equal(#(
            1,
            "FAIL  tools/settings.env: NOW_LIMIT is \"three\". Write a number.\nFAIL  tools/settings.env: HAND_OFF is \"true\". Write yes or no.",
            Error(Nil),
            Ok("NOW_LIMIT=three\nHAND_OFF=true\n"),
          ))
          |> or_fail_with("a wrong value should stop the command")
        },
      ),
      it(
        "settings migrate, when the root has emrys.toml already: gives the fault \"emrys.toml exists already. emrys migrates nothing.\", with exit code 1, and the two files stay as they are",
        fn() {
          in_root([
            #("emrys.toml", "now_limit = 3\n"),
            #("tools/settings.env", "NOW_LIMIT=1\n"),
          ])
          |> fn(run) { #(run.exit_code, run.text, run.toml, run.env) }
          |> should
          |> be_equal(#(
            1,
            "FAIL  emrys.toml exists already. emrys migrates nothing.",
            Ok("now_limit = 3\n"),
            Ok("NOW_LIMIT=1\n"),
          ))
          |> or_fail_with("the two files should stay")
        },
      ),
      it(
        "settings migrate, when the root has no tools/settings.env and no emrys.toml: gives the fault \"tools/settings.env does not exist. emrys has nothing to migrate.\", with exit code 1",
        fn() {
          in_root([])
          |> fn(run) { #(run.exit_code, run.text, run.toml, run.env) }
          |> should
          |> be_equal(#(
            1,
            "FAIL  tools/settings.env does not exist. emrys has nothing to migrate.",
            Error(Nil),
            Error(Nil),
          ))
          |> or_fail_with("the command should say that there is no old file")
        },
      ),
    ]),
  )
}

fn split_lines(text: String) -> List(String) {
  string.split(text, "\n")
}
