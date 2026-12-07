import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/record.{
  Accepted, NoDecision, NoReason, NoSuccessor, NoSuccessorRecord,
  NotAFeatureFolder, NotAStatus, NumberUsedTwice, Proposed, StatusNotAllowed,
  Superseded,
}

pub fn tests() {
  describe("the status of a record", [
    it("proposed and accepted", fn() {
      #(record.status("Status: proposed"), record.status("Status: accepted"))
      |> should
      |> be_equal(#(Ok(Proposed), Ok(Accepted)))
      |> or_fail_with("proposed and accepted")
    }),
    it("superseded names the record that replaces it", fn() {
      record.status("Status: superseded\nSuperseded by: docs/records/x.md\n")
      |> should
      |> be_equal(Ok(Superseded("docs/records/x.md")))
      |> or_fail_with("superseded names its successor")
    }),
    it("superseded with no successor is no status", fn() {
      record.status("Status: superseded\nSuperseded by:\n")
      |> should
      |> be_equal(Error(NoSuccessor))
      |> or_fail_with("superseded with no successor")
    }),
    it("a different text, or no line, is no status", fn() {
      #(record.status("Status: done"), record.status(""))
      |> should
      |> be_equal(#(Error(NotAStatus("done")), Error(NotAStatus(""))))
      |> or_fail_with("a different text is no status")
    }),
    it("a superseded record is not in force, with or without a successor", fn() {
      #(
        record.in_force("Status: superseded\nSuperseded by: x\n"),
        record.in_force("Status: superseded\n"),
        record.in_force("Status: accepted\n"),
      )
      |> should
      |> be_equal(#(False, False, True))
      |> or_fail_with("in force")
    }),
    it("the faults of a record, as values, in their order", fn() {
      record.record_faults(
        "docs/records/features/ghost/0001-x.md",
        "Status: superseded\nSuperseded by: docs/records/y.md\n",
        fn(_) { False },
        ["a"],
      )
      |> should
      |> be_equal([
        NoSuccessorRecord,
        NoDecision,
        NoReason,
        NotAFeatureFolder("ghost"),
      ])
      |> or_fail_with("the faults of a record")
    }),
    it("a status that a record does not have", fn() {
      record.record_faults(
        "docs/records/engine/0001-x.md",
        "Status: done\n## Decision or non-goal\nx\n## Reason\ny\n",
        fn(_) { True },
        [],
      )
      |> should
      |> be_equal([StatusNotAllowed("done")])
      |> or_fail_with("a status that is not allowed")
    }),
    it("the words of a number used two times", fn() {
      record.describe_fault(
        "docs/records/engine/0002-a.md",
        NumberUsedTwice(2, ["docs/records/engine/0002-b.md"], 3),
      )
      |> should
      |> be_equal(
        "docs/records/engine/0002-a.md: The number 0002 is also used by docs/records/engine/0002-b.md. Give one of them the next number of the folder, 0003, and change each link to it.",
      )
      |> or_fail_with("the words of a number used two times")
    }),
  ])
}
