import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/feature_map.{NoTicket, NotATicket, Ticket}
import emrys/starting_files
import emrys/ticket_words.{
  AzureBoards, GitHubIssues, Implementation, Planning, UnknownSystem,
}
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import support/spec.{feature}

pub fn tests() {
  describe(
    "the ticket system of the settings",
    feature("ticket-forms", [
      it(
        "the system is Azure Boards with no value or with azure-boards, GitHub Issues with github-issues, and another text is kept as a system that emrys does not know, with the form of Azure Boards",
        fn() {
          [None, Some("azure-boards"), Some("github-issues"), Some("jira")]
          |> list.map(fn(setting) {
            let system = ticket_words.system(setting)
            #(system, ticket_words.form(system))
          })
          |> should
          |> be_equal([
            #(AzureBoards, "AB#<number>"),
            #(AzureBoards, "AB#<number>"),
            #(GitHubIssues, "#<number>"),
            #(UnknownSystem("jira"), "AB#<number>"),
          ])
          |> or_fail_with("the setting is read one time, into a type")
        },
      ),
      it(
        "a ticket of GitHub Issues is \"#\" and a number, and a ticket of another repository, of Azure Boards, or with no number is no ticket",
        fn() {
          ["#12", "owner/repo#12", "AB#12", "#", "#12a", "12"]
          |> list.map(ticket_words.of_word(_, GitHubIssues))
          |> should
          |> be_equal([Some("#12"), None, None, None, None, None])
          |> or_fail_with("one form for each system")
        },
      ),
      it(
        "for GitHub Issues a planning names the ticket alone and an implementation names \"Closes\", with a state or with none, and a commit names \"Refs\" and the ticket",
        fn() {
          #(
            [None, Some("Active")]
              |> list.map(fn(state) {
                #(
                  ticket_words.sentence("#12", GitHubIssues, Planning, state)
                    |> string.contains("Closes"),
                  ticket_words.sentence(
                    "#12",
                    GitHubIssues,
                    Implementation,
                    state,
                  )
                    |> string.starts_with("Write \"Closes #12\" in its"),
                )
              }),
            ticket_words.in_message("#12", GitHubIssues),
            ticket_words.in_message("AB#12", AzureBoards),
          )
          |> should
          |> be_equal(#([#(False, True), #(False, True)], "Refs #12", "AB#12"))
          |> or_fail_with("no closing keyword before the implementation")
        },
      ),
      it(
        "the line \"ticket\" of a feature keeps a ticket of each system that emrys knows, and the check of the map judges it with the system of the settings",
        fn() {
          let assert Ok(map) =
            feature_map.parse_map(
              "features:\n  - id: f\n    name: F\n    horizon: later\n    ticket: AB#34\n  - id: g\n    name: G\n    horizon: later\n    ticket: \"#35\"\n  - id: h\n    name: H\n    horizon: later\n    ticket: x\n  - id: i\n    name: I\n    horizon: later\n",
            )
          #(
            list.map(map.features, fn(found) { found.ticket }),
            feature_map.ticket_faults(map, "", GitHubIssues)
              |> list.map(fn(fault) {
                let assert feature_map.TicketNotOfForm(feature:, ..) = fault
                feature
              }),
            feature_map.ticket_faults(map, "", AzureBoards)
              |> list.map(fn(fault) {
                let assert feature_map.TicketNotOfForm(feature:, ..) = fault
                feature
              }),
          )
          |> should
          |> be_equal(
            #(
              [Ticket("AB#34"), Ticket("#35"), NotATicket("x"), NoTicket],
              [
                "f",
                "h",
              ],
              ["g", "h"],
            ),
          )
          |> or_fail_with("the text is kept, and the check knows the system")
        },
      ),
      it(
        "emrys init writes the setting ticket_system with no value, after the two values that emrys knows",
        fn() {
          #(
            string.contains(
              starting_files.settings,
              "# The ticket system of the team: \"azure-boards\" or \"github-issues\".",
            ),
            string.contains(starting_files.settings, "\n# ticket_system =\n"),
          )
          |> should
          |> be_equal(#(True, True))
          |> or_fail_with("the setting is in the starting file")
        },
      ),
    ]),
  )
}
