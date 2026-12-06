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

pub fn tests() {
  describe(
    "The status of a brief",
    feature("brief", [
      it(
        "changes a complete draft to proposed, and says that the Product Owner decides it",
        fn() {
          cli.run(
            ["brief", "status", "x", "proposed"],
            files_to_write(
              [map, #("docs/briefs/x.md", full("draft"))],
              "docs/briefs/x.md",
              full("proposed"),
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/x.md: draft -> proposed\n      This status is the decision of the Product Owner. Next: a developer writes Part 2 with the skill emrys-plan.",
          )
          |> or_fail_with("the status should change")
        },
      ),
      it(
        "says that the next status of a draft is \"proposed\", for accepted, with exit code 1, and does not write",
        fn() {
          cli.run(
            ["brief", "status", "x", "accepted"],
            files([map, #("docs/briefs/x.md", full("draft"))]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  A brief moves one step at a time. The status is \"draft\", so the next status is \"proposed\".",
          )
          |> or_fail_with("a brief should move one step")
        },
      ),
      it(
        "gives each fault of an empty draft that cannot become proposed, with exit code 1, and does not write",
        fn() {
          cli.run(
            ["brief", "status", "x", "proposed"],
            files([
              map,
              #("docs/briefs/x.md", "# Brief: t\n\nStatus: draft\nFeature: a\n"),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/briefs/x.md cannot become \"proposed\":\n      - \"## Why\" is empty. Write the problem, and why now.\n      - \"## Done when\" is empty. Write one sentence that a person can check.\n      - \"## Goals\" has no item.\n      - \"## Non-goals\" has no item. Write one thing that this change does not do.\n      - \"## Examples from the domain\" has no row with a source. Add one row of real input and expected output.",
          )
          |> or_fail_with("each fault should have its line")
        },
      ),
      it("says that \"specified\" is the last status", fn() {
        cli.run(
          ["brief", "status", "x", "specified"],
          files([map, #("docs/briefs/x.md", full("specified"))]),
        )
        |> should
        |> have_exit_code(1)
        |> be_a_report()
        |> be_equal(
          "FAIL  A brief moves one step at a time. The status is \"specified\", and it is the last one.",
        )
        |> or_fail_with("the last status should have no next one")
      }),
    ]),
  )
}

fn full(status: String) -> String {
  "# Brief: t\n\nStatus: "
  <> status
  <> "\nFeature: a\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n"
}
