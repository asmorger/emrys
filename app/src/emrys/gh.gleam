//// The program gh, the command line of GitHub. Only this module starts it,
//// as only the module git starts git (engine record 0047). emrys starts it
//// only when the settings ask for the create of a ticket.

import emrys/files.{type Files}
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// An issue that gh created: its ticket, "#<number>", and its address.
pub type Issue {
  Issue(ticket: String, address: String)
}

/// Why gh created no issue.
pub type Fault {
  /// gh is not a program of this computer.
  NotInstalled
  /// gh ended with a fault, or printed no address of an issue.
  NoIssue
}

/// Create an issue in the repository of this folder, with this title and
/// this text. gh asks nothing when it has both. With the ticket of a parent,
/// "#<number>", the issue is a sub-issue of that issue.
pub fn create_issue(
  files: Files,
  title: String,
  text: String,
  parent: Option(String),
) -> Result(Issue, Fault) {
  case
    files.run(
      files.root,
      list.append(
        ["gh", "issue", "create", "--title", title, "--body", text],
        case parent {
          Some("#" <> number) -> ["--parent", number]
          Some(_) | None -> []
        },
      ),
    )
  {
    Ok(printed) -> issue_of(printed) |> option.to_result(NoIssue)
    Error(files.NotFound) -> Error(NotInstalled)
    Error(files.Failed) -> Error(NoIssue)
  }
}

/// Set the status of an issue of the repository of this folder, through
/// the interface of GitHub for programs: gh has no option for a status. gh
/// fills in the owner and the repository. The status is a public preview
/// of GitHub (feature ticket-status).
pub fn set_status(
  files: Files,
  ticket: String,
  status: String,
) -> Result(Nil, Fault) {
  let number = case ticket {
    "#" <> number -> number
    other -> other
  }
  case
    files.run(files.root, [
      "gh",
      "api",
      "-X",
      "PATCH",
      "repos/{owner}/{repo}/issues/" <> number,
      "-f",
      "status=" <> status,
    ])
  {
    Ok(_) -> Ok(Nil)
    Error(files.NotFound) -> Error(NotInstalled)
    Error(files.Failed) -> Error(NoIssue)
  }
}

/// The line of an answer for a status that was set.
pub fn status_set(ticket: String, status: String) -> String {
  "set the status of the ticket " <> ticket <> " to \"" <> status <> "\""
}

/// The warning for a status that was not set. No later decision tries
/// again, so it names what a person does.
pub fn status_not_set(ticket: String, status: String) -> String {
  "gh did not set the status of the ticket "
  <> ticket
  <> ". The decision stays. Set the status \""
  <> status
  <> "\" on the board."
}

/// The issue that gh names in what it printed: the last word that is an
/// address of an issue, ".../issues/<number>".
pub fn issue_of(printed: String) -> Option(Issue) {
  string.split(printed, "\n")
  |> list.flat_map(string.split(_, " "))
  |> list.map(string.trim)
  |> list.reverse
  |> list.find_map(fn(word) {
    use #(_, number) <- result.try(string.split_once(word, "/issues/"))
    case string.starts_with(word, "http") && is_number(number) {
      True -> Ok(Issue(ticket: "#" <> number, address: word))
      False -> Error(Nil)
    }
  })
  |> option.from_result
}

fn is_number(text: String) -> Bool {
  text != ""
  && list.all(string.to_graphemes(text), fn(digit) {
    string.contains("0123456789", digit)
  })
}

/// gh is a program of this computer.
pub fn is_installed(files: Files) -> Bool {
  case files.run(files.root, ["gh", "--version"]) {
    Ok(_) | Error(files.Failed) -> True
    Error(files.NotFound) -> False
  }
}

/// An account is signed in to gh, with no fault.
pub fn is_signed_in(files: Files) -> Bool {
  files.run(files.root, ["gh", "auth", "status"]) |> result.is_ok
}

/// What a person does when no ticket was created for a brief.
pub fn advice(fault: Fault, name: String) -> String {
  case fault {
    NotInstalled ->
      "gh is not on the PATH: no ticket was created for "
      <> name
      <> ". The decision stays. Install gh from https://cli.github.com: the next decision tries again."
    NoIssue ->
      "gh did not create a ticket for "
      <> name
      <> ". The decision stays. Run \"gh auth status\", and correct what it says: the next decision tries again."
  }
}

/// The line of an answer for an issue that was created.
pub fn created(issue: Issue) -> String {
  "created the ticket " <> issue.ticket <> ": " <> issue.address
}

/// The line of an answer for the issue of a feature that was created.
pub fn created_for_feature(issue: Issue, id: String) -> String {
  "created the ticket "
  <> issue.ticket
  <> " of the feature "
  <> id
  <> ": "
  <> issue.address
}

/// The words for a person when the map could not be written after the
/// create: the issue of the feature exists, and no file names it.
pub fn map_not_written(issue: Issue, id: String, map: String) -> String {
  "The ticket "
  <> issue.ticket
  <> " of the feature "
  <> id
  <> " exists, and emrys could not write it into "
  <> map
  <> ". Write the line ticket: \""
  <> issue.ticket
  <> "\" into the feature."
}

/// The words for a person when the brief could not be written after the
/// create: the issue exists, and no file names it.
pub fn not_written(issue: Option(Issue)) -> String {
  case issue {
    Some(issue) ->
      " The ticket "
      <> issue.ticket
      <> " exists: write the line \"Ticket: "
      <> issue.ticket
      <> "\" into the brief."
    None -> ""
  }
}
