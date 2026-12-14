import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import support/files.{files, files_to_write}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

const map = #(
  "docs/feature-map.yml",
  "features:\n  - id: a\n    name: A\n    horizon: now\n",
)

const template = #(
  "templates/record.md",
  "# 0000. <title>\n\nStatus: proposed\nDate: <YYYY-MM-DD>\nLevel: <level>\nFeature: <id>\nSuperseded by:\n",
)

pub fn tests() {
  describe(
    "A new record",
    feature("notes", [
      it(
        "creates docs/records/engine/0001-one.md, with the number, the date and the level, and no line \"Feature:\"",
        fn() {
          cli.run(
            ["record", "new", "engine", "one"],
            files_to_write(
              [map, template],
              "docs/records/engine/0001-one.md",
              "# 0001. <title>\n\nStatus: proposed\nDate: 2026-12-02\nLevel: engine\nSuperseded by:\n",
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    created docs/records/engine/0001-one.md\n      Write one decision or one non-goal, and its reason. Do not describe behavior.",
          )
          |> or_fail_with("the record should be created")
        },
      ),
      it(
        "creates docs/records/features/a/0001-f.md, with \"Feature: a\", for the feature \"a\"",
        fn() {
          cli.run(
            ["record", "new", "feature", "a", "f"],
            files_to_write(
              [map, template],
              "docs/records/features/a/0001-f.md",
              "# 0001. <title>\n\nStatus: proposed\nDate: 2026-12-02\nLevel: feature\nFeature: a\nSuperseded by:\n",
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    created docs/records/features/a/0001-f.md\n      Write one decision or one non-goal, and its reason. Do not describe behavior.",
          )
          |> or_fail_with("the record should name its feature")
        },
      ),
      it("gives the number 0004 to a new record after 0001 and 0003", fn() {
        cli.run(
          ["record", "new", "engine", "four"],
          files_to_write(
            [
              map,
              template,
              #("docs/records/engine/0001-a.md", "x"),
              #("docs/records/engine/0003-c.md", "x"),
            ],
            "docs/records/engine/0004-four.md",
            "# 0004. <title>\n\nStatus: proposed\nDate: 2026-12-02\nLevel: engine\nSuperseded by:\n",
          ),
        )
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal(
          "ok    created docs/records/engine/0004-four.md\n      Write one decision or one non-goal, and its reason. Do not describe behavior.",
        )
        |> or_fail_with("the highest number should count")
      }),
      it(
        "says that the feature \"ghost\" is not in the map, with exit code 1, and does not write",
        fn() {
          cli.run(
            ["record", "new", "feature", "ghost", "f"],
            files([map, template]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  Feature \"ghost\" is not in docs/feature-map.yml. The id comes before the name: emrys record new feature <id> <name>",
          )
          |> or_fail_with("a feature should be in the map")
        },
      ),
    ]),
  )
}
