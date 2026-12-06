import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/record

pub fn tests() {
  describe("record", [
    it("the status proposed is correct", fn() {
      record.faults(
        "r.md",
        "Status: proposed\n## Decision or non-goal\nx\n## Reason\ny\n",
        fn(path) { path == "here.md" },
        [],
      )
      |> should
      |> be_equal([])
      |> or_fail_with("the status proposed is correct")
    }),
    it("the status accepted is correct", fn() {
      record.faults(
        "r.md",
        "Status: accepted\n## Decision or non-goal\nx\n## Reason\ny\n",
        fn(path) { path == "here.md" },
        [],
      )
      |> should
      |> be_equal([])
      |> or_fail_with("the status accepted is correct")
    }),
    it("the status () is not correct", fn() {
      record.faults(
        "r.md",
        "Status: \n## Decision or non-goal\nx\n## Reason\ny\n",
        fn(path) { path == "here.md" },
        [],
      )
      |> should
      |> be_equal([
        "r.md: Status is \"\". Use proposed, accepted, or superseded.",
      ])
      |> or_fail_with("the status () is not correct")
    }),
    it("the status (draft) is not correct", fn() {
      record.faults(
        "r.md",
        "Status: draft\n## Decision or non-goal\nx\n## Reason\ny\n",
        fn(path) { path == "here.md" },
        [],
      )
      |> should
      |> be_equal([
        "r.md: Status is \"draft\". Use proposed, accepted, or superseded.",
      ])
      |> or_fail_with("the status (draft) is not correct")
    }),
    it("the status (Accepted) is not correct", fn() {
      record.faults(
        "r.md",
        "Status: Accepted\n## Decision or non-goal\nx\n## Reason\ny\n",
        fn(path) { path == "here.md" },
        [],
      )
      |> should
      |> be_equal([
        "r.md: Status is \"Accepted\". Use proposed, accepted, or superseded.",
      ])
      |> or_fail_with("the status (Accepted) is not correct")
    }),
    it("the status (shipped) is not correct", fn() {
      record.faults(
        "r.md",
        "Status: shipped\n## Decision or non-goal\nx\n## Reason\ny\n",
        fn(path) { path == "here.md" },
        [],
      )
      |> should
      |> be_equal([
        "r.md: Status is \"shipped\". Use proposed, accepted, or superseded.",
      ])
      |> or_fail_with("the status (shipped) is not correct")
    }),
    it("superseded by a file that exists", fn() {
      record.faults(
        "r.md",
        "Status: superseded\nSuperseded by: here.md\n## Decision or non-goal\nx\n## Reason\ny\n",
        fn(path) { path == "here.md" },
        [],
      )
      |> should
      |> be_equal([])
      |> or_fail_with("superseded by a file that exists")
    }),
    it("superseded by an absent file", fn() {
      record.faults(
        "r.md",
        "Status: superseded\nSuperseded by: gone.md\n## Decision or non-goal\nx\n## Reason\ny\n",
        fn(path) { path == "here.md" },
        [],
      )
      |> should
      |> be_equal([
        "r.md: The status is superseded, but \"Superseded by:\" does not give a record that exists.",
      ])
      |> or_fail_with("superseded by an absent file")
    }),
    it("superseded by nothing", fn() {
      record.faults(
        "r.md",
        "Status: superseded\nSuperseded by:\n## Decision or non-goal\nx\n## Reason\ny\n",
        fn(path) { path == "here.md" },
        [],
      )
      |> should
      |> be_equal([
        "r.md: The status is superseded, but \"Superseded by:\" does not give a record that exists.",
      ])
      |> or_fail_with("superseded by nothing")
    }),
    it("an accepted record does not need the file", fn() {
      record.faults(
        "r.md",
        "Status: accepted\nSuperseded by: gone.md\n## Decision or non-goal\nx\n## Reason\ny\n",
        fn(path) { path == "here.md" },
        [],
      )
      |> should
      |> be_equal([])
      |> or_fail_with("an accepted record does not need the file")
    }),
    it("no decision", fn() {
      record.faults(
        "r.md",
        "Status: accepted\n## Reason\ny\n",
        fn(path) { path == "here.md" },
        [],
      )
      |> should
      |> be_equal(["r.md: \"## Decision or non-goal\" is empty."])
      |> or_fail_with("no decision")
    }),
    it("no reason", fn() {
      record.faults(
        "r.md",
        "Status: accepted\n## Decision or non-goal\nx\n",
        fn(path) { path == "here.md" },
        [],
      )
      |> should
      |> be_equal([
        "r.md: \"## Reason\" is empty. A record without a reason has no value.",
      ])
      |> or_fail_with("no reason")
    }),
    it("an empty text has each fault in order", fn() {
      record.faults("r.md", "", fn(path) { path == "here.md" }, [])
      |> should
      |> be_equal([
        "r.md: Status is \"\". Use proposed, accepted, or superseded.",
        "r.md: \"## Decision or non-goal\" is empty.",
        "r.md: \"## Reason\" is empty. A record without a reason has no value.",
      ])
      |> or_fail_with("an empty text has each fault in order")
    }),
    it("a feature of the map", fn() {
      record.faults(
        "docs/records/features/a/1.md",
        "Status: accepted\n## Decision or non-goal\nx\n## Reason\ny\n",
        fn(path) { path == "here.md" },
        ["a"],
      )
      |> should
      |> be_equal([])
      |> or_fail_with("a feature of the map")
    }),
    it("a feature that is not in the map", fn() {
      record.faults(
        "docs/records/features/zz/1.md",
        "Status: accepted\n## Decision or non-goal\nx\n## Reason\ny\n",
        fn(path) { path == "here.md" },
        ["a"],
      )
      |> should
      |> be_equal([
        "docs/records/features/zz/1.md: The folder \"zz\" is not a feature id in docs/feature-map.yml.",
      ])
      |> or_fail_with("a feature that is not in the map")
    }),
    it("a folder that only contains the id", fn() {
      record.faults(
        "docs/records/features/ab/1.md",
        "Status: accepted\n## Decision or non-goal\nx\n## Reason\ny\n",
        fn(path) { path == "here.md" },
        ["a"],
      )
      |> should
      |> be_equal([
        "docs/records/features/ab/1.md: The folder \"ab\" is not a feature id in docs/feature-map.yml.",
      ])
      |> or_fail_with("a folder that only contains the id")
    }),
    it("an engine record has no feature", fn() {
      record.faults(
        "docs/records/engine/1.md",
        "Status: accepted\n## Decision or non-goal\nx\n## Reason\ny\n",
        fn(path) { path == "here.md" },
        [],
      )
      |> should
      |> be_equal([])
      |> or_fail_with("an engine record has no feature")
    }),
  ])
}
