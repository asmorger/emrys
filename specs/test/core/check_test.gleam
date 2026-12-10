import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import support/files.{files, files_changed}
import support/outcome.{be_a_refusal, be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

const map = #(
  "docs/feature-map.yml",
  "features:\n  - id: a\n    name: A\n    horizon: now\n",
)

const specification = #("specs/test/core/x_test.gleam", "feature(\"a\", [])")

pub fn tests() {
  describe(
    "The check of all files",
    feature("check", [
      it(
        "gives the lines of the briefs, the records, the map and the specification files, in this order, for a correct repository",
        fn() {
          cli.run(
            ["check"],
            files([map, brief("x", "a", ""), record("accepted"), specification]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/x.md (draft)\nok    checked 1 records\nok    docs/feature-map.yml (1 features, 1 now)\nok    checked 1 specification files for a feature id",
          )
          |> or_fail_with("the order should be the order of the gate")
        },
      ),
      it(
        "says that feature \"a\" has a brief in work already, for the second of two briefs",
        fn() {
          cli.run(
            ["map", "check"],
            files([map, brief("x", "a", ""), brief("y", "a", "")]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/briefs/y.md: feature \"a\" has a brief in work already. Only one brief for each feature. The second brief waits on its branch.\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("the second brief should wait")
        },
      ),
      it("says that two briefs change the contract", fn() {
        cli.run(
          ["map", "check"],
          files([
            map,
            brief("x", "a", "- Contract: yes"),
            brief("y", "none", "- Contract: yes"),
          ]),
        )
        |> should
        |> have_exit_code(1)
        |> be_a_report()
        |> be_equal(
          "FAIL  Two briefs change the contract: docs/briefs/x.md docs/briefs/y.md. Only one change to the contract can be in work.\n1 fault(s). Correct them and run the command again.",
        )
        |> or_fail_with("one change to the contract should be in work")
      }),
      it(
        "gives a warning and exit code 0 for a fault in a file that is not changed, with --changed",
        fn() {
          cli.run(
            ["check", "--changed"],
            files_changed([map, record("bad")], []),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "warn  docs/records/engine/1.md: Status is \"bad\". Use proposed, accepted, or superseded.\nok    checked 1 records\nok    docs/feature-map.yml (1 features, 1 now)",
          )
          |> or_fail_with("a file that is not changed should give a warning")
        },
      ),
      it(
        "gives a fault and exit code 1 for a fault in a changed file, with --changed",
        fn() {
          cli.run(
            ["check", "--changed"],
            files_changed([map, record("bad")], ["docs/records/engine/1.md"]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/engine/1.md: Status is \"bad\". Use proposed, accepted, or superseded.\nok    checked 1 records\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a changed file should give a fault")
        },
      ),
      it("refuses \"check --other\" with exit code 2", fn() {
        cli.run(["check", "--other"], files([map]))
        |> should
        |> have_exit_code(2)
        |> be_a_refusal()
        |> be_equal(
          "\"--other\" is not an option of \"emrys check\". Its options: --changed. Run \"emrys help check\" to see its form.",
        )
        |> or_fail_with("an unknown option should be refused")
      }),
    ]),
  )
}

fn brief(name: String, feature: String, more: String) {
  #(
    "docs/briefs/" <> name <> ".md",
    "# Brief: t\n\nStatus: draft\nFeature: " <> feature <> "\n" <> more <> "\n",
  )
}

fn record(status: String) {
  #(
    "docs/records/engine/1.md",
    "Status: " <> status <> "\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
  )
}
