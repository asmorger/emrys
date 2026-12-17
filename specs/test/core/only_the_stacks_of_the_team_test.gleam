//// A repository has only the stacks that its settings name. Each test starts
//// from emrys init, with no settings that a helper of the tests adds.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/settings
import gleam/list
import gleam/option.{Some}
import gleam/result
import gleam/string
import support/init.{Runs, in_new_folder}
import support/spec.{feature}

/// The outcome of the last command after emrys init, and the files.
fn after_init(
  runs: List(List(String)),
) -> #(cli.Outcome, List(#(String, String))) {
  let Runs(outcomes:, files:) = in_new_folder([], [["init"], ..runs])
  let assert Ok(outcome) = list.last(outcomes)
  #(outcome, files)
}

/// The text has engine or client as a word of a line of emrys.
fn names_engine_or_client(text: String) -> Bool {
  let text = string.lowercase(text)
  string.contains(text, "engine") || string.contains(text, "client")
}

/// The stacks of the settings file that the commands wrote.
fn stacks_of(files: List(#(String, String))) -> option.Option(List(String)) {
  list.key_find(files, "emrys.toml")
  |> result.unwrap("")
  |> settings.parse
  |> settings.stack_names
}

const map = #(
  "docs/feature-map.yml",
  "features:\n  - id: greet\n    name: Greet\n    horizon: now\n",
)

/// The outcome of a command in a repository whose settings file names no
/// stack, and the files.
fn with_no_stack(
  words: List(String),
) -> #(cli.Outcome, List(#(String, String))) {
  let Runs(outcomes:, files:) =
    in_new_folder(
      [
        map,
        #("emrys.toml", "now_limit = 3\n"),
        #(
          "templates/brief.md",
          "# Brief: x\n\n## Stacks\n- Engine: e\n- Contract: c\n- Client: l\n\n## Review triggers\n- Architecture: a\n",
        ),
      ],
      [words],
    )
  let assert [outcome] = outcomes
  #(outcome, files)
}

pub fn tests() {
  describe(
    "The stacks of a new repository",
    feature("stacks", [
      it(
        "init, then ready: under \"The stacks\", the one line \"todo  emrys.toml names no stack. Add one: emrys stack new <name> <template>\", no line names engine or client, with exit code 1",
        fn() {
          let #(outcome, _) = after_init([["ready"]])
          let section =
            string.split(outcome.text, "\n")
            |> list.drop_while(fn(line) { line != "The stacks" })
            |> list.take(3)
          #(
            section,
            names_engine_or_client(outcome.text),
            cli.exit_code(outcome),
          )
          |> should
          |> be_equal(#(
            [
              "The stacks",
              "todo  emrys.toml names no stack. Add one: emrys stack new <name> <template>",
              "The architecture model",
            ],
            False,
            1,
          ))
          |> or_fail_with("ready should ask for the first stack only")
        },
      ),
      it(
        "init, then stack new api bobcat: emrys.toml has one table [[stacks]], for api, and ready then names the adapter and the records of api, and no line names engine or client",
        fn() {
          // The adapter of api runs no program here: its project does not
          // exist yet, so the settings have no adapter for this test.
          let #(_, files) = after_init([["stack", "new", "api", "bobcat"]])
          let without_adapter =
            list.map(files, fn(file) {
              case file.0 {
                "emrys.toml" -> #(
                  file.0,
                  string.replace(file.1, "\nadapter = ", "\n# adapter = "),
                )
                _ -> file
              }
            })
          let Runs(outcomes:, ..) = in_new_folder(without_adapter, [["ready"]])
          let assert [ready] = outcomes
          #(
            stacks_of(files),
            string.contains(ready.text, "no adapter for the stack api."),
            string.contains(ready.text, "ok    1 record(s) in docs/records/api"),
            names_engine_or_client(ready.text),
          )
          |> should
          |> be_equal(#(Some(["api"]), True, True, False))
          |> or_fail_with("only the stack that the team added")
        },
      ),
      it(
        "init, then stack new engine bobcat: adds the stack engine to emrys.toml, with exit code 0",
        fn() {
          let #(outcome, files) =
            after_init([["stack", "new", "engine", "bobcat"]])
          #(
            string.contains(
              outcome.text,
              "ok    added the stack engine to emrys.toml",
            ),
            stacks_of(files),
            cli.exit_code(outcome),
          )
          |> should
          |> be_equal(#(True, Some(["engine"]), 0))
          |> or_fail_with("engine is a name as any other")
        },
      ),
      it(
        "brief new x greet, with no stack in emrys.toml: creates the brief, and its Stacks section has no line for Engine, Contract or Client, with exit code 0",
        fn() {
          let #(outcome, files) = with_no_stack(["brief", "new", "x", "greet"])
          #(list.key_find(files, "docs/briefs/x.md"), cli.exit_code(outcome))
          |> should
          |> be_equal(#(
            Ok(
              "# Brief: x\n\n## Stacks\n\n## Review triggers\n- Architecture: a\n",
            ),
            0,
          ))
          |> or_fail_with("the Stacks section should have no line")
        },
      ),
      it(
        "record new engine x, with no stack in emrys.toml: a refusal on the error stream, \"\"engine\" is not a level of a record here. The levels are product, area and feature.\", and no file, with exit code 2",
        fn() {
          let #(outcome, files) =
            with_no_stack(["record", "new", "engine", "x"])
          #(
            outcome,
            cli.exit_code(outcome),
            list.any(files, fn(file) {
              string.starts_with(file.0, "docs/records/")
            }),
          )
          |> should
          |> be_equal(#(
            cli.Refusal(
              "\"engine\" is not a level of a record here. The levels are product, area and feature.",
            ),
            2,
            False,
          ))
          |> or_fail_with("engine is not a level here")
        },
      ),
      it(
        "spec list greet, with no stack in emrys.toml: \"warn  emrys.toml names no stack. Add one: emrys stack new <name> <template>\", with exit code 0",
        fn() {
          let #(outcome, _) = with_no_stack(["spec", "list", "greet"])
          #(
            string.split(outcome.text, "\n") |> list.first,
            names_engine_or_client(outcome.text),
            cli.exit_code(outcome),
          )
          |> should
          |> be_equal(#(
            Ok(
              "warn  emrys.toml names no stack. Add one: emrys stack new <name> <template>",
            ),
            False,
            0,
          ))
          |> or_fail_with("the person should see why the list is empty")
        },
      ),
    ]),
  )
}
