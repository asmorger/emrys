//// The trailers of a commit of a decision, by their values (feature record
//// advance/0008).

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief
import emrys/trailers
import gleam/option.{None}
import support/spec.{feature}

pub fn tests() {
  describe(
    "the trailers of a decision",
    feature("advance", [
      it(
        "a message records an event: only for this brief, this feature and this event",
        fn() {
          let message =
            trailers.message(
              "Brief x: approved (decided by P)",
              None,
              trailers.lines(
                brief.OfFeature("a"),
                "x",
                trailers.ImplementationApproved,
                trailers.OneDecision,
                "P",
              ),
            )
          let records = fn(feature, name, event) {
            trailers.records(message, feature, name, event)
          }
          [
            records(brief.OfFeature("a"), "x", trailers.ImplementationApproved),
            records(
              brief.OfFeature("a"),
              "x-two",
              trailers.ImplementationApproved,
            ),
            records(brief.NoFeature, "x", trailers.ImplementationApproved),
            records(brief.OfFeature("a"), "x", trailers.ImplementationMerged),
          ]
          |> should
          |> be_equal([True, False, False, False])
          |> or_fail_with("one brief, one event")
        },
      ),
      it("a status of a brief of a feature: the three lines, in order", fn() {
        trailers.lines(
          brief.OfFeature("a"),
          "x",
          trailers.Reached("proposed"),
          trailers.OneDecision,
          "Ana Ruiz",
        )
        |> should
        |> be_equal([
          "Emrys-Event: a/x proposed",
          "Emrys-Decided-By: Ana Ruiz",
          "Emrys-Format: 1",
        ])
        |> or_fail_with("the three trailers should be in this order")
      }),
      it("a brief with no line Feature: the path starts with none", fn() {
        trailers.lines(
          brief.NoFeature,
          "x",
          trailers.PlanningMerged,
          trailers.InFastForward,
          "P",
        )
        |> should
        |> be_equal([
          "Emrys-Event: none/x planning-merged fast-forward",
          "Emrys-Decided-By: P",
          "Emrys-Format: 1",
        ])
        |> or_fail_with("no feature should read as none")
      }),
      it(
        "a name that ends with a parenthesis: the trailer holds the whole name",
        fn() {
          trailers.lines(
            brief.Maintenance,
            "x",
            trailers.ImplementationMerged,
            trailers.OneDecision,
            "Bo (lead)",
          )
          |> should
          |> be_equal([
            "Emrys-Event: none/x implementation-merged",
            "Emrys-Decided-By: Bo (lead)",
            "Emrys-Format: 1",
          ])
          |> or_fail_with("the person should be the whole text")
        },
      ),
      it(
        "a message: the subject, one empty line, then the trailers as the last paragraph",
        fn() {
          trailers.message("Subject", None, ["A: 1", "B: 2"])
          |> should
          |> be_equal("Subject\n\nA: 1\nB: 2")
          |> or_fail_with("the trailers should be the last paragraph")
        },
      ),
    ]),
  )
}
