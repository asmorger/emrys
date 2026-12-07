import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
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
      it(
        "gives one table for each of the areas \"Set up\" and \"Run a change\", under a heading with the name of the area, in the order that the map declares them",
        fn() {
          cli.run(
            ["map", "render"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run a change\nfeatures:\n"
                  <> entry("b", "now", "[]")
                  <> "    area: run\n"
                  <> entry("a", "next", "[]")
                  <> "    area: set-up\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "## Set up\n\n| Feature | Id | Horizon | After | Brief | Records |\n| --- | --- | --- | --- | --- | --- |\n| A | a | next | none | none | 0 |\n\n## Run a change\n\n| Feature | Id | Horizon | After | Brief | Records |\n| --- | --- | --- | --- | --- | --- |\n| B | b | now | none | none | 0 |",
          )
          |> or_fail_with("each area should have its heading and its table")
        },
      ),
      it(
        "gives a last table \"No area\" for the feature \"a\" that has no area, after the table of the area \"Run a change\"",
        fn() {
          cli.run(
            ["map", "render"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: run\n    name: Run a change\nfeatures:\n"
                  <> entry("a", "now", "[]")
                  <> entry("b", "now", "[]")
                  <> "    area: run\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "## Run a change\n\n| Feature | Id | Horizon | After | Brief | Records |\n| --- | --- | --- | --- | --- | --- |\n| B | b | now | none | none | 0 |\n\n## No area\n\n| Feature | Id | Horizon | After | Brief | Records |\n| --- | --- | --- | --- | --- | --- |\n| A | a | now | none | none | 0 |",
          )
          |> or_fail_with("a feature with no area should not be hidden")
        },
      ),
      it(
        "gives the line \"Owner: Ana Ruiz\" under the heading \"## Set up\" and before its table, for the area \"set-up\" with the owner Ana Ruiz",
        fn() {
          cli.run(
            ["map", "render"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: set-up\n    name: Set up\n    owner: Ana Ruiz\n  - id: run\n    name: Run a change\nfeatures:\n"
                  <> entry("a", "next", "[]")
                  <> "    area: set-up\n"
                  <> entry("b", "now", "[]")
                  <> "    area: run\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "## Set up\n\nOwner: Ana Ruiz\n\n| Feature | Id | Horizon | After | Brief | Records |\n| --- | --- | --- | --- | --- | --- |\n| A | a | next | none | none | 0 |",
          )
          |> or_fail_with("the owner should be under the heading")
        },
      ),
      it(
        "gives no line \"Owner:\" under the heading \"## Run a change\", for an area with no owner",
        fn() {
          cli.run(
            ["map", "render"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: set-up\n    name: Set up\n    owner: Ana Ruiz\n  - id: run\n    name: Run a change\nfeatures:\n"
                  <> entry("a", "next", "[]")
                  <> "    area: set-up\n"
                  <> entry("b", "now", "[]")
                  <> "    area: run\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "## Run a change\n\n| Feature | Id | Horizon | After | Brief | Records |\n| --- | --- | --- | --- | --- | --- |\n| B | b | now | none | none | 0 |",
          )
          |> or_fail_with("an area with no owner should have no line Owner")
        },
      ),
      it(
        "gives the cell After \"c,area:run\" for the feature \"a\" after \"c\" and after the area \"run\"",
        fn() {
          cli.run(
            ["map", "render"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run a change\nfeatures:\n"
                  <> entry("a", "now", "[c]")
                  <> "    area: set-up\n    after_areas: [run]\n"
                  <> entry("c", "shipped", "[]")
                  <> "    area: run\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string("| A | a | now | c,area:run | none | 0 |")
          |> or_fail_with("the cell After should name the area")
        },
      ),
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
