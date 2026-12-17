//// A template of a stack in the folders of a project, and in a repository
//// with no feature.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/list
import gleam/result
import gleam/string
import support/files.{files} as _
import support/init.{Runs, in_new_folder}
import support/spec.{feature}

const folder = "backend/tests/specs/Project.Specs"

const empty_map = #("docs/feature-map.yml", "features: []\n")

/// What a person sees, and the exit code.
fn result(outcome: cli.Outcome) -> #(String, Int) {
  #(outcome.text, cli.exit_code(outcome))
}

/// The files after stack new in a repository with an empty map.
fn after_stack_new(words: List(String)) -> List(#(String, String)) {
  let Runs(files:, ..) = in_new_folder([empty_map], [["stack", "new", ..words]])
  files
}

fn text_of(files: List(#(String, String)), path: String) -> String {
  list.key_find(files, path) |> result.unwrap("")
}

/// What stack new api bobcat answers for a folder that it refuses, and the
/// files after it.
fn refused(folder: String) -> #(List(#(String, Int)), Bool) {
  let Runs(outcomes:, files:) =
    in_new_folder([empty_map], [
      ["stack", "new", "api", "bobcat", "--folder", folder],
    ])
  #(list.map(outcomes, result), files == [empty_map])
}

/// The repository of a stack web from serenity-js, with this map.
fn with_the_example(map: String) -> List(#(String, String)) {
  after_stack_new(["web", "serenity-js"])
  |> list.key_set("docs/feature-map.yml", map)
}

const example = "specs/web/specifications/example.spec.ts"

pub fn tests() {
  describe(
    "A template in the folders of a project",
    feature("stack-templates", [
      it(
        "stack new api bobcat --folder backend/tests/specs/Project.Specs: writes the stub backend/tests/specs/Project.Specs/ExampleSpecs.cs, and the table of api in emrys.toml has folder = 'backend/tests/specs/Project.Specs'; the settings, the adapter, the record and the prompt name that folder, and none of them names specs/api, with exit code 0",
        fn() {
          let Runs(outcomes:, files:) =
            in_new_folder([empty_map], [
              ["stack", "new", "api", "bobcat", "--folder", folder],
            ])
          let settings = text_of(files, "emrys.toml")
          let written = [
            settings,
            text_of(files, "tools/adapters/api.cs"),
            text_of(files, "docs/records/api/0001-bobcat-specifications.md"),
            text_of(files, "tools/adapters/api.md"),
          ]
          #(
            list.map(outcomes, cli.exit_code),
            text_of(files, folder <> "/ExampleSpecs.cs") != "",
            string.contains(settings, "\nfolder = '" <> folder <> "'\n"),
            list.map(written, string.contains(_, folder)),
            list.filter(files, fn(file) {
              string.contains(file.0 <> file.1, "specs/api")
            }),
          )
          |> should
          |> be_equal(#([0], True, True, [True, True, True, True], []))
          |> or_fail_with("each place should name the folder of the person")
        },
      ),
      it(
        "stack new api bobcat --folder ../other: refused with \"The folder ../other is not a folder of this repository. Give a path from the root.\", writes no file, with exit code 2",
        fn() {
          refused("../other")
          |> should
          |> be_equal(#(
            [
              #(
                "The folder ../other is not a folder of this repository. Give a path from the root.",
                2,
              ),
            ],
            True,
          ))
          |> or_fail_with("a folder outside the repository")
        },
      ),
      it(
        "stack new api bobcat --folder backend/dist/specs: refused with \"emrys reads no specification in a folder with the name dist. Choose another folder than backend/dist/specs.\", writes no file, with exit code 2",
        fn() {
          refused("backend/dist/specs")
          |> should
          |> be_equal(#(
            [
              #(
                "emrys reads no specification in a folder with the name dist. Choose another folder than backend/dist/specs.",
                2,
              ),
            ],
            True,
          ))
          |> or_fail_with("a folder that emrys does not read")
        },
      ),
      it(
        "stack new, with bobcat, serenity-js or dream_test: the prompt tells the agent to look first for the conventions of the project, the folders of its tests and the names of its projects, and to follow them; it permits another folder, and names each place that must agree: the settings of the stack, the adapter, the record, the example and the ignored folders",
        fn() {
          ["bobcat", "serenity-js", "dream_test"]
          |> list.map(fn(template) {
            let prompt =
              after_stack_new(["api", template])
              |> text_of("tools/adapters/api.md")
            // The part comes before the files that the agent creates.
            let part =
              string.split_once(
                prompt,
                "## Follow the conventions of the project\n",
              )
              |> result.try(fn(parts) {
                string.split_once(parts.1, "\n## What you create\n")
              })
              |> result.map(fn(parts) { parts.0 })
              |> result.unwrap("")
            [
              "how the repository keeps its tests: the folders, the names of the p",
              "Follow what you find", "move the project", "in `emrys.toml`;",
              "the adapter, `", "the record, `", "the example: move its file",
              "the ignored folders",
            ]
            |> list.filter(fn(words) { !string.contains(part, words) })
          })
          |> should
          |> be_equal([[], [], []])
          |> or_fail_with("the prompt should say how to follow the project")
        },
      ),
      it(
        "check, with features: [] in the map and the example of serenity-js for the stack web: \"warn  specs/web/specifications/example.spec.ts is the example of a template. It waits for the first feature of docs/feature-map.yml: then give it the id of a feature, or delete it.\", with exit code 0",
        fn() {
          let outcome =
            cli.run(["check"], files(with_the_example("features: []\n")))
          #(
            string.split(outcome.text, "\n")
              |> list.filter(string.contains(_, example)),
            cli.exit_code(outcome),
          )
          |> should
          |> be_equal(#(
            [
              "warn  "
              <> example
              <> " is the example of a template. It waits for the first feature of docs/feature-map.yml: then give it the id of a feature, or delete it.",
            ],
            0,
          ))
          |> or_fail_with("the example should wait for the first feature")
        },
      ),
      it(
        "check, with the first feature login in the map and the example of serenity-js for the stack web, still with the id \"example\": the fault that specs/web/specifications/example.spec.ts carries no feature id of docs/feature-map.yml, with exit code 1",
        fn() {
          let outcome =
            cli.run(
              ["check"],
              files(with_the_example(
                "features:\n  - id: login\n    name: Log in\n    horizon: now\n",
              )),
            )
          #(
            string.split(outcome.text, "\n")
              |> list.filter(string.contains(_, example)),
            cli.exit_code(outcome),
          )
          |> should
          |> be_equal(#(
            [
              "FAIL  "
              <> example
              <> " carries no feature id of docs/feature-map.yml. Add the id of its feature, in the form that the stack records give.",
            ],
            1,
          ))
          |> or_fail_with("the example should be a fault after that")
        },
      ),
    ]),
  )
}
