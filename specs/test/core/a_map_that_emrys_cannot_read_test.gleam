//// A map that has a fault of YAML, or that has no list or no id where emrys
//// needs one, stops each command that reads it.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{Files}
import gleam/list
import gleam/string
import support/files as test_files
import support/spec.{feature}

/// The outcome of a command with this map, and the exit code.
fn with_map(map: String, words: List(String)) -> #(String, Int) {
  let outcome = cli.run(words, test_files.files([map_file(map), brief]))
  #(outcome.text, cli.exit_code(outcome))
}

fn map_file(text: String) -> #(String, String) {
  #("docs/feature-map.yml", text)
}

const brief = #(
  "docs/briefs/x.md",
  "# Brief: Late fees\n\nStatus: draft\nFeature: fees\n",
)

/// A tab at the start of line 3: YAML does not allow it.
const with_a_tab =
  "features:\n  - id: fees\n\tname: Late fees\n    horizon: now\n"

/// The lines that name the map, and if a line says that the map has no such
/// feature.
fn about_the_map(text: String) -> #(Int, Bool, Bool) {
  #(
    string.split(text, "\n")
      |> list.count(string.contains(_, "docs/feature-map.yml: ")),
    string.contains(text, "line 3"),
    string.contains(text, "is not in docs/feature-map.yml"),
  )
}

const correct = "\n1 fault(s). Correct them and run the command again."

pub fn tests() {
  describe(
    "A map that emrys cannot read",
    feature("check", [
      it(
        "map check, for a map with \"feature: []\", with \"features: x\" and with \"features: [\": each gives \"FAIL  docs/feature-map.yml: the map has no list \"features\". Write \"features:\", and below it one item \"- id: <id>\" for each feature. A map with no feature has \"features: []\".\", with exit code 1",
        fn() {
          ["feature: []\n", "features: x\n", "features: [\n"]
          |> list.map(with_map(_, ["map", "check"]))
          |> list.unique
          |> should
          |> be_equal([
            #(
              "FAIL  docs/feature-map.yml: the map has no list \"features\". Write \"features:\", and below it one item \"- id: <id>\" for each feature. A map with no feature has \"features: []\"."
                <> correct,
              1,
            ),
          ])
          |> or_fail_with("a map with no list of features is not an empty map")
        },
      ),
      it(
        "map check, for a map whose second feature has \"ID: fees\" in place of \"id: fees\": \"FAIL  docs/feature-map.yml: number 2 of the list \"features\" has no id. Write its line \"id: <id>\".\", with exit code 1",
        fn() {
          with_map(
            "features:\n  - id: a\n    name: A\n    horizon: now\n  - ID: fees\n    name: Late fees\n    horizon: now\n",
            ["map", "check"],
          )
          |> should
          |> be_equal(#(
            "FAIL  docs/feature-map.yml: number 2 of the list \"features\" has no id. Write its line \"id: <id>\"."
              <> correct,
            1,
          ))
          |> or_fail_with("a feature should not disappear")
        },
      ),
      it(
        "map check, for a map whose first area has a name and no id: \"FAIL  docs/feature-map.yml: number 1 of the list \"areas\" has no id. Write its line \"id: <id>\".\", with exit code 1",
        fn() {
          with_map("areas:\n  - name: Set up\nfeatures: []\n", ["map", "check"])
          |> should
          |> be_equal(#(
            "FAIL  docs/feature-map.yml: number 1 of the list \"areas\" has no id. Write its line \"id: <id>\"."
              <> correct,
            1,
          ))
          |> or_fail_with("an area should not disappear")
        },
      ),
      it(
        "map check, for a map with the one line \"features: []\": \"ok    docs/feature-map.yml (0 features, 0 now)\", with exit code 0",
        fn() {
          let outcome =
            cli.run(
              ["map", "check"],
              test_files.files([map_file("features: []\n")]),
            )
          #(outcome.text, cli.exit_code(outcome))
          |> should
          |> be_equal(#("ok    docs/feature-map.yml (0 features, 0 now)", 0))
          |> or_fail_with("a map can have no feature")
        },
      ),
      it(
        "map queue fees x, with a tab at the start of line 3 of the map: the fault of the map, which names line 3, and no line says that the feature fees is not in the map, with exit code 1",
        fn() {
          let #(text, code) =
            with_map(with_a_tab, ["map", "queue", "fees", "x"])
          #(about_the_map(text), code)
          |> should
          |> be_equal(#(#(1, True, False), 1))
          |> or_fail_with("the fault is in the map, and not in the feature")
        },
      ),
      it(
        "check, for a brief of the feature fees and a tab at the start of line 3 of the map: the fault of the map one time, and no line says that the feature fees is not in the map, with exit code 1",
        fn() {
          let #(text, code) = with_map(with_a_tab, ["check"])
          #(about_the_map(text), code)
          |> should
          |> be_equal(#(#(1, True, False), 1))
          |> or_fail_with("the fault is in the map, and not in the brief")
        },
      ),
      it(
        "brief advance x --by P, for the draft x on main and a tab at the start of line 3 of the map: the fault of the map, with exit code 1, and emrys creates no branch, makes no commit, does not start gh and does not change the brief",
        fn() {
          // A write, a start of a program, and each word to git stop the test.
          let outcome =
            cli.run(
              ["brief", "advance", "x", "--by", "P"],
              Files(
                ..test_files.files([
                  map_file(with_a_tab),
                  brief,
                  #(
                    "emrys.toml",
                    "ticket_system = 'github-issues'\ncreate_tickets = true\n",
                  ),
                ]),
                git: fn(words) { panic as string.join(words, " ") },
              ),
            )
          #(about_the_map(outcome.text), cli.exit_code(outcome))
          |> should
          |> be_equal(#(#(1, True, False), 1))
          |> or_fail_with("a decision should change nothing")
        },
      ),
    ]),
  )
}
