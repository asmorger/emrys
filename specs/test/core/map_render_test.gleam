import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/string
import support/files.{files}
import support/outcome.{be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The Feature Map as a table",
    feature("map", [
      it(
        "gives a row with A, a, now, \"b,c\", \"x (draft)\" and 0 for the feature \"a\" after \"b\" and \"c\", with its brief \"x\"",
        fn() {
          cli.run(
            ["map", "render"],
            files([
              #(
                "docs/feature-map.yml",
                "features:\n"
                  <> string.concat([
                  entry("a", "now", "[b, c]"),
                  entry("b", "next", "[]"),
                  entry("c", "later", "[]"),
                ]),
              ),
              #("docs/briefs/x.md", "Status: draft\nFeature: a\n"),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "| Feature | Id | Horizon | After | Brief | Records |\n| --- | --- | --- | --- | --- | --- |\n| A | a | now | b,c | x (draft) | 0 |\n| B | b | next | none | none | 0 |\n| C | c | later | none | none | 0 |",
          )
          |> or_fail_with("the row should have each value")
        },
      ),
      it(
        "counts 2 records for the feature \"a\", and not the text file or the record in a lower folder",
        fn() {
          cli.run(
            ["map", "render"],
            files([
              #(
                "docs/feature-map.yml",
                "features:\n" <> string.concat([entry("a", "now", "[]")]),
              ),
              #("docs/records/features/a/1.md", "x"),
              #("docs/records/features/a/2.md", "x"),
              #("docs/records/features/a/n.txt", "x"),
              #("docs/records/features/a/sub/3.md", "x"),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "| Feature | Id | Horizon | After | Brief | Records |\n| --- | --- | --- | --- | --- | --- |\n| A | a | now | none | none | 2 |",
          )
          |> or_fail_with("only the records of the folder should count")
        },
      ),
      it("names the maintenance briefs x and y below the table", fn() {
        cli.run(
          ["map", "render"],
          files([
            #(
              "docs/feature-map.yml",
              "features:\n" <> string.concat([entry("a", "now", "[]")]),
            ),
            #("docs/briefs/x.md", "Status: draft\nFeature: none\n"),
            #("docs/briefs/y.md", "Status: draft\nFeature: none\n"),
          ]),
        )
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal(
          "| Feature | Id | Horizon | After | Brief | Records |\n| --- | --- | --- | --- | --- | --- |\n| A | a | now | none | none | 0 |\n\nMaintenance briefs (Feature: none): x y",
        )
        |> or_fail_with("the briefs should be named below the table")
      }),
    ]),
  )
}

fn entry(id: String, horizon: String, after: String) -> String {
  "  - id: "
  <> id
  <> "\n    name: "
  <> string.uppercase(id)
  <> "\n    horizon: "
  <> horizon
  <> "\n    after: "
  <> after
  <> "\n"
}
