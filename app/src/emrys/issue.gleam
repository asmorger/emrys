//// The issue of a brief, as emrys creates it (feature ticket-create): its
//// title, its text, and the line "Ticket" that the brief gets. Pure: the
//// module gh starts the program.

import emrys/document
import emrys/ticket_words.{type System, AzureBoards, GitHubIssues, UnknownSystem}
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// What the settings say about the create of a ticket.
pub type Create {
  /// emrys creates an issue of GitHub with gh.
  WithGh
  NoCreate
  /// The create is asked for a ticket system that emrys cannot write to.
  NotPossible
}

/// The create, from the ticket system and the setting create_tickets.
pub fn create(system: System, asked: Bool) -> Create {
  case asked, system {
    False, _ -> NoCreate
    True, GitHubIssues -> WithGh
    True, AzureBoards | True, UnknownSystem(_) -> NotPossible
  }
}

/// The fault of `emrys check` for a create that is not possible, in the file
/// of the settings.
pub fn not_possible(file: String) -> String {
  file
  <> ": create_tickets is true, but emrys creates a ticket only with ticket_system = \"github-issues\"."
}

/// The fault of `emrys check` for a first status with no create, in the
/// file of the settings.
pub fn status_with_no_create(file: String) -> String {
  file
  <> ": first_ticket_status has a value, but emrys sets a status only on a ticket that it creates. Set create_tickets = true."
}

/// The title of the issue: the title of the brief, from its first line
/// "# Brief: <title>", or the name of the brief.
pub fn title(text: String, name: String) -> String {
  let first =
    document.lines(text)
    |> list.map(fn(line) { string.replace(line, "\u{FEFF}", "") |> string.trim })
    |> list.find(fn(line) { line != "" })
    |> result.unwrap("")
  case first {
    "# Brief:" <> title ->
      case string.trim(title) {
        "" -> name
        title -> title
      }
    _ -> name
  }
}

/// The text of the issue: "Why", "Done when" and the path of the brief. The
/// repository stays the home of the brief.
pub fn text(brief: String, path: String) -> String {
  let of = fn(heading) {
    document.section(brief, heading)
    |> list.map(string.trim)
    |> list.filter(fn(line) { line != "" })
    |> string.join("\n")
  }
  of("Why") <> "\n\nDone when: " <> of("Done when") <> "\n\nBrief: " <> path
}

/// The text of the issue of a feature: its outcome, when the map has one,
/// and its id with the path of the map.
pub fn feature_text(
  outcome: Option(String),
  id: String,
  map: String,
) -> String {
  case outcome {
    Some(outcome) -> outcome <> "\n\n"
    None -> ""
  }
  <> "Feature: "
  <> id
  <> ", in "
  <> map
}

/// The brief with the line "Ticket: <ticket>": after its line "Feature", or
/// after its line "Status" when it has none.
pub fn with_ticket(brief: String, ticket: String) -> String {
  let lines = document.lines(brief)
  let after = case list.any(lines, string.starts_with(_, "Feature:")) {
    True -> "Feature:"
    False -> "Status:"
  }
  let #(done, written) =
    list.fold(lines, #(False, []), fn(state, line) {
      let #(done, written) = state
      case !done && string.starts_with(line, after) {
        True -> #(True, ["Ticket: " <> ticket, line, ..written])
        False -> #(done, [line, ..written])
      }
    })
  case done {
    True -> list.reverse(written) |> string.join("\n")
    False -> "Ticket: " <> ticket <> "\n" <> brief
  }
}
