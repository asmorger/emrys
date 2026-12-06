import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/string
import support/files.{files}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

const engine = "docs/records/engine/1.md"

pub fn tests() {
  describe(
    "The check of the records",
    feature("check", [
      it("answers \"ok, checked 1 records\" for one correct record", fn() {
        check([#(engine, record("accepted", "", "We do x.", "Because."))])
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal("ok    checked 1 records")
        |> or_fail_with("a record should be correct")
      }),
      it("accepts a correct record with Windows line endings", fn() {
        check([
          #(
            engine,
            string.replace(record("proposed", "", "x", "y"), "\n", "\r\n"),
          ),
        ])
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal("ok    checked 1 records")
        |> or_fail_with("a line ending should not make a section empty")
      }),
      it(
        "says that the status \"draft\" must be proposed, accepted or superseded, and then that 1 record is checked, with exit code 1",
        fn() {
          check([#(engine, record("draft", "", "We do x.", "Because."))])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/engine/1.md: Status is \"draft\". Use proposed, accepted, or superseded.\nok    checked 1 records\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a wrong status should be a fault")
        },
      ),
      it(
        "says that \"Superseded by:\" does not give a record that exists, for a superseded record with a file that does not exist",
        fn() {
          check([
            #(
              engine,
              record("superseded", "docs/ghost.md", "We do x.", "Because."),
            ),
          ])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/engine/1.md: The status is superseded, but \"Superseded by:\" does not give a record that exists.\nok    checked 1 records\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a file that does not exist should be a fault")
        },
      ),
      it(
        "says that both sections are empty when they hold the text of the template",
        fn() {
          check([
            #(engine, record("proposed", "", "<Two sentences.>", "- <Why>")),
          ])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/engine/1.md: \"## Decision or non-goal\" is empty.\nFAIL  docs/records/engine/1.md: \"## Reason\" is empty. A record without a reason has no value.\nok    checked 1 records\n2 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("text of the template should be empty")
        },
      ),
    ]),
  )
}

fn check(content: List(#(String, String))) -> cli.Outcome {
  cli.run(["record", "check"], files(content))
}

fn record(status: String, by: String, decision: String, reason: String) {
  "# 0001. T\n\nStatus: "
  <> status
  <> "\nSuperseded by: "
  <> by
  <> "\n\n## Decision or non-goal\n"
  <> decision
  <> "\n\n## Reason\n"
  <> reason
  <> "\n\n## Consequences\nc\n"
}
