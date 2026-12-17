import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief
import emrys/feature_work
import emrys/kind.{Kind, NotAStatus, Status}
import gleam/list
import gleam/option.{None, Some}
import gleam/result

/// The faults of the kind "bug" of these tests: a kind gives its own.
type BugFault {
  NoReport
  NoCause
}

pub fn tests() {
  describe("kind", [
    it("a bug has its own statuses", fn() {
      kind.faults(bug(), at("draft"))
      |> should
      |> be_equal(
        Error(NotAStatus("draft", ["reported", "confirmed", "fixed"])),
      )
      |> or_fail_with("a bug has its own statuses")
    }),
    it("the first status has its rules only", fn() {
      kind.faults(bug(), at("reported"))
      |> should
      |> be_equal(Ok([NoReport]))
      |> or_fail_with("the first status has its rules only")
    }),
    it("a later status keeps the rules before it, in order", fn() {
      kind.faults(bug(), at("fixed"))
      |> should
      |> be_equal(Ok([NoReport, NoCause]))
      |> or_fail_with("a later status keeps the rules before it, in order")
    }),
    it("an absent status is not a status of the kind", fn() {
      kind.faults(bug(), brief.parse("docs/briefs/b.md", ""))
      |> should
      |> be_equal(Error(NotAStatus("", ["reported", "confirmed", "fixed"])))
      |> or_fail_with("an absent status is not a status of the kind")
    }),
    it("the faults at a status that the brief does not have yet", fn() {
      kind.faults_at(bug(), at("reported"), "fixed")
      |> should
      |> be_equal(Ok([NoReport, NoCause]))
      |> or_fail_with("the faults at a later status")
    }),
    it("the notes start at their status", fn() {
      kind.notes(bug(), at("reported"))
      |> should
      |> be_equal([])
      |> or_fail_with("the notes start at their status")
    }),
    it("the notes stay at a later status", fn() {
      kind.notes(bug(), at("fixed"))
      |> should
      |> be_equal(["seen"])
      |> or_fail_with("the notes stay at a later status")
    }),
    it("no notes for an unknown status", fn() {
      kind.notes(bug(), at("x"))
      |> should
      |> be_equal([])
      |> or_fail_with("no notes for an unknown status")
    }),
    it("the feature has four statuses in order", fn() {
      kind.names(feature_work.shape())
      |> should
      |> be_equal(["draft", "proposed", "accepted", "specified"])
      |> or_fail_with("the feature has four statuses in order")
    }),
    it("a position is a status of the kind, and the statuses after it", fn() {
      [at("reported"), at("fixed")]
      |> list.map(fn(found) {
        kind.locate(bug(), found)
        |> result.map(fn(position) {
          #(kind.name(position), kind.later(position))
        })
      })
      |> should
      |> be_equal([
        Ok(#("reported", ["confirmed", "fixed"])),
        Ok(#("fixed", [])),
      ])
      |> or_fail_with("the position and the statuses after it")
    }),
    it("a status of a different kind has no position", fn() {
      kind.locate(bug(), at("draft"))
      |> result.map(kind.name)
      |> should
      |> be_equal(
        Error(NotAStatus("draft", ["reported", "confirmed", "fixed"])),
      )
      |> or_fail_with("no position for a status of a different kind")
    }),
    it("a bug has its own step", fn() {
      step_at("reported", kind.OnMain)
      |> should
      |> be_equal(Ok(next_step("confirm b")))
      |> or_fail_with("a bug has its own step")
    }),
    it(
      "where a planning is: on main with each setting, and off main it waits for a pull request or for the merge of the command",
      fn() {
        [
          kind.planning(on_main: True, pull_requests: True),
          kind.planning(on_main: True, pull_requests: False),
          kind.planning(on_main: False, pull_requests: True),
          kind.planning(on_main: False, pull_requests: False),
        ]
        |> should
        |> be_equal([
          kind.OnMain,
          kind.OnMain,
          kind.WaitsForPullRequest,
          kind.WaitsForMerge,
        ])
        |> or_fail_with("the four cases")
      },
    ),
    it("a step of a bug that waits", fn() {
      step_at("confirmed", kind.WaitsForPullRequest)
      |> should
      |> be_equal(Ok(next_step("merge b")))
      |> or_fail_with("a step of a bug that waits")
    }),
    it("a step of a bug that does not wait", fn() {
      step_at("confirmed", kind.OnMain)
      |> should
      |> be_equal(Ok(next_step("correct b")))
      |> or_fail_with("a step of a bug that does not wait")
    }),
    it("a bug moves to its next status when its rules have no fault", fn() {
      kind.move(free_bug(), at_with("reported", "\nOther: x"), "confirmed")
      |> result.map(fn(move) {
        #(
          kind.from(move),
          kind.to(move),
          kind.is_last(move),
          kind.entered(move),
          kind.written(move, at_with("reported", "\nOther: x")),
        )
      })
      |> should
      |> be_equal(
        Ok(#(
          "reported",
          "confirmed",
          False,
          ["a person confirmed it"],
          at_with("confirmed", "\nOther: x"),
        )),
      )
      |> or_fail_with(
        "a bug moves to its next status when its rules have no fault",
      )
    }),
    it("a move has the faults of the new status", fn() {
      kind.move(bug(), at("reported"), "confirmed")
      |> should
      |> be_equal(Error(kind.HasFaults([NoReport, NoCause])))
      |> or_fail_with("a move has the faults of the new status")
    }),
    it("a move of two steps", fn() {
      kind.move(free_bug(), at("reported"), "fixed")
      |> should
      |> be_equal(Error(kind.NotNext("reported", Some("confirmed"))))
      |> or_fail_with("a move of two steps")
    }),
    it("a move back", fn() {
      kind.move(free_bug(), at("confirmed"), "reported")
      |> should
      |> be_equal(Error(kind.NotNext("confirmed", Some("fixed"))))
      |> or_fail_with("a move back")
    }),
    it("a move from the last status", fn() {
      kind.move(free_bug(), at("fixed"), "fixed")
      |> should
      |> be_equal(Error(kind.NotNext("fixed", None)))
      |> or_fail_with("a move from the last status")
    }),
    it("a move to a status of a different kind", fn() {
      kind.move(free_bug(), at("reported"), "draft")
      |> should
      |> be_equal(Error(kind.UnknownStatus))
      |> or_fail_with("a move to a status of a different kind")
    }),
    it("a move from a status that is not known", fn() {
      kind.move(free_bug(), at("odd"), "confirmed")
      |> should
      |> be_equal(Error(kind.CurrentNotValid("odd")))
      |> or_fail_with("a move from a status that is not known")
    }),
    it("the new status is read before the current one", fn() {
      kind.move(free_bug(), at("odd"), "draft")
      |> should
      |> be_equal(Error(kind.UnknownStatus))
      |> or_fail_with("the new status is read before the current one")
    }),
    it("the first and the last status", fn() {
      #(kind.first(free_bug()), kind.last(free_bug()))
      |> should
      |> be_equal(#("reported", "fixed"))
      |> or_fail_with("the first and the last status")
    }),
    it("a kind of one status: it is the first and the last", fn() {
      let one = Kind(..bug(), rest: [])
      #(kind.first(one), kind.last(one))
      |> should
      |> be_equal(#("reported", "reported"))
      |> or_fail_with("a kind of one status")
    }),
    it("a move to the last status says so", fn() {
      kind.move(free_bug(), at("confirmed"), "fixed")
      |> result.map(kind.is_last)
      |> should
      |> be_equal(Ok(True))
      |> or_fail_with("a move to the last status")
    }),
  ])
}

/// A brief of a bug at this status.
fn at(status: String) -> brief.Brief {
  at_with(status, "")
}

fn at_with(status: String, more: String) -> brief.Brief {
  brief.parse("docs/briefs/b.md", "Status: " <> status <> more)
}

fn step_at(status: String, waits: kind.Planning) {
  kind.locate(bug(), at(status))
  |> result.map(kind.step(_, "b", waits))
}

/// A step of the bug: what is next, with no skill, for a developer.
fn next_step(next: String) -> kind.NextStep {
  kind.NextStep(next: [next], skill: None, who: "developer")
}

/// The bug with no rules.
fn free_bug() -> kind.Kind(BugFault) {
  let free = fn(status) { Status(..status, rules: []) }
  let found = bug()
  Kind(..found, first: free(found.first), rest: list.map(found.rest, free))
}

fn bug() -> kind.Kind(BugFault) {
  Kind(
    name: "bug",
    first: Status(
      name: "reported",
      rules: [fn(_) { [NoReport] }],
      notes: [],
      step: fn(name, _) { next_step("confirm " <> name) },
      entered: fn() { [] },
    ),
    rest: [
      Status(
        name: "confirmed",
        rules: [fn(_) { [NoCause] }],
        notes: [fn(_) { ["seen"] }],
        step: fn(name, waits) {
          case waits {
            kind.WaitsForPullRequest | kind.WaitsForMerge ->
              next_step("merge " <> name)
            kind.WaitsForBrief(..) | kind.WaitsForOrder(..) ->
              next_step("wait " <> name)
            kind.OnMain -> next_step("correct " <> name)
          }
        },
        entered: fn() { ["a person confirmed it"] },
      ),
      Status(
        name: "fixed",
        rules: [],
        notes: [],
        step: fn(_, _) { next_step("nothing") },
        entered: fn() { ["done"] },
      ),
    ],
  )
}
