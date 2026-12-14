import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import support/files.{files, files_to_write}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

const map = #(
  "docs/feature-map.yml",
  "areas:\n  - id: set-up\n    name: Set up\nfeatures:\n  - id: a\n    name: A\n    horizon: now\n    area: set-up\n",
)

const template = #(
  "templates/record.md",
  "# 0000. <title>\n\nStatus: proposed\nDate: <YYYY-MM-DD>\nLevel: <level>\nFeature: <id>\nArea: <id>\nSuperseded by:\n",
)

pub fn tests() {
  describe(
    "The records of an area",
    feature("context", [
      it(
        "emrys record new area set-up cache-in-memory creates docs/records/areas/set-up/0001-cache-in-memory.md with \"Level: area\" and \"Area: set-up\", and no line \"Feature:\"",
        fn() {
          cli.run(
            ["record", "new", "area", "set-up", "cache-in-memory"],
            files_to_write(
              [map, template],
              "docs/records/areas/set-up/0001-cache-in-memory.md",
              "# 0001. <title>\n\nStatus: proposed\nDate: 2026-12-02\nLevel: area\nArea: set-up\nSuperseded by:\n",
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    created docs/records/areas/set-up/0001-cache-in-memory.md\n      Write one decision or one non-goal, and its reason. Do not describe behavior.",
          )
          |> or_fail_with("the record should name its area")
        },
      ),
      it(
        "emrys record new area ghost x says \"Area \"ghost\" is not in docs/feature-map.yml. The id comes before the name: emrys record new area <area> <name>\", writes no file, with exit code 1",
        fn() {
          cli.run(
            ["record", "new", "area", "ghost", "x"],
            files([map, template]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  Area \"ghost\" is not in docs/feature-map.yml. The id comes before the name: emrys record new area <area> <name>",
          )
          |> or_fail_with("an area that the map does not declare")
        },
      ),
      it(
        "emrys record new area x says \"An area record needs the area id: emrys record new area <area> <name>\", writes no file, with exit code 1",
        fn() {
          cli.run(["record", "new", "area", "x"], files([map, template]))
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  An area record needs the area id: emrys record new area <area> <name>",
          )
          |> or_fail_with("an area record needs its id")
        },
      ),
      it(
        "emrys record check says that the folder \"ghost\" of docs/records/areas/ghost/0001-x.md is not an area id in docs/feature-map.yml, with exit code 1",
        fn() {
          cli.run(
            ["record", "check"],
            files([
              map,
              #(
                "docs/records/areas/ghost/0001-x.md",
                "# 0001. T\n\nStatus: accepted\nSuperseded by:\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/areas/ghost/0001-x.md: The folder \"ghost\" is not an area id in docs/feature-map.yml.\nok    checked 1 records\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("the folder should be an area of the map")
        },
      ),
    ]),
  )
}
