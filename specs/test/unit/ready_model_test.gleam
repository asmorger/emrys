import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Report}
import emrys/files.{Files}
import gleam/list
import gleam/string
import support/ready.{complete, content, good, settings}
import support/spec.{feature}

const no_model =
  "todo  docs/architecture has no file of the architecture model. Write the model, or set MODEL_DIR in tools/settings.env."

pub fn tests() {
  describe(
    "ready: the architecture model",
    feature("ready", [
      it(
        "docs/architecture/emrys.c4: ok, 1 file(s) in docs/architecture, and the repository is ready",
        fn() {
          run(with(model_less(), [#("docs/architecture/emrys.c4", "model {}")]))
          |> section
          |> should
          |> be_equal(#(["ok    1 file(s) in docs/architecture"], True))
          |> or_fail_with("a model")
        },
      ),
      it(
        "an empty folder docs/architecture: the same todo as no folder, and exit code 1",
        fn() {
          // A folder with no file gives no path: the files of the test are the folder.
          let files = complete(model_less(), Ok(""))
          let empty =
            Files(..files, list: fn(folder) {
              case folder {
                "docs/architecture" -> []
                _ -> files.list(folder)
              }
            })
          run(empty)
          |> section
          |> should
          |> be_equal(#([no_model], False))
          |> or_fail_with("an empty folder")
        },
      ),
      it(
        "MODEL_DIR=design and design/model.c4: ok, 1 file(s) in design, and no line about docs/architecture",
        fn() {
          run(
            with(model_less_with(settings <> "MODEL_DIR=design\n"), [
              #("design/model.c4", "model {}"),
            ]),
          )
          |> section
          |> should
          |> be_equal(#(["ok    1 file(s) in design"], True))
          |> or_fail_with("the folder of the settings")
        },
      ),
      it(
        "MODEL_DIR= with no value and docs/architecture/emrys.c4: the same as no MODEL_DIR, ok, 1 file(s) in docs/architecture",
        fn() {
          run(
            with(model_less_with(settings <> "MODEL_DIR=\n"), [
              #("docs/architecture/emrys.c4", "model {}"),
            ]),
          )
          |> section
          |> should
          |> be_equal(#(["ok    1 file(s) in docs/architecture"], True))
          |> or_fail_with("an empty setting")
        },
      ),
      it(
        "MODEL_DIR= with no value and no model: the same todo as with no MODEL_DIR",
        fn() {
          run(complete(model_less_with(settings <> "MODEL_DIR=\n"), Ok("")))
          |> section
          |> should
          |> be_equal(#([no_model], False))
          |> or_fail_with("an empty setting, no model")
        },
      ),
      it(
        "no model and all else complete: the gate is not run, 1 item(s) to do, exit code 1",
        fn() {
          // The gate is not among the programs: a run of it fails the test.
          let files = complete(model_less(), Ok(""))
          let no_gate =
            Files(..files, run: fn(folder, command) {
              case command {
                ["g", "all"] -> panic as "the gate should not run"
                _ -> files.run(folder, command)
              }
            })
          case cli.run(["ready"], no_gate) {
            Report(text) -> string.ends_with(text, "\n\n1 item(s) to do.")
            _ -> False
          }
          |> should
          |> be_equal(True)
          |> or_fail_with("the gate should not run")
        },
      ),
    ]),
  )
}

fn model_less() -> List(#(String, String)) {
  model_less_with(settings)
}

fn model_less_with(settings: String) -> List(#(String, String)) {
  list.filter(content(good, settings), fn(file) {
    file.0 != "docs/architecture/model.c4"
  })
}

fn with(
  content: List(#(String, String)),
  more: List(#(String, String)),
) -> files.Files {
  complete(list.append(content, more), Ok(""))
}

fn run(files: files.Files) -> cli.Outcome {
  cli.run(["ready"], files)
}

/// The lines of the section of the model, and whether the repository is ready.
fn section(outcome: cli.Outcome) -> #(List(String), Bool) {
  let #(text, ready) = case outcome {
    Answer(text) -> #(text, True)
    Report(text) -> #(text, False)
    _ -> #("", False)
  }
  let lines =
    string.split(text, "\n")
    |> list.drop_while(fn(line) { line != "The architecture model" })
    |> list.drop(1)
    |> list.take_while(fn(line) { line != "The gate" })
  #(lines, ready)
}
