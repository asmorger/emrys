import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/skill_texts
import emrys/trailers
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import support/spec.{feature}

pub fn tests() {
  describe(
    "the message of a commit with the ticket of its brief",
    feature("ticket-in-commits", [
      it(
        "the ticket is a paragraph of its own between the subject and the trailers, and with no ticket the message is the subject, an empty line, and the trailers",
        fn() {
          #(
            trailers.message("Subject", Some("AB#12"), ["A: 1", "B: 2"]),
            trailers.message("Subject", None, ["A: 1", "B: 2"]),
          )
          |> should
          |> be_equal(#(
            "Subject\n\nAB#12\n\nA: 1\nB: 2",
            "Subject\n\nA: 1\nB: 2",
          ))
          |> or_fail_with("the trailers stay the last paragraph")
        },
      ),
      it(
        "the skill emrys-implement tells the agent to write the ticket of the brief in the message of each commit",
        fn() {
          let assert Ok(text) =
            list.key_find(skill_texts.all, "emrys-implement")
          string.contains(
            text,
            "- When the brief has a line \"Ticket\", write that ticket in the message\n  of each commit: \"AB#12\" for Azure Boards, and \"Refs #12\" for GitHub\n  Issues. The card of the ticket then shows the commit. Do not write a\n  closing keyword, such as \"Closes\", in a commit.",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("the skill asks for the ticket in each commit")
        },
      ),
    ]),
  )
}
