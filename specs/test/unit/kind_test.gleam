import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/feature_work
import emrys/kind.{Kind, Status}
import gleam/list
import gleam/result

pub fn tests() {
  describe("kind", [
    it("a bug has its own statuses", fn() {
      kind.faults(bug(), "Status: draft")
      |> should
      |> be_equal(["Status is \"draft\". Use one of: reported confirmed fixed."])
      |> or_fail_with("a bug has its own statuses")
    }),
    it("the first status has its rules only", fn() {
      kind.faults(bug(), "Status: reported")
      |> should
      |> be_equal(["no report"])
      |> or_fail_with("the first status has its rules only")
    }),
    it("a later status keeps the rules before it, in order", fn() {
      kind.faults(bug(), "Status: fixed")
      |> should
      |> be_equal(["no report", "no cause"])
      |> or_fail_with("a later status keeps the rules before it, in order")
    }),
    it("an absent status is a fault", fn() {
      kind.faults(bug(), "")
      |> should
      |> be_equal(["Status is \"\". Use one of: reported confirmed fixed."])
      |> or_fail_with("an absent status is a fault")
    }),
    it("the notes start at their status", fn() {
      kind.notes(bug(), "Status: reported")
      |> should
      |> be_equal([])
      |> or_fail_with("the notes start at their status")
    }),
    it("the notes stay at a later status", fn() {
      kind.notes(bug(), "Status: fixed")
      |> should
      |> be_equal(["seen"])
      |> or_fail_with("the notes stay at a later status")
    }),
    it("no notes for an unknown status", fn() {
      kind.notes(bug(), "Status: x")
      |> should
      |> be_equal([])
      |> or_fail_with("no notes for an unknown status")
    }),
    it("the feature has four statuses in order", fn() {
      list.map(feature_work.shape().statuses, fn(status) { status.name })
      |> should
      |> be_equal(["draft", "proposed", "accepted", "specified"])
      |> or_fail_with("the feature has four statuses in order")
    }),
    it("a bug has its own step", fn() {
      kind.step(bug(), "reported", "x", False)
      |> should
      |> be_equal(Ok(["confirm x"]))
      |> or_fail_with("a bug has its own step")
    }),
    it("a step of a bug that waits", fn() {
      kind.step(bug(), "confirmed", "x", True)
      |> should
      |> be_equal(Ok(["merge x"]))
      |> or_fail_with("a step of a bug that waits")
    }),
    it("a step of a bug that does not wait", fn() {
      kind.step(bug(), "confirmed", "x", False)
      |> should
      |> be_equal(Ok(["correct x"]))
      |> or_fail_with("a step of a bug that does not wait")
    }),
    it("no step for a status of a different kind", fn() {
      kind.step(bug(), "draft", "x", False)
      |> should
      |> be_equal(Error(
        "The status is not valid. Use one of: reported confirmed fixed.",
      ))
      |> or_fail_with("no step for a status of a different kind")
    }),
    it("a bug moves to its next status when its rules have no fault", fn() {
      kind.move(free_bug(), "Status: reported", "confirmed")
      |> result.map(fn(move) {
        #(
          kind.from(move),
          kind.to(move),
          kind.is_last(move),
          kind.entered(move),
          kind.written(move, "Status: reported\nOther: x"),
        )
      })
      |> should
      |> be_equal(
        Ok(#(
          "reported",
          "confirmed",
          False,
          ["a person confirmed it"],
          "Status: confirmed\nOther: x",
        )),
      )
      |> or_fail_with(
        "a bug moves to its next status when its rules have no fault",
      )
    }),
    it("a move has the faults of the new status", fn() {
      kind.move(bug(), "Status: reported", "confirmed")
      |> should
      |> be_equal(Error(kind.HasFaults(["no report", "no cause"])))
      |> or_fail_with("a move has the faults of the new status")
    }),
    it("a move of two steps", fn() {
      kind.move(free_bug(), "Status: reported", "fixed")
      |> should
      |> be_equal(Error(kind.NotNext("reported", Ok("confirmed"))))
      |> or_fail_with("a move of two steps")
    }),
    it("a move back", fn() {
      kind.move(free_bug(), "Status: confirmed", "reported")
      |> should
      |> be_equal(Error(kind.NotNext("confirmed", Ok("fixed"))))
      |> or_fail_with("a move back")
    }),
    it("a move from the last status", fn() {
      kind.move(free_bug(), "Status: fixed", "fixed")
      |> should
      |> be_equal(Error(kind.NotNext("fixed", Error(Nil))))
      |> or_fail_with("a move from the last status")
    }),
    it("a move to a status of a different kind", fn() {
      kind.move(free_bug(), "Status: reported", "draft")
      |> should
      |> be_equal(Error(kind.UnknownStatus))
      |> or_fail_with("a move to a status of a different kind")
    }),
    it("a move from a status that is not known", fn() {
      kind.move(free_bug(), "Status: odd", "confirmed")
      |> should
      |> be_equal(Error(kind.CurrentNotValid("odd")))
      |> or_fail_with("a move from a status that is not known")
    }),
    it("the new status is read before the current one", fn() {
      kind.move(free_bug(), "Status: odd", "draft")
      |> should
      |> be_equal(Error(kind.UnknownStatus))
      |> or_fail_with("the new status is read before the current one")
    }),
    it("the first, the last, and the statuses after one", fn() {
      #(
        kind.first(free_bug()),
        kind.last(free_bug()),
        kind.after(free_bug(), "reported"),
        kind.after(free_bug(), "fixed"),
        kind.after(free_bug(), "odd"),
      )
      |> should
      |> be_equal(#(
        Ok("reported"),
        Ok("fixed"),
        Ok(["confirmed", "fixed"]),
        Ok([]),
        Error(Nil),
      ))
      |> or_fail_with("the order of the statuses")
    }),
    it("a move to the last status says so", fn() {
      kind.move(free_bug(), "Status: confirmed", "fixed")
      |> result.map(kind.is_last)
      |> should
      |> be_equal(Ok(True))
      |> or_fail_with("a move to the last status")
    }),
  ])
}

/// The bug with no rules.
fn free_bug() -> kind.Kind {
  Kind(
    ..bug(),
    statuses: list.map(bug().statuses, fn(status) {
      Status(..status, rules: [])
    }),
  )
}

fn bug() -> kind.Kind {
  Kind(name: "bug", statuses: [
    Status(
      name: "reported",
      rules: [fn(_) { ["no report"] }],
      notes: [],
      step: fn(name, _) { ["confirm " <> name] },
      entered: fn() { [] },
    ),
    Status(
      name: "confirmed",
      rules: [fn(_) { ["no cause"] }],
      notes: [
        fn(_) { ["seen"] },
      ],
      step: fn(name, waits) {
        case waits {
          True -> ["merge " <> name]
          False -> ["correct " <> name]
        }
      },
      entered: fn() { ["a person confirmed it"] },
    ),
    Status(
      name: "fixed",
      rules: [],
      notes: [],
      step: fn(_, _) { [] },
      entered: fn() { ["done"] },
    ),
  ])
}
