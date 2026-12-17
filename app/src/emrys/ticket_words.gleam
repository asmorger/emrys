//// The ticket of a brief or of a feature, in the form of the ticket system
//// of the team, and the words that a person writes for that system: for the
//// description of a pull request (feature ticket-in-pull-requests) and for
//// the message of a commit (feature ticket-in-commits). The settings name
//// the system (feature ticket-forms). emrys names the words, and writes
//// nothing to a board.

import emrys/document
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

/// The ticket system of a team, as the settings name it. A text that emrys
/// does not know is kept: `emrys check` reports it.
pub type System {
  AzureBoards
  GitHubIssues
  UnknownSystem(text: String)
}

/// The system of the setting: Azure Boards with no value.
pub fn system(setting: Option(String)) -> System {
  case setting {
    None | Some("azure-boards") -> AzureBoards
    Some("github-issues") -> GitHubIssues
    Some(text) -> UnknownSystem(text)
  }
}

/// The values of the setting that emrys knows, for the words of a fault.
pub const systems = "azure-boards or github-issues"

/// The form of a ticket of a system, as a fault names it. Until a person
/// corrects a system that emrys does not know, the form is of Azure Boards.
pub fn form(system: System) -> String {
  prefix(system) <> "<number>"
}

fn prefix(system: System) -> String {
  case system {
    AzureBoards | UnknownSystem(_) -> "AB#"
    GitHubIssues -> "#"
  }
}

/// The ticket of a brief: its line "Ticket", in the form of the system, or
/// none when the line is not there or has another form.
pub fn ticket(text: String, system: System) -> Option(String) {
  of_word(document.field(text, "Ticket"), system)
}

/// The ticket that a word is: the prefix of the system and a number, or none
/// for another form. The ticket of a brief and the ticket of a feature have
/// this one rule.
pub fn of_word(word: String, system: System) -> Option(String) {
  let start = prefix(system)
  let digits = string.drop_start(word, string.length(start))
  case
    string.starts_with(word, start)
    && digits != ""
    && list.all(string.to_graphemes(digits), fn(digit) {
      string.contains("0123456789", digit)
    })
  {
    True -> Some(word)
    False -> None
  }
}

/// The pull request that a step names.
pub type Step {
  Planning
  Implementation
}

/// The sentence of a step about the description of a pull request. For Azure
/// Boards: the ticket, after the state that the merge gives it when the
/// settings name one. For GitHub Issues the states are not read: a planning
/// names the ticket alone, because a closing keyword closes the issue at
/// each merge into the default branch, and an implementation names "Closes".
pub fn sentence(
  ticket: String,
  system: System,
  step: Step,
  state: Option(String),
) -> String {
  case system, step, state {
    GitHubIssues, Implementation, _ ->
      "Write \"Closes "
      <> ticket
      <> "\" in its description: the merge links the pull request to the ticket, and closes the ticket."
    AzureBoards, _, Some(state) | UnknownSystem(_), _, Some(state) ->
      "Write \""
      <> state
      <> " "
      <> ticket
      <> "\" in its description: the merge links the pull request to the ticket, and gives the ticket the state "
      <> state
      <> "."
    GitHubIssues, Planning, _
    | AzureBoards, _, None
    | UnknownSystem(_), _, None
    ->
      "Write \""
      <> ticket
      <> "\" in its description: it links the pull request to the ticket."
  }
}

/// The sentence for the brief with this text, or none with no ticket.
pub fn of_brief(
  text: String,
  system: System,
  step: Step,
  state: Option(String),
) -> Option(String) {
  ticket(text, system) |> option.map(sentence(_, system, step, state))
}

/// The paragraph of a commit message that names a ticket. A ticket of GitHub
/// starts with "#", and git removes such a line when an editor opens the
/// message, so the paragraph starts with "Refs". "Refs" is not a closing
/// keyword.
pub fn in_message(ticket: String, system: System) -> String {
  case system {
    GitHubIssues -> "Refs " <> ticket
    AzureBoards | UnknownSystem(_) -> ticket
  }
}

/// The paragraph of the merge of an implementation that names a ticket.
/// For GitHub Issues it has the closing keyword "Closes": the code is on
/// main with this merge, so GitHub closes the issue when the merge reaches
/// the default branch (feature record ticket-forms/0001). No other commit
/// of emrys has a closing keyword.
pub fn in_merge_of_implementation(ticket: String, system: System) -> String {
  case system {
    GitHubIssues -> "Closes " <> ticket
    AzureBoards | UnknownSystem(_) -> ticket
  }
}
