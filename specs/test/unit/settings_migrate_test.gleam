//// The migration of the old file of the settings to emrys.toml: each
//// setting keeps its value, and a file with a fault is not migrated.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{Files}
import emrys/init as emrys_init
import emrys/settings.{
  Adapter, EnvNotANumber, EnvNotYesOrNo, Folder, Install, NotASetting, Root,
}
import emrys/settings_migrate.{Faults, Migrate, NothingToMigrate, TomlExists}
import emrys/stacks
import gleam/list
import gleam/result
import gleam/string
import support/files.{files} as _
import support/spec.{feature}

const whole =
  "NOW_LIMIT=5\nPO_LOAD_LIMIT=7\nREQUIRE_TICKET=yes\nCONTRACT_COMPARE=no\nPULL_REQUESTS=yes\nHAND_OFF=yes\nBRANCH_PREFIX=samples/demo/\nGATE='bash  tools/precommit'\nMODEL_DIR=model\nTESTS_STACK=web-app\nSTACKS='api web-app'\nAPI_DIR=specs/api\nAPI_SPEC_FILES='*Specs.cs'\nAPI_FEATURE_ID='Trait(\"feature\", \"{id}\")'\nAPI_ADAPTER='dotnet run a.cs --'\nWEB_APP_INSTALL=\"npm ci\"\nWEB_APP_ROOT=web\nTRACKERS='beads ado'\nBEADS_TRACKER='node t.mjs'\n"

/// Each setting of a text, as the commands read it.
fn read(env: settings.Settings) {
  let names = stacks.names(env)
  #(
    #(
      settings.now_limit(env),
      settings.po_load_limit(env),
      settings.require_ticket(env),
      settings.contract_compare(env),
      settings.pull_requests(env),
      settings.hand_off(env),
    ),
    #(
      settings.branch_prefix(env),
      settings.gate(env),
      settings.model_folder(env),
      settings.tests_stack(env),
    ),
    names,
    list.map(names, fn(name) {
      list.map(settings.stack_settings, settings.of_stack(env, name, _))
    }),
    settings.tracker_names(env)
      |> list.map(fn(name) { #(name, settings.tracker_command(env, name)) }),
  )
}

fn migrated(text: String) -> settings.Settings {
  settings.to_toml(text)
  |> result.unwrap("not migrated =")
  |> settings.parse_toml
}

pub fn tests() {
  describe(
    "the migration of the settings",
    feature("base-folder", [
      it(
        "a file with each setting, two stacks and two trackers: emrys.toml gives the same value of each one, and has no fault",
        fn() {
          #(read(migrated(whole)), settings.faults(migrated(whole)))
          |> should
          |> be_equal(#(read(settings.parse(whole)), []))
          |> or_fail_with("each setting should keep its value")
        },
      ),
      it(
        "the starting file of emrys init, which has no value: an empty emrys.toml, with the stacks engine and client as before",
        fn() {
          let assert Ok(start) =
            list.key_find(init_files(), "tools/settings.env")
          #(settings.to_toml(start), stacks.names(migrated(start)))
          |> should
          |> be_equal(#(Ok(""), ["engine", "client"]))
          |> or_fail_with("the starting file should migrate to no setting")
        },
      ),
      it("a value with a ' or a \": the same value after the migration", fn() {
        let text =
          "BRANCH_PREFIX=it's\nGATE=\"say 'a' \\\"b\\\"\"\nENGINE_ADAPTER='run \"x\" \\n'\n"
        let env = migrated(text)
        let old = settings.parse(text)
        #(
          settings.branch_prefix(env) == settings.branch_prefix(old),
          settings.gate(env) == settings.gate(old),
          settings.of_stack(env, "engine", Adapter)
            == settings.of_stack(old, "engine", Adapter),
          settings.faults(env),
        )
        |> should
        |> be_equal(#(True, True, True, []))
        |> or_fail_with("a quote should stay in the value")
      }),
      it("a name that is in the file two times: its last value", fn() {
        settings.to_toml("NOW_LIMIT=1\nNOW_LIMIT=4\nGATE=x\nGATE=\n")
        |> should
        |> be_equal(Ok("now_limit = 4\n"))
        |> or_fail_with("the last line should give the value")
      }),
      it(
        "spaces around a name and a value, and a byte order mark: left out",
        fn() {
          settings.to_toml("\u{FEFF}  NOW_LIMIT = 4 \r\n\tGATE='x y'\r\n")
          |> should
          |> be_equal(Ok("now_limit = 4\ngate = 'x y'\n"))
          |> or_fail_with("the spaces should not be in a name or a value")
        },
      ),
      it(
        "a stack and a tracker that the file lists with no setting: a table with only the name",
        fn() {
          settings.to_toml("STACKS='api'\nTRACKERS='ado'\n")
          |> should
          |> be_equal(Ok(
            "[[stacks]]\nname = 'api'\n\n[[trackers]]\nname = 'ado'\n",
          ))
          |> or_fail_with("a stack and a tracker should keep their names")
        },
      ),
      it(
        "a setting of a stack or of a tracker that the file does not list, and a line with no =: each is a name that emrys does not know",
        fn() {
          settings.to_toml(
            "STACKS='api'\nENGINE_DIR=x\nAPI_DIR=y\nBEADS_TRACKER=z\nplain words\nAPI_COLOUR=red\n",
          )
          |> should
          |> be_equal(
            Error([
              NotASetting("ENGINE_DIR"),
              NotASetting("BEADS_TRACKER"),
              NotASetting("plain words"),
              NotASetting("API_COLOUR"),
            ]),
          )
          |> or_fail_with("only a listed stack and tracker have settings")
        },
      ),
      it(
        "a limit that is not a number and a yes or no that is another word: one fault for each, in the order of the settings",
        fn() {
          settings.to_toml("HAND_OFF=Yes\nPO_LOAD_LIMIT=1.5\nNOW_LIMIT=3\n")
          |> should
          |> be_equal(
            Error([
              EnvNotANumber("PO_LOAD_LIMIT", "1.5"),
              EnvNotYesOrNo("HAND_OFF", "Yes"),
            ]),
          )
          |> or_fail_with("each wrong value should be a fault")
        },
      ),
      it("the decision, from the two files that exist", fn() {
        [
          settings_migrate.plan(Ok(""), Ok("NOW_LIMIT=1\n")),
          settings_migrate.plan(Ok("x"), Error(Nil)),
          settings_migrate.plan(Error(Nil), Error(Nil)),
          settings_migrate.plan(Error(Nil), Ok("NOW_LIMIT=1\n")),
          settings_migrate.plan(Error(Nil), Ok("X=1\n")),
        ]
        |> should
        |> be_equal([
          TomlExists,
          TomlExists,
          NothingToMigrate,
          Migrate("now_limit = 1\n"),
          Faults([NotASetting("X")]),
        ])
        |> or_fail_with("the plan should follow the two files")
      }),
      it(
        "the old file cannot be deleted: FAIL with the words of two settings files, after the ok line of emrys.toml, and exit code 1",
        fn() {
          let outcome =
            cli.run(
              ["settings", "migrate"],
              Files(
                ..files([
                  #("docs/feature-map.yml", "features: []\n"),
                  #("tools/settings.env", "NOW_LIMIT=1\n"),
                ]),
                write: fn(_, _) { Ok(Nil) },
                remove: fn(_) { Error(Nil) },
              ),
            )
          #(cli.exit_code(outcome), outcome.text)
          |> should
          |> be_equal(#(
            1,
            "ok    wrote emrys.toml from tools/settings.env\nFAIL  could not delete tools/settings.env. emrys.toml and tools/settings.env are two settings files. emrys reads emrys.toml. Delete tools/settings.env.",
          ))
          |> or_fail_with("the person should know that two files stay")
        },
      ),
      it(
        "settings migrate with a word after it: refused with \"Use: emrys settings migrate\", and settings alone gives the help of the group",
        fn() {
          let root = files([#("docs/feature-map.yml", "features: []\n")])
          #(
            cli.run(["settings", "migrate", "now"], root),
            cli.run(["settings"], root).text
              |> string.starts_with("emrys settings: the settings of emrys\n"),
          )
          |> should
          |> be_equal(#(cli.Refusal("Use: emrys settings migrate"), True))
          |> or_fail_with("the form should be shown")
        },
      ),
      it(
        "the three kinds of a stack setting keep their places in a table",
        fn() {
          settings.to_toml(
            "STACKS=api\nAPI_ROOT=r\nAPI_INSTALL='i i'\nAPI_DIR=d\n",
          )
          |> result.map(settings.parse_toml)
          |> result.map(fn(env) {
            list.map([Folder, Install, Root], settings.of_stack(env, "api", _))
          })
          |> should
          |> be_equal(Ok([Ok("d"), Ok("i i"), Ok("r")]))
          |> or_fail_with("each setting of the stack should be read")
        },
      ),
    ]),
  )
}

fn init_files() -> List(#(String, String)) {
  emrys_init.all
}
