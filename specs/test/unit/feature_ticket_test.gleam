import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/feature_map.{NoTicket, NotATicket, Ticket}
import emrys/map_queue
import gleam/list
import gleam/option.{None}
import gleam/string
import support/spec.{feature}

const map =
  "features:\n  - id: f\n    name: F\n    horizon: now\n    ticket: AB#34\n    after: []\n"

pub fn tests() {
  describe(
    "the line \"ticket\" of a feature",
    feature("feature-tickets", [
      it(
        "a feature has no ticket with no line, the ticket of a line \"AB#<number>\", and the text of a line of another form",
        fn() {
          [
            "",
            "    ticket: AB#34\n",
            "    ticket: AB#\n",
            "    ticket: JIRA-1\n",
          ]
          |> list.map(fn(line) {
            let assert Ok([found]) =
              feature_map.parse(
                "features:\n  - id: f\n    name: F\n    horizon: now\n" <> line,
              )
            found.ticket
          })
          |> should
          |> be_equal([
            NoTicket,
            Ticket("AB#34"),
            NotATicket("AB#"),
            NotATicket("JIRA-1"),
          ])
          |> or_fail_with("the line is read one time, into a type")
        },
      ),
      it(
        "map queue keeps the line \"ticket\" of a feature when it writes the queue",
        fn() {
          let assert map_queue.Write(text) =
            map_queue.plan(Ok(map), "main", None, "f", ["x", "y"])
          #(string.contains(text, "    ticket: AB#34\n"), {
            let assert Ok([found]) = feature_map.parse(text)
            #(found.ticket, found.queue)
          })
          |> should
          |> be_equal(#(True, #(Ticket("AB#34"), ["x", "y"])))
          |> or_fail_with("the queue is written, and the ticket stays")
        },
      ),
    ]),
  )
}
