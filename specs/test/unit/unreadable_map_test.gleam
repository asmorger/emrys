import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/list
import gleam/string
import support/files.{files}
import support/spec.{feature}

pub fn tests() {
  describe(
    "a map that does not read",
    feature("check", [
      it(
        "areas with no value: a map with no areas. Areas that are not a list: a fault",
        fn() {
          [
            map_check("areas:\nfeatures: []\n"),
            map_check("areas: x\nfeatures: []\n"),
          ]
          |> should
          |> be_equal([
            "ok    docs/feature-map.yml (0 features, 0 now)",
            "FAIL  docs/feature-map.yml: \"areas\" is not a list. Write \"areas:\", and below it one item \"- id: <id>\" for each area.\n1 fault(s). Correct them and run the command again.",
          ])
          |> or_fail_with("the areas are optional, and a list")
        },
      ),
      it(
        "features with no value, and an empty file: the map has no list of features",
        fn() {
          ["features:\n", ""]
          |> list.map(fn(map) {
            string.contains(map_check(map), "the map has no list \"features\"")
          })
          |> should
          |> be_equal([True, True])
          |> or_fail_with("only an empty list is a map with no feature")
        },
      ),
      it(
        "a word that the map does not know, horison: not a fault of the map",
        fn() {
          map_check(
            "features:\n  - id: a\n    name: A\n    horizon: now\n    horison: next\n",
          )
          |> should
          |> be_equal("ok    docs/feature-map.yml (1 features, 1 now)")
          |> or_fail_with("a key that the map does not know is not read")
        },
      ),
      it(
        "each command that reads the map, with a tab in it: the fault of the map, and exit code 1",
        fn() {
          let files =
            files([
              #("docs/feature-map.yml", "features:\n  - id: a\n\tname: A\n"),
              #(
                "docs/briefs/x.md",
                "# Brief: X\n\nStatus: specified\nFeature: a\n",
              ),
              #("templates/record.md", "# x\n"),
              #("templates/brief.md", "# x\n"),
            ])
          [
            ["check"],
            ["map", "check"],
            ["map", "list"],
            ["map", "next"],
            ["map", "queue", "a", "x"],
            ["brief", "new", "y", "a"],
            ["brief", "next", "x"],
            ["brief", "check", "x"],
            ["brief", "advance", "x", "--by", "P"],
            ["brief", "advance", "x", "--by", "P", "--fast-forward"],
            ["brief", "drop", "x", "--by", "P", "--reason", "r"],
            ["brief", "close", "x"],
            ["brief", "sync", "x"],
            ["context", "a"],
            ["context", "x"],
            ["spec", "list", "a"],
            ["spec", "list", "a", "--pending"],
            ["spec", "check"],
            ["feature", "verify", "a"],
            ["record", "check"],
            ["record", "new", "feature", "a", "x"],
            ["record", "new", "area", "a", "x"],
          ]
          |> list.filter(fn(words) {
            let outcome = cli.run(words, files)
            !string.contains(
              outcome.text,
              "FAIL  docs/feature-map.yml: yaml parse error at line 3",
            )
            || cli.exit_code(outcome) != 1
          })
          |> should
          |> be_equal([])
          |> or_fail_with("no command should go on with an empty map")
        },
      ),
    ]),
  )
}

/// What the check of the map says for this text.
fn map_check(map: String) -> String {
  cli.run(["map", "check"], files([#("docs/feature-map.yml", map)])).text
}
