import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{Files}
import emrys/init.{Actions, IsARoot, Keep, Write}
import emrys/settings
import emrys/starting_files
import gleam/list
import gleam/result
import gleam/string
import simplifile
import support/files as test_files
import support/spec.{feature}

fn read(path: String) -> String {
  simplifile.read("../" <> path)
  |> result.unwrap("")
  |> string.replace("\r\n", "\n")
}

/// The settings of this repository as init writes them: no line "##", and
/// each setting with no value.
fn with_no_value(text: String) -> String {
  string.split(text, "\n")
  |> list.filter(fn(line) { !string.starts_with(line, "##") })
  |> list.map(fn(line) {
    case string.split_once(line, "=") {
      Ok(#(name, _)) ->
        case
          name != ""
          && string.uppercase(name) == name
          && !string.contains(name, " ")
          && !string.starts_with(name, "#")
        {
          True -> "# " <> name <> "="
          False -> line
        }
      Error(Nil) -> line
    }
  })
  |> string.join("\n")
}

pub fn tests() {
  describe(
    "The starting files of a root",
    feature("init", [
      it(
        "the module of the starting files: the same templates as templates/brief.md, templates/record.md, templates/finding.md, templates/discovery.md, templates/foundation-stack.md, templates/foundation-project.md and templates/report.html (run node tools/starting-files after a change)",
        fn() {
          [
            starting_files.brief,
            starting_files.record,
            starting_files.finding,
            starting_files.discovery,
            starting_files.foundation_stack,
            starting_files.foundation_project,
            starting_files.report,
          ]
          |> should
          |> be_equal([
            read("templates/brief.md"),
            read("templates/record.md"),
            read("templates/finding.md"),
            read("templates/discovery.md"),
            read("templates/foundation-stack.md"),
            read("templates/foundation-project.md"),
            read("templates/report.html"),
          ])
          |> or_fail_with(
            "app/src/emrys/starting_files.gleam should have the texts of templates/: run node tools/starting-files",
          )
        },
      ),
      it(
        "the module of the starting files: the settings of tools/settings.env, with no line ## and each setting with no value (run node tools/starting-files after a change)",
        fn() {
          starting_files.settings
          |> should
          |> be_equal(with_no_value(read("tools/settings.env")))
          |> or_fail_with(
            "app/src/emrys/starting_files.gleam should have the settings of tools/settings.env: run node tools/starting-files",
          )
        },
      ),
      it("the settings that init writes give no value to a setting", fn() {
        let parsed = settings.parse(starting_files.settings)
        ["NOW_LIMIT", "ENGINE_ADAPTER", "CLIENT_ADAPTER", "GATE", "MODEL_DIR"]
        |> list.filter(fn(name) { settings.command(parsed, name) != [] })
        |> should
        |> be_equal([])
        |> or_fail_with("each setting should be commented out")
      }),
      it("a folder with no starting file: a write of each, in order", fn() {
        init.plan([])
        |> should
        |> be_equal(
          Actions(list.map(init.all, fn(file) { Write(file.0, file.1) })),
        )
        |> or_fail_with("each starting file should be written")
      }),
      it("a folder with a map: a root already, whatever else it has", fn() {
        init.plan(["templates/brief.md", "docs/feature-map.yml"])
        |> should
        |> be_equal(IsARoot)
        |> or_fail_with("a map is the mark of a root")
      }),
      it(
        "a starting file that cannot be written: FAIL for it, the next files still, no line Next, and exit code 1",
        fn() {
          let files =
            Files(..test_files.files([]), write: fn(path, _) {
              case string.ends_with(path, "/templates/record.md") {
                True -> Error(Nil)
                False -> Ok(Nil)
              }
            })
          cli.run(["init"], files)
          |> should
          |> be_equal(cli.Report(
            "ok    wrote docs/feature-map.yml\nok    wrote templates/brief.md\nFAIL  could not write templates/record.md\nok    wrote templates/finding.md\nok    wrote templates/discovery.md\nok    wrote templates/foundation-stack.md\nok    wrote templates/foundation-project.md\nok    wrote templates/report.html\nok    wrote tools/settings.env\nok    wrote docs/briefs/.gitkeep\nok    wrote docs/findings/.gitkeep\nok    wrote docs/discovery/.gitkeep\nok    wrote AGENTS.md",
          ))
          |> or_fail_with("a write that fails should be a fault")
        },
      ),
      it("a folder with the settings and a .gitkeep: both kept", fn() {
        let assert Actions(actions) =
          init.plan(["tools/settings.env", "docs/briefs/.gitkeep"])
        list.filter_map(actions, fn(action) {
          case action {
            Keep(path) -> Ok(path)
            Write(..) -> Error(Nil)
          }
        })
        |> should
        |> be_equal(["tools/settings.env", "docs/briefs/.gitkeep"])
        |> or_fail_with("a file that exists should be kept")
      }),
    ]),
  )
}
