//// The settings of emrys.toml: the names of engine record 0045, the tables
//// of the stacks and of the trackers, and the faults of the file.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{Files}
import emrys/settings.{
  NoName, NotANumber, NotAText, NotTables, NotToml, NotTrueOrFalse, UnknownName,
}
import emrys/stack_add
import emrys/stack_templates.{Bobcat, DreamTest, SerenityJs}
import emrys/stacks
import emrys/trackers.{Command, NoCommand, Tracker}
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string
import support/ready.{with_programs}
import support/spec.{feature}

const all_plain =
  "now_limit = 5\npo_load_limit = 7\nrequire_ticket = true\ncontract_compare = true\npull_requests = true\nhand_off = true\nbranch_prefix = \"samples/demo/\"\ngate = \"bash  tools/precommit\"\nmodel_folder = \"model\"\ntests_stack = \"b\"\n"

pub fn tests() {
  describe(
    "the settings of emrys.toml",
    feature("base-folder", [
      it("each setting with one name has the meaning of its old name", fn() {
        let env = settings.parse(all_plain)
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
            settings.faults(env),
          ),
        )
        |> should
        |> be_equal(#(
          #(5, 7, True, True, True, True),
          #(
            Some("samples/demo"),
            ["bash", "tools/precommit"],
            Ok("model"),
            Ok("b"),
            [],
          ),
        ))
        |> or_fail_with("each name of record 0045 should be read")
      }),
      it("an empty file gives the defaults", fn() {
        let env = settings.parse("")
        #(
          settings.now_limit(env),
          settings.pull_requests(env),
          settings.stack_names(env),
          stacks.names(env),
          trackers.all(env),
        )
        |> should
        |> be_equal(#(3, False, None, [], []))
        |> or_fail_with("no setting should be the default")
      }),
      it("false is the same as no value", fn() {
        settings.parse("pull_requests = false\nhand_off = false\n")
        |> fn(env) { #(settings.pull_requests(env), settings.hand_off(env)) }
        |> should
        |> be_equal(#(False, False))
        |> or_fail_with("false should be no")
      }),
      it("the stacks are the tables, in the order of the file", fn() {
        let env =
          settings.parse(
            "[[stacks]]\nname = \"web-app\"\nfolder = \"web/specs\"\nspec_files = \"*.spec.ts\"\nfeature_id = \"tag: '@{id}'\"\nadapter = \"node web.ts\"\ninstall = \"npm ci\"\nroot = \"web\"\n\n[[stacks]]\nname = \"api\"\n",
          )
        stacks.all(env)
        |> should
        |> be_equal([
          stacks.Stack(
            name: "web-app",
            folder: "web/specs",
            pattern: "*.spec.ts",
            form: "tag: '@{id}'",
            adapter: ["node", "web.ts"],
            install: ["npm", "ci"],
            root: "web",
          ),
          stacks.Stack(
            name: "api",
            folder: "api",
            pattern: "*",
            form: stacks.default_form,
            adapter: [],
            install: [],
            root: ".",
          ),
        ])
        |> or_fail_with("each table should be a stack, the first one first")
      }),
      it(
        "a stack \"model\" and model_folder are two settings, which do not meet",
        fn() {
          let env =
            settings.parse(
              "model_folder = \"docs/architecture\"\n\n[[stacks]]\nname = \"model\"\nfolder = \"specs/model\"\n",
            )
          #(
            settings.model_folder(env),
            settings.of_stack(env, "model", settings.Folder),
          )
          |> should
          |> be_equal(#(Ok("docs/architecture"), Ok("specs/model")))
          |> or_fail_with("the two settings should not meet")
        },
      ),
      it("the trackers are the tables, with and with no command", fn() {
        trackers.all(settings.parse(
          "[[trackers]]\nname = \"ado\"\ncommand = \"ado-adapter  x\"\n\n[[trackers]]\nname = \"beads\"\n",
        ))
        |> should
        |> be_equal([
          Tracker("ado", Command(["ado-adapter", "x"])),
          Tracker(
            "beads",
            NoCommand("emrys.toml has no command for the tracker beads"),
          ),
        ])
        |> or_fail_with("each table should be a tracker")
      }),
      it("a line of emrys names a setting in the words of emrys.toml", fn() {
        [
          settings.lacks(settings.Gate),
          settings.named(settings.ModelFolder),
          settings.named(settings.OfStack("web-app", settings.Install)),
          settings.lacks(settings.OfTracker("beads")),
          settings.trackers_name,
        ]
        |> should
        |> be_equal([
          "emrys.toml has no gate", "model_folder in emrys.toml",
          "install for the stack web-app in emrys.toml",
          "emrys.toml has no command for the tracker beads", "[[trackers]]",
        ])
        |> or_fail_with("the words of emrys.toml")
      }),
      it("a text that is not TOML gives no setting and one fault", fn() {
        let env = settings.parse("now_limit = 9\nx =\n")
        #(settings.faults(env), settings.is_known(env), settings.now_limit(env))
        |> should
        |> be_equal(#([NotToml], False, 3))
        |> or_fail_with("a broken file should be one fault")
      }),
      it("one name two times is not TOML", fn() {
        settings.parse("now_limit = 1\nnow_limit = 2\n")
        |> settings.faults
        |> should
        |> be_equal([NotToml])
        |> or_fail_with("a name two times should be a fault")
      }),
      it(
        "each value of a wrong kind is a fault, and the setting keeps its default",
        fn() {
          let env =
            settings.parse(
              "gate = 3\nnow_limit = \"three\"\npo_load_limit = 2.5\npull_requests = \"yes\"\n",
            )
          #(
            settings.faults(env),
            settings.is_known(env),
            settings.now_limit(env),
            settings.pull_requests(env),
          )
          |> should
          |> be_equal(#(
            [
              NotAText("gate"),
              NotANumber("now_limit"),
              NotANumber("po_load_limit"),
              NotTrueOrFalse("pull_requests"),
            ],
            True,
            3,
            False,
          ))
          |> or_fail_with("each wrong value should be a fault of its own")
        },
      ),
      it("a name that emrys does not know is a fault, at each level", fn() {
        settings.parse(
          "NOW_LIMIT = 3\n\n[folders]\ndocs = \"a\"\n\n[[stacks]]\nname = \"a\"\ndir = \"x\"\n\n[[trackers]]\nname = \"b\"\nadapter = \"x\"\n",
        )
        |> settings.faults
        |> should
        |> be_equal([
          UnknownName("NOW_LIMIT"),
          UnknownName("folders"),
          UnknownName("stacks.dir"),
          UnknownName("trackers.adapter"),
        ])
        |> or_fail_with("each unknown name should be a fault")
      }),
      it(
        "stacks that are not tables, a table with no name, and a value of a table that is not a text are faults",
        fn() {
          [
            "stacks = \"engine client\"\n",
            "stacks = [\"engine\"]\n",
            "[[stacks]]\nfolder = \"x\"\n",
            "[[stacks]]\nname = 3\n",
            "[[stacks]]\nname = \"a\"\nfolder = 3\n",
            "[stacks.engine]\nfolder = \"x\"\n",
          ]
          |> list.map(fn(text) { settings.faults(settings.parse(text)) })
          |> should
          |> be_equal([
            [NotTables("stacks")],
            [NotTables("stacks")],
            [NoName("stacks")],
            [NotAText("stacks.name")],
            [NotAText("stacks.folder")],
            [NotTables("stacks")],
          ])
          |> or_fail_with("each form that is not a list of tables is a fault")
        },
      ),
      it("the words of each fault start with the name of the file", fn() {
        [
          NotANumber("now_limit"),
          NotTrueOrFalse("hand_off"),
          NotAText("gate"),
          NotTables("stacks"),
          NoName("trackers"),
          UnknownName("x"),
        ]
        |> list.map(settings.describe_fault)
        |> should
        |> be_equal([
          "emrys.toml: now_limit is not a number.",
          "emrys.toml: hand_off is not true or false.",
          "emrys.toml: gate is not a text.",
          "emrys.toml: stacks is not a list of tables. Write one table \"[[stacks]]\" for each one.",
          "emrys.toml: a table \"[[trackers]]\" has no name.",
          "emrys.toml: \"x\" is not a setting of emrys.",
        ])
        |> or_fail_with("the words of a fault")
      }),
      it(
        "stack new, for each template: the new text of emrys.toml is TOML with no fault, and the stack has its folder, its adapter and its install command",
        fn() {
          [Bobcat, SerenityJs, DreamTest]
          |> list.map(fn(template) {
            let in_toml =
              settings.parse(stack_add.with_stack(
                "now_limit = 3\n",
                stack_templates.New("web-app", "specs/web-app"),
                template,
              ))
            #(
              settings.faults(in_toml),
              stacks.names(in_toml),
              stacks.find(in_toml, "web-app")
                |> result.map(fn(stack) {
                  string.starts_with(stack.folder, "specs/web-app")
                  && stack.adapter != []
                  && stack.install != []
                }),
              settings.now_limit(in_toml),
            )
          })
          |> list.unique
          |> should
          |> be_equal([#([], ["web-app"], Ok(True), 3)])
          |> or_fail_with("the table of a template should be correct TOML")
        },
      ),
      it(
        "stack new, when emrys.toml lists its stacks: only the new table is added, after one empty line",
        fn() {
          let before = "[[stacks]]\nname = \"go\"\n"
          let after =
            stack_add.with_stack(
              before,
              stack_templates.New("api", "specs/api"),
              Bobcat,
            )
          #(
            string.starts_with(after, before <> "\n#"),
            stacks.names(settings.parse(after)),
          )
          |> should
          |> be_equal(#(True, ["go", "api"]))
          |> or_fail_with("the text of the team should stay")
        },
      ),
      it("a value with \"'\" is written between double quotes", fn() {
        let text =
          settings.stack_table("a", [
            #(settings.FeatureId, "tag: '@{id}' \\ \"x\""),
          ])
        settings.of_stack(settings.parse(text), "a", settings.FeatureId)
        |> should
        |> be_equal(Ok("tag: '@{id}' \\ \"x\""))
        |> or_fail_with("the value should be read back as it was")
      }),
      it(
        "ready, for a Product Owner, with no file of the settings: the todo line names emrys.toml and emrys init, the file that emrys init writes",
        fn() {
          let assert cli.Report(text) =
            cli.run(
              ["ready"],
              Files(..with_programs([], []), read: list.key_find(
                [#("/home/person/.config/emrys/role", "product-owner\n")],
                _,
              )),
            )
          string.contains(
            text,
            "todo  emrys.toml does not exist. A developer writes it with: emrys init\n",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("ready should name the file that init writes")
        },
      ),
    ]),
  )
}
