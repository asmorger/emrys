import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/settings
import emrys/starting_files
import emrys/ticket_words
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import support/files.{files}
import support/spec.{feature}

pub fn tests() {
  describe(
    "the words for the description of a pull request",
    feature("ticket-in-pull-requests", [
      it(
        "the ticket of a brief is its line \"Ticket: AB#<number>\", and a line with no number, with another form, or no line gives no ticket",
        fn() {
          [
            "Status: draft\nTicket: AB#12\n", "Ticket: AB#\n", "Ticket: 12\n",
            "Ticket: AB#12a\n", "Ticket: <link>\n", "Status: draft\n",
          ]
          |> list.map(ticket_words.ticket(_, ticket_words.AzureBoards))
          |> should
          |> be_equal([Some("AB#12"), None, None, None, None, None])
          |> or_fail_with("only the form of Azure Boards is a ticket")
        },
      ),
      it(
        "the two states are texts of the settings, a state can have a space, an empty value is no state, and emrys init writes both with no value",
        fn() {
          let env =
            settings.read(
              files([
                #(
                  "tools/settings.env",
                  "PLANNING_TICKET_STATE='In Progress'\nIMPLEMENTATION_TICKET_STATE=\n",
                ),
              ]),
            )
          #(
            settings.planning_ticket_state(env),
            settings.implementation_ticket_state(env),
            ticket_words.sentence(
              "AB#12",
              ticket_words.AzureBoards,
              ticket_words.Planning,
              Some("In Progress"),
            ),
            string.contains(
              starting_files.settings,
              "\n# PLANNING_TICKET_STATE=\n# IMPLEMENTATION_TICKET_STATE=\n",
            ),
          )
          |> should
          |> be_equal(#(
            Some("In Progress"),
            None,
            "Write \"In Progress AB#12\" in its description: the merge links the pull request to the ticket, and gives the ticket the state In Progress.",
            True,
          ))
          |> or_fail_with("the states of the settings")
        },
      ),
      it(
        "the settings that emrys init writes suggest a start: Active and Resolved for the process Agile, Committed and Done for the process Scrum, and no value is set",
        fn() {
          string.contains(
            starting_files.settings,
            "With no value, the words are the ticket only. A start: Active and Resolved for the process\n# Agile, Committed and Done for the process Scrum.\n# PLANNING_TICKET_STATE=\n",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("a suggestion, and no default")
        },
      ),
    ]),
  )
}
