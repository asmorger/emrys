import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer}
import gleam/list
import gleam/string
import support/files.{files}
import support/spec.{feature}

const map = #(
  "docs/feature-map.yml",
  "features:\n  - id: a\n    name: A\n    horizon: now\n",
)

const model = #("docs/architecture/emrys.c4", "model {}")

const for_a_brief =
  "# The architecture model: this brief may change the architecture."

pub fn tests() {
  describe(
    "context: the architecture model",
    feature("context", [
      it("a brief with Architecture: no: no section of the model", fn() {
        lines([map, model, brief("- Architecture: no\n")], "x")
        |> should
        |> be_equal([
          "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.",
          "AGENTS.md",
          "docs/briefs/x.md",
          "docs/feature-map.yml",
          "# Specifications that carry the feature id \"a\":",
        ])
        |> or_fail_with("no model")
      }),
      it(
        "a brief whose Part 2 is not written yet: the section of the model, as with Architecture: yes",
        fn() {
          lines([map, model, brief("")], "x")
          |> has_model(for_a_brief, ["docs/architecture/emrys.c4"])
          |> or_fail_with("no Part 2")
        },
      ),
      it(
        "a brief with the placeholder of the template in Architecture: the section of the model",
        fn() {
          lines(
            [map, model, brief("- Architecture: <yes or no. Yes when ...>\n")],
            "x",
          )
          |> has_model(for_a_brief, ["docs/architecture/emrys.c4"])
          |> or_fail_with("the placeholder")
        },
      ),
      it(
        "a feature id with no brief: the section of the model, for a change of the feature",
        fn() {
          lines([map, model], "a")
          |> has_model(
            "# The architecture model: a change of this feature may change the architecture.",
            ["docs/architecture/emrys.c4"],
          )
          |> or_fail_with("a feature id")
        },
      ),
      it(
        "a brief with Architecture: yes and no folder of the model: no section, and no fault",
        fn() {
          lines([map, brief("- Architecture: yes\n")], "x")
          |> list.any(string.contains(_, "architecture model"))
          |> should
          |> be_equal(False)
          |> or_fail_with("no folder")
        },
      ),
      it(
        "model_folder = \"design\" and a brief with Architecture: yes: the section lists design/model.c4, and nothing of docs/architecture",
        fn() {
          lines(
            [
              map,
              model,
              #("design/model.c4", "model {}"),
              #("emrys.toml", "model_folder = 'design'\n"),
              brief("- Architecture: yes\n"),
            ],
            "x",
          )
          |> has_model(for_a_brief, ["design/model.c4"])
          |> or_fail_with("the folder of the settings")
        },
      ),
      it(
        "a model of two files, one in a folder: each file, in the order of the paths",
        fn() {
          lines(
            [
              map,
              #("docs/architecture/views/change.c4", "views {}"),
              model,
              brief("- Architecture: yes\n"),
            ],
            "x",
          )
          |> has_model(for_a_brief, [
            "docs/architecture/emrys.c4",
            "docs/architecture/views/change.c4",
          ])
          |> or_fail_with("two files")
        },
      ),
    ]),
  )
}

fn brief(triggers: String) -> #(String, String) {
  #(
    "docs/briefs/x.md",
    "Status: proposed\nFeature: a\n\n## Review triggers\n" <> triggers,
  )
}

fn lines(repository: List(#(String, String)), name: String) -> List(String) {
  case cli.run(["context", name], files(repository)) {
    Answer(text) -> string.split(text, "\n")
    _ -> ["not an answer"]
  }
}

/// The heading of the model, and the lines after it up to the next heading.
fn has_model(lines: List(String), heading: String, paths: List(String)) {
  lines
  |> list.drop_while(fn(line) { line != heading })
  |> list.drop(1)
  |> list.take_while(fn(line) { !string.starts_with(line, "#") })
  |> should
  |> be_equal(paths)
}
