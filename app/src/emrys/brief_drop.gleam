//// The decision that a change does not continue, in its planning: the brief
//// is deleted in one commit on the planning branch, with the person and the
//// reason (feature record advance/0010).

import emrys/brief.{type Brief}
import emrys/brief_advance
import emrys/checks
import emrys/feature_map
import emrys/feature_work
import emrys/files.{type Files}
import emrys/git
import emrys/kind
import emrys/report.{type Said, Done, Failed, Field, Noted}
import emrys/settings
import emrys/ticket_words
import emrys/trailers
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// The words of the command.
pub type Asked {
  Asked(name: String, by: String, reason: String)
  /// The words name no person.
  NoPerson(name: String)
  /// The words give no reason.
  NoReason(name: String)
  NotAsked
}

pub fn asked(words: List(String)) -> Asked {
  case words_of(words, Asked("", "", "")) {
    Asked(name: "", ..) -> NotAsked
    Asked(name:, by: "", ..) -> NoPerson(name)
    Asked(name:, reason: "", ..) -> NoReason(name)
    found -> found
  }
}

fn words_of(words: List(String), found: Asked) -> Asked {
  case words, found {
    [], _ -> found
    ["--by", by, ..rest], Asked(..) ->
      words_of(rest, Asked(..found, by: string.trim(by)))
    ["--by=" <> by, ..rest], Asked(..) ->
      words_of(rest, Asked(..found, by: string.trim(by)))
    ["--reason", reason, ..rest], Asked(..) ->
      words_of(rest, Asked(..found, reason: string.trim(reason)))
    ["--reason=" <> reason, ..rest], Asked(..) ->
      words_of(rest, Asked(..found, reason: string.trim(reason)))
    // An option with no value is an option that is not there.
    ["--by"], _ | ["--reason"], _ -> found
    [name, ..rest], Asked(name: "", ..) -> words_of(rest, Asked(..found, name:))
    _, _ -> NotAsked
  }
}

fn form(name: String) -> String {
  "emrys brief drop "
  <> name
  <> " --by \"<name of the person>\" --reason \"<text>\""
}

pub fn no_person(name: String) -> String {
  "Give the person who made the decision: "
  <> form(name)
  <> ". An agent does not drop a brief."
}

pub fn no_reason(name: String) -> String {
  "Give the reason of the person: "
  <> form(name)
  <> ". The commit keeps it, and the brief is deleted."
}

/// Why a brief is not dropped.
pub type Stop {
  /// No person decided a status of this brief.
  IsDraft
  /// The planning is merged: main has the brief.
  OnMain
  /// Another branch than the planning branch is checked out.
  NotOnPlan(branch: String)
  /// Some changes are not committed.
  NotClean
}

/// If this brief can be dropped. Git is asked each question only when the
/// answers before it did not stop.
pub fn stop(
  is_draft: Bool,
  on_main: fn() -> Bool,
  branch: String,
  plan: String,
  is_clean: fn() -> Bool,
) -> Option(Stop) {
  case is_draft {
    True -> Some(IsDraft)
    False ->
      case on_main(), branch == plan {
        True, _ -> Some(OnMain)
        False, False -> Some(NotOnPlan(branch))
        False, True ->
          case is_clean() {
            True -> None
            False -> Some(NotClean)
          }
      }
  }
}

fn describe(
  stop: Stop,
  path: String,
  plan: String,
  ticket: Option(String),
) -> String {
  case stop {
    IsDraft ->
      path <> " is a draft: no person decided this brief. Delete the file."
    OnMain ->
      "The planning is merged: main has "
      <> path
      <> ". This command drops a brief only before that. By hand, on a branch: remove the pending specifications of this change and "
      <> path
      <> ", and give the person and the reason in the commit."
      <> case ticket {
        Some(ticket) -> " Then close the ticket " <> ticket <> "."
        None -> ""
      }
    NotOnPlan(branch) ->
      "The planning of this brief is on the branch "
      <> plan
      <> ". You are on \""
      <> branch
      <> "\". Run: git checkout "
      <> plan
    NotClean ->
      "Some changes are not committed, and nothing changed. Commit them or remove them, then run this command again."
  }
}

/// Drop the brief, or the lines that say why not.
pub fn drop(
  files: Files,
  name: String,
  by: String,
  reason: String,
) -> Result(List(Said), List(Said)) {
  use _ <- result.try(checks.can_decide(files))
  let path = checks.brief_path(files, name)
  let name = brief.name_of(path)
  let env = settings.read(files)
  let plan = settings.in_folder(settings.branch_prefix(env), "plan/" <> name)
  use found <- result.try(
    brief.read(files, path)
    |> result.map_error(fn(_) {
      [
        Failed(
          path
          <> " does not exist here."
          <> case git.has_path(files, plan, path) {
            True -> " The planning branch has it: git checkout " <> plan
            False -> ""
          },
        ),
      ]
    }),
  )
  let system = ticket_words.system(settings.ticket_system(env))
  let ticket = ticket_words.ticket(brief.text(found), system)
  let stopped =
    stop(
      brief.status(found) == kind.first(feature_work.shape()),
      fn() { git.has_path(files, "main", path) },
      git.current_branch(files),
      plan,
      fn() { git.is_clean(files) },
    )
  case stopped {
    Some(stop) -> Error([Failed(describe(stop, path, plan, ticket))])
    None -> {
      let subject = subject(files, found, name, by)
      use _ <- result.map(commit(
        files,
        found,
        message(found, name, by, reason, subject, ticket, system),
      ))
      list.flatten([
        [
          Done("deleted " <> path),
          Done("committed on " <> plan <> ": \"" <> subject <> "\""),
        ],
        case settings.hand_off(env) {
          True -> brief_advance.push_each(files, [plan])
          False -> []
        },
        [
          Noted(
            plan <> " stays: it keeps the text of the brief and the reason.",
          ),
          Field(
            "next",
            string.join(
              list.flatten([
                close_ticket(ticket, system),
                close_pull_request(settings.pull_requests(env), plan),
                ["For other work, go back to the main branch."],
              ]),
              " ",
            ),
          ),
        ],
      ])
    }
  }
}

fn subject(files: Files, found: Brief, name: String, by: String) -> String {
  brief_advance.commit_message(
    name,
    trailers.word(trailers.Dropped),
    by,
    brief_advance.OneStatus,
    brief_advance.other_owner(
      brief.feature(found),
      feature_map.read_map(files) |> result.unwrap(feature_map.Map([], [])),
      by,
    ),
  )
}

/// The reason is a paragraph of its own below the subject.
fn message(
  found: Brief,
  name: String,
  by: String,
  reason: String,
  subject: String,
  ticket: Option(String),
  system: ticket_words.System,
) -> String {
  trailers.message(
    subject <> "\n\n" <> reason,
    option.map(ticket, ticket_words.in_message(_, system)),
    trailers.lines(
      brief.feature(found),
      name,
      trailers.Dropped,
      trailers.OneDecision,
      by,
    ),
  )
}

/// Delete the brief and commit. When the commit fails, the brief comes back.
fn commit(
  files: Files,
  found: Brief,
  message: String,
) -> Result(Nil, List(Said)) {
  let path = brief.path(found)
  let done =
    git.remove(files, path)
    |> result.try(fn(_) { git.commit_all(files, message) })
  use said <- result.map_error(done)
  let _ = files.write(path, brief.text(found))
  let _ = git.stage(files, path)
  [
    Failed("The commit failed, and " <> path <> " is back." <> files.said(said)),
  ]
}

/// emrys changes no issue that exists (feature record ticket-create/0002):
/// it names what a person does.
fn close_ticket(
  ticket: Option(String),
  system: ticket_words.System,
) -> List(String) {
  case ticket, system {
    None, _ -> []
    Some("#" <> number), ticket_words.GitHubIssues -> [
      "Close the ticket #"
      <> number
      <> ": gh issue close "
      <> number
      <> " --reason \"not planned\".",
    ]
    Some(ticket), _ -> ["Close the ticket " <> ticket <> " on the board."]
  }
}

fn close_pull_request(pull_requests: Bool, plan: String) -> List(String) {
  case pull_requests {
    True -> [
      "Close the planning pull request of "
      <> plan
      <> ", if there is one, with no merge.",
    ]
    False -> []
  }
}
