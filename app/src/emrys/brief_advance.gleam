//// The bookkeeping of a decision: the status, the commit with the name of
//// the person, the branches, and the local merges (engine record 0010).
////
//// Each step adds the lines that a person reads. A fault gives the lines
//// before it, and then its own.

import emrys/branch_prune
import emrys/brief.{type Brief}
import emrys/brief_next
import emrys/brief_pending
import emrys/brief_status
import emrys/checks.{Fault, FileFault, Line}
import emrys/feature_map
import emrys/feature_pages
import emrys/feature_work
import emrys/files.{type Files, Files}
import emrys/gh
import emrys/git
import emrys/issue
import emrys/kind
import emrys/new_records
import emrys/paths
import emrys/queue
import emrys/record
import emrys/record_number
import emrys/report.{
  type Said, Done, Failed, Field, Noted, Stopped, Text, Warned,
}
import emrys/role
import emrys/settings
import emrys/ticket_words
import emrys/trailers
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// A branch of a brief, in the folder of the branches of the root, if the
/// settings name one: `samples/demo` and `plan/x` give `samples/demo/plan/x`.
pub fn in_folder(prefix: Option(String), branch: String) -> String {
  settings.in_folder(prefix, branch)
}

/// One status for one word, or each status of the planning for one word of
/// the Product Owner.
pub type Mode {
  OneStatus
  FastForward
}

/// The words of the command.
pub type Asked {
  Asked(name: String, by: String, mode: Mode)
  /// The words name no person.
  NoPerson(name: String)
  NotAsked
}

pub fn asked(words: List(String)) -> Asked {
  case words_of(words, [], "", False) {
    Ok(#([name], "", _)) if name != "" -> NoPerson(name)
    Ok(#([name], by, fast_forward)) if name != "" ->
      Asked(name, by, case fast_forward {
        True -> FastForward
        False -> OneStatus
      })
    _ -> NotAsked
  }
}

fn words_of(
  words: List(String),
  names: List(String),
  by: String,
  fast_forward: Bool,
) -> Result(#(List(String), String, Bool), Nil) {
  case words {
    [] -> Ok(#(list.reverse(names), by, fast_forward))
    ["--by"] -> Ok(#(list.reverse(names), "", fast_forward))
    ["--by", by, ..rest] -> words_of(rest, names, by, fast_forward)
    ["--by=" <> by, ..rest] -> words_of(rest, names, by, fast_forward)
    ["--fast-forward", ..rest] -> words_of(rest, names, by, True)
    [name, ..rest] -> words_of(rest, [name, ..names], by, fast_forward)
  }
}

pub fn no_person(name: String) -> String {
  "Give the person who made the decision: emrys brief advance "
  <> name
  <> " --by \"<name of the person>\". An agent does not decide a status."
}

/// Where one advance goes, from the text of the brief, or none, and the mode
/// (engine record 0028). `route` decides it, with no file and no git.
pub type Route {
  /// No brief, one status: the brief is closed, and the implementation lands.
  Land
  /// No brief, and a fast-forward.
  NoBrief
  /// A fast-forward of the brief from the first status, through these
  /// statuses.
  Forward(brief: Brief, statuses: List(String))
  /// A fast-forward of a brief that is not at the first status.
  NotFromFirst(first: String, status: String)
  /// The last status of the planning is there: the implementation starts.
  ToImplementation(brief: Brief)
  /// One status of the planning, and if it is the last.
  Next(brief: Brief, status: String, is_last: Bool)
  /// The status of the brief is not one of these.
  StatusNotValid(status: String, names: List(String))
}

/// Where an advance goes, for the statuses of this kind.
pub fn route(
  found: Option(Brief),
  mode: Mode,
  shape: feature_work.Kind,
) -> Route {
  case found, mode {
    None, FastForward -> NoBrief
    None, OneStatus -> Land
    Some(found), FastForward ->
      case kind.locate(shape, found) {
        Ok(position) ->
          case kind.name(position) == kind.first(shape) {
            True -> Forward(found, kind.later(position))
            False -> NotFromFirst(kind.first(shape), brief.status(found))
          }
        Error(_) -> NotFromFirst(kind.first(shape), brief.status(found))
      }
    Some(found), OneStatus ->
      case kind.locate(shape, found) {
        Error(kind.NotAStatus(status:, names:)) -> StatusNotValid(status, names)
        Ok(position) ->
          case kind.later(position) {
            [] -> ToImplementation(found)
            [new, ..later] -> Next(found, new, later == [])
          }
      }
  }
}

/// What all steps of one advance know.
type Work {
  Work(
    files: Files,
    path: String,
    name: String,
    by: String,
    plan: String,
    impl: String,
    /// The folder of the branches of the briefs, or none.
    prefix: Option(String),
    pull_requests: Bool,
    /// emrys pushes the branches that this run changed (engine record 0036).
    hand_off: Bool,
    mode: Mode,
    /// The owner of the area of the feature of the brief, when the person is
    /// not that owner: then the commit of a status names them.
    other_owner: Option(OtherOwner),
    /// The feature of the brief, for the trailers. After the close, the
    /// brief is read as main has it.
    feature: brief.FeatureRef,
    /// The paragraph that names the ticket of the brief, for the messages of
    /// its commits. After the
    /// close, the brief is read as main has it.
    ticket: Option(String),
  )
}

type Steps =
  Result(List(Said), List(Said))

pub fn advance(files: Files, name: String, by: String) -> Steps {
  start(files, name, by, OneStatus)
}

/// One word of the Product Owner takes a draft through each status of the
/// planning: one commit for each, marked "fast-forward".
pub fn fast_forward(files: Files, name: String, by: String) -> Steps {
  start(files, name, by, FastForward)
}

/// ", fast-forward" in the messages of a fast-forward, or "".
fn mark(mode: Mode) -> String {
  case mode {
    FastForward -> ", fast-forward"
    OneStatus -> ""
  }
}

/// The message of the commit of a new status: the person who decided, the
/// mark of a fast-forward, and the owner of the area when the person is not
/// that owner.
pub fn commit_message(
  name: String,
  new: String,
  by: String,
  mode: Mode,
  other_owner: Option(OtherOwner),
) -> String {
  "Brief "
  <> name
  <> ": "
  <> new
  <> " (decided by "
  <> by
  <> mark(mode)
  <> case other_owner {
    Some(OtherOwner(owner:, ..)) -> ", owner " <> owner
    None -> ""
  }
  <> ")"
}

/// The message that git gets: the subject, and the trailers of the decision
/// as its last paragraph (feature record advance/0008).
/// The paragraph that names the ticket of a brief in the message of a
/// commit, in the form of the ticket system, or none with no ticket.
fn in_message(text: String, env: settings.Settings) -> Option(String) {
  let system = ticket_words.system(settings.ticket_system(env))
  ticket_words.ticket(text, system)
  |> option.map(ticket_words.in_message(_, system))
}

fn with_trailers(work: Work, subject: String, event: trailers.Event) -> String {
  trailers.message(
    subject,
    work.ticket,
    trailers.lines(
      work.feature,
      work.name,
      event,
      case work.mode {
        OneStatus -> trailers.OneDecision
        FastForward -> trailers.InFastForward
      },
      work.by,
    ),
  )
}

fn start(files: Files, name: String, by: String, mode: Mode) -> Steps {
  use _ <- result.try(checks.can_decide(files))
  let path = checks.brief_path(files, name)
  let name = brief.name_of(path)
  let found = brief.read(files, path) |> option.from_result
  let env = settings.read(files)
  let prefix = settings.branch_prefix(env)
  let work =
    Work(
      files:,
      path:,
      name:,
      by:,
      plan: in_folder(prefix, "plan/" <> name),
      impl: in_folder(prefix, "impl/" <> name),
      prefix:,
      pull_requests: settings.pull_requests(env),
      hand_off: settings.hand_off(env),
      mode:,
      other_owner: other_owner(
        found
          |> option.map(brief.feature)
          |> option.unwrap(brief.NoFeature),
        feature_map.read_map(files) |> result.unwrap(feature_map.Map([], [])),
        by,
      ),
      feature: found
        |> option.map(brief.feature)
        |> option.unwrap(brief.NoFeature),
      ticket: found
        |> option.then(fn(found) { in_message(brief.text(found), env) }),
    )
  use _ <- in_repository(work.files)
  use _ <- needs(
    git.branch_exists(work.files, "main"),
    [],
    "No branch named main.",
  )
  let branch = git.current_branch(work.files)
  case route(found, mode, feature_work.shape()) {
    NoBrief -> fail([], path <> " does not exist.")
    Land -> land(work, branch) |> with_pushes(work)
    NotFromFirst(first, status) ->
      fail(
        [],
        "A fast-forward starts from the status \""
          <> first
          <> "\", and "
          <> work.path
          <> " is \""
          <> status
          <> "\". For the next status: emrys brief advance "
          <> work.name
          <> " --by <person>",
      )
    StatusNotValid(status, names) ->
      fail(
        [],
        "The status \""
          <> status
          <> "\" is not valid. Use one of: "
          <> string.join(names, " ")
          <> ".",
      )
    Forward(found, later) ->
      forward(work, branch, found, later)
      |> with_pushes(work)
      |> with_owner_note(work)
    ToImplementation(found) -> {
      use _ <- needs(
        git.is_clean(work.files),
        [],
        "Some changes are not committed. Commit them, then run this command again.",
      )
      use lines <- result.try(to_implementation(work, [], NotChecked))
      with_next(work, found, lines) |> with_pushes(work)
    }
    Next(found, new, is_last) ->
      plan(work, branch, found, new, is_last)
      |> with_pushes(work)
      |> with_owner_note(work)
  }
}

/// The branches that the lines of a run say it changed: each of these
/// branches of the brief, when a decision was committed on it, and main, when
/// a branch was merged into it.
/// These are the lines that the gate of the model reads too (engine record
/// 0016). A branch that the run only created or switched to is not there.
pub fn pushes(lines: List(Said), branches: List(String)) -> List(String) {
  let committed =
    list.filter(branches, fn(branch) {
      list.any(lines, fn(line) {
        case line {
          Done(text) ->
            string.starts_with(text, "committed on " <> branch <> ":")
          _ -> False
        }
      })
    })
  let merged =
    list.any(lines, fn(line) {
      case line {
        Done("merged " <> text) -> string.contains(text, " into main")
        _ -> False
      }
    })
  list.append(committed, case merged {
    True -> ["main"]
    False -> []
  })
}

/// With hand_off = true, each branch that the run changed is pushed to the
/// remote of main, and the lines of the pushes come before the next step. A
/// push that fails is a warning: the decision stays (engine record 0036).
fn with_pushes(steps: Steps, work: Work) -> Steps {
  // With no pull requests, emrys merges the implementation and deletes its
  // branch: only main is pushed then.
  let branches = case work.pull_requests {
    True -> [work.plan, work.impl]
    False -> [work.plan]
  }
  case steps, work.hand_off {
    Ok(lines), True ->
      case pushes(lines, branches) {
        [] -> steps
        branches -> {
          let #(done, rest) =
            list.split_while(lines, fn(line) {
              case line {
                Done(_) -> True
                _ -> False
              }
            })
          Ok(list.flatten([done, push_each(work.files, branches), rest]))
        }
      }
    _, _ -> steps
  }
}

/// Push each of these branches to the remote of main, and say what was
/// pushed. A push that fails is a warning.
pub fn push_each(files: Files, branches: List(String)) -> List(Said) {
  case git.remote_of(files, "main") {
    None -> [
      Warned(
        "hand_off is true, but main has no remote: nothing was pushed, and the brief stays on this computer.",
      ),
    ]
    Some(remote) ->
      list.map(branches, fn(branch) {
        case git.push(files, remote, branch) {
          Ok(Nil) -> Done("pushed " <> branch <> " to " <> remote)
          Error(said) ->
            Warned(
              "Could not push "
              <> branch
              <> " to "
              <> remote
              <> ". The decision stays on this computer. Push it later: git push "
              <> remote
              <> " "
              <> branch
              <> files.said(said),
            )
        }
      })
  }
}

/// The name of the area and its owner, when the brief is of a feature of an
/// area with an owner, and the person is not that owner: the case and the
/// spaces around a name do not count.
/// The area of the feature of a brief, and its owner, who is not the person
/// who decided.
pub type OtherOwner {
  OtherOwner(area: String, owner: String)
}

/// The owner of the area of this feature, when the person is not that owner:
/// the case and the spaces around a name do not count. None when the feature
/// has no area, or its area has no owner.
pub fn other_owner(
  feature: brief.FeatureRef,
  map: feature_map.Map,
  by: String,
) -> Option(OtherOwner) {
  let same = fn(name) { string.lowercase(string.trim(name)) }
  let area = case feature {
    brief.OfFeature(id) ->
      list.find(map.features, fn(each) { each.id == id })
      |> result.map(fn(each) { each.area })
      |> result.unwrap(None)
    brief.Maintenance | brief.NoFeature -> None
  }
  use area <- option.then(area)
  use owner <- option.then(feature_map.area_owner(map.areas, area))
  case same(owner) == same(by) {
    True -> None
    False -> Some(OtherOwner(feature_map.area_name(map.areas, area), owner))
  }
}

/// A decision of a person who is not the owner is taken, and the answer ends
/// with one note: emrys does not stop.
fn with_owner_note(steps: Steps, work: Work) -> Steps {
  case steps, work.other_owner {
    Ok(lines), Some(OtherOwner(area:, owner:)) ->
      Ok(
        list.append(lines, [
          Noted(
            work.by
            <> " is not the owner of the area \""
            <> area
            <> "\", "
            <> owner
            <> ". emrys does not stop: the commit records it.",
          ),
        ]),
      )
    _, _ -> steps
  }
}

/// The next status of the planning: its branch, the checks, and the commit.
fn plan(
  work: Work,
  branch: String,
  found: Brief,
  new: String,
  is_last: Bool,
) -> Steps {
  use waits <- result.try(case is_last {
    True -> answers_of_git(work, branch, found)
    False -> Ok(NoneWaits)
  })
  use lines <- result.try(on_plan_branch(work, branch))
  use _ <- result.try(records_accepted(waits, lines))
  use #(lines, changed) <- result.try(step(work, found, new, lines))
  with_next(work, changed, lines)
}

/// The status, the checks, the commit, and after the last status the branch
/// of the implementation. The lines and the new brief.
///
/// The checks read the files as they would be with the new brief, before
/// anything is written: a fault changes nothing.
fn step(
  work: Work,
  found: Brief,
  new: String,
  lines: List(Said),
) -> Result(#(List(Said), Brief), List(Said)) {
  use change <- result.try(
    brief_status.of_brief(work.files, found, new)
    |> result.map_error(fn(fault) {
      list.append(lines, [Failed(string.join(fault, "\n"))])
    }),
  )
  let status = brief.status(found)
  let env = settings.read(work.files)
  let faults_of = fn(text) {
    list.filter_map(
      checks.changed(with_brief(work.files, brief.parse(work.path, text))),
      fn(printed) {
        case printed {
          Fault(text:) | FileFault(text:, ..) -> Ok(Failed(text))
          Line(_) -> Error(Nil)
        }
      },
    )
  }
  // A brief with no ticket gets its issue at this decision, when the
  // settings ask for the create (engine record 0047). The checks run first,
  // on the brief as it would be with a ticket: a fault creates nothing.
  let creates = creates_ticket(work.files, found)
  let new_text = brief.text(change.brief)
  let before_create = case creates {
    True -> faults_of(issue.with_ticket(new_text, "#0"))
    False -> faults_of(new_text)
  }
  let #(created, said, faults) = case creates, before_create {
    False, faults -> #(None, [], faults)
    True, [_, ..] as faults -> #(None, [], faults)
    True, [] ->
      case create_tickets(work, found, new_text) {
        #(Some(made), said) -> #(Some(made), said, [])
        // With no ticket, the brief is checked as it is.
        #(None, said) -> #(None, said, faults_of(new_text))
      }
  }
  let with_ticket = fn(text) {
    case created {
      Some(made) -> issue.with_ticket(text, made.ticket)
      None -> text
    }
  }
  let change =
    brief_status.Change(
      ..change,
      brief: brief.parse(work.path, with_ticket(new_text)),
    )
  // The commit names the ticket that the brief has now.
  let work = Work(..work, ticket: in_message(brief.text(change.brief), env))
  let lines = list.append(lines, said)
  case faults {
    [_, ..] ->
      fail(
        list.flatten([lines, [Done(brief_status.moved(change))], faults]),
        "The checks fail, so nothing was committed and the status is \""
          <> status
          <> "\" again. Correct the faults, then run this command again.",
      )
    [] -> {
      use _ <- needs(
        work.files.write(work.path, brief.text(change.brief)) |> result.is_ok,
        lines,
        work.path <> " could not be written." <> gh.not_written(created),
      )
      let lines = list.append(lines, [Done(brief_status.moved(change))])
      // When the commit fails, the status goes back, and the ticket stays.
      use lines <- result.try(commit(
        work,
        with_ticket(brief.text(found)),
        status,
        new,
        lines,
      ))
      use lines <- result.try(case kind.is_last(change.move) {
        True -> to_implementation(work, lines, CheckedNow)
        False -> Ok(lines)
      })
      Ok(#(lines, change.brief))
    }
  }
}

/// The files as they would be with this brief written: the brief reads as its
/// new text, and git shows it as changed.
fn with_brief(files: Files, found: Brief) -> Files {
  let path = brief.path(found)
  Files(
    ..files,
    read: fn(asked) {
      case asked == path {
        True -> Ok(brief.text(found))
        False -> files.read(asked)
      }
    },
    changed: fn() {
      use paths <- result.map(files.changed())
      case list.contains(paths, path) {
        True -> paths
        False -> list.append(paths, [path])
      }
    },
  )
}

/// A fast-forward: the faults of every status first, then each status in
/// order. It stops before the last status while the architect has a record
/// to accept.
fn forward(
  work: Work,
  branch: String,
  found: Brief,
  later: List(String),
) -> Steps {
  use _ <- result.try(fast_forward_faults(work, found))
  use _ <- result.try(answers_of_git(work, branch, found))
  use lines <- result.try(on_plan_branch(work, branch))
  forward_each(work, found, later, lines)
}

/// Create the issue of the brief, as a sub-issue of the ticket of its
/// feature. A feature of the map with no ticket gets its issue first, and
/// the map gets the line (feature ticket-create). The issue of the brief,
/// when it was created, and what the answer says.
fn create_tickets(
  work: Work,
  found: Brief,
  text: String,
) -> #(Option(gh.Issue), List(Said)) {
  let feature = case brief.feature(found) {
    brief.OfFeature(id) ->
      feature_map.read(work.files)
      |> result.unwrap([])
      |> list.find(fn(feature) { feature.id == id })
      |> option.from_result
    brief.Maintenance | brief.NoFeature -> None
  }
  // The parent, or the warning that stops the create of this decision.
  let parent = case feature {
    None -> Ok(#(None, []))
    Some(feature) ->
      case feature.ticket {
        feature_map.Ticket(ticket) -> Ok(#(Some(ticket), []))
        feature_map.NotATicket(_) -> Ok(#(None, []))
        feature_map.NoTicket -> ticket_of_feature(work, feature)
      }
  }
  case parent {
    Error(said) -> #(None, said)
    Ok(#(parent, said)) ->
      case
        gh.create_issue(
          work.files,
          issue.title(text, work.name),
          issue.text(text, work.path),
          parent,
        )
      {
        Ok(made) -> #(
          Some(made),
          list.flatten([
            said,
            [Done(gh.created(made))],
            first_status(work, made.ticket),
          ]),
        )
        Error(fault) -> #(
          None,
          list.append(said, [Warned(gh.advice(fault, work.name))]),
        )
      }
  }
}

/// Set the first status of the settings on an issue that this decision
/// created (feature ticket-status). What the answer says: nothing with no
/// setting, and a warning when gh did not set it.
fn first_status(work: Work, ticket: String) -> List(Said) {
  case settings.first_ticket_status(settings.read(work.files)) {
    None -> []
    Some(status) ->
      case gh.set_status(work.files, ticket, status) {
        Ok(Nil) -> [Done(gh.status_set(ticket, status))]
        Error(_) -> [Warned(gh.status_not_set(ticket, status))]
      }
  }
}

/// Create the issue of a feature, and write its ticket into the map. The
/// ticket and what the answer says, or the warning when gh created nothing.
fn ticket_of_feature(
  work: Work,
  feature: feature_map.Feature,
) -> Result(#(Option(String), List(Said)), List(Said)) {
  let map = feature_map.path(paths.read(work.files))
  case
    gh.create_issue(
      work.files,
      feature.name,
      issue.feature_text(feature.outcome, feature.id, map),
      None,
    )
  {
    Error(fault) ->
      Error([Warned(gh.advice(fault, "the feature " <> feature.id))])
    Ok(made) -> {
      let written =
        work.files.read(map)
        |> result.try(feature_map.with_ticket(_, feature.id, made.ticket))
        |> result.try(work.files.write(map, _))
      Ok(#(
        Some(made.ticket),
        list.flatten([
          [Done(gh.created_for_feature(made, feature.id))],
          case written {
            Ok(Nil) -> []
            Error(Nil) -> [Warned(gh.map_not_written(made, feature.id, map))]
          },
          first_status(work, made.ticket),
        ]),
      ))
    }
  }
}

/// A decision of this brief creates its ticket: the settings ask for the
/// create, and the brief has no ticket (engine record 0047).
fn creates_ticket(files: Files, found: Brief) -> Bool {
  let env = settings.read(files)
  let system = ticket_words.system(settings.ticket_system(env))
  issue.create(system, settings.create_tickets(env)) == issue.WithGh
  && ticket_words.ticket(brief.text(found), system) == None
}

/// Each fault that would stop a status of the fast-forward, before any change.
fn fast_forward_faults(work: Work, found: Brief) -> Steps {
  // A brief that gets its ticket in this run is judged with a ticket.
  let judged = case creates_ticket(work.files, found) {
    True ->
      brief.parse(brief.path(found), issue.with_ticket(brief.text(found), "#0"))
    False -> found
  }
  let rules = case brief_status.kind_of(work.files) {
    Error(faults) -> faults
    Ok(work_kind) ->
      kind.faults_at(work_kind, judged, kind.last(work_kind))
      |> feature_work.describe_faults(paths.read(work.files), _)
  }
  let feature = brief.feature_word(brief.feature(found))
  let faults =
    forward_faults(
      rules,
      feature,
      pending_of(work.files, found, feature),
      feature_work.architecture(brief.text(found)),
      fn() { new_records.added(work.files, "HEAD") },
    )
  case faults {
    [] -> Ok([])
    faults ->
      Error([
        Failed(work.path <> " cannot be fast-forwarded, and nothing changed:"),
        ..list.map(faults, fn(fault) { Text("      - " <> fault) })
      ])
  }
}

/// Whether the feature has pending specifications. A Product Owner has no
/// adapter, so the page that the brief keeps answers (engine record 0035).
fn pending_of(
  files: Files,
  found: Brief,
  feature: String,
) -> Result(Bool, String) {
  case role.of(files) {
    role.Developer -> feature_pages.has_pending(files, feature)
    role.ProductOwner ->
      case brief_pending.page(brief.text(found)) {
        Some(lines) -> Ok(brief_pending.has_specifications(lines))
        None -> Error(brief_pending.missing(found))
      }
  }
}

/// The faults that stop a fast-forward before any change: the rules of the
/// last status, a feature with no pending specification, and "Architecture:
/// yes" with no record of a stack. The records are read only with
/// "Architecture: yes".
pub fn forward_faults(
  rules: List(String),
  feature: String,
  pending: Result(Bool, String),
  architecture: Bool,
  records_added: fn() -> Result(List(String), String),
) -> List(String) {
  list.flatten([
    rules,
    case pending {
      Ok(True) -> []
      Ok(False) -> [
        "The feature \""
        <> feature
        <> "\" has no pending specification. Write the stubs, and read them with: emrys spec list "
        <> feature
        <> " --pending",
      ]
      Error(fault) -> [fault]
    },
    case architecture {
      False -> []
      True ->
        case records_added() {
          Ok([]) -> [no_stack_record]
          Ok(_) -> []
          Error(said) -> [new_records.not_given(said, "")]
        }
    },
  ])
}

const no_stack_record =
  "\"Architecture\" is yes, but the planning adds no engine or client record. Write it now (emrys record new <engine|client> <name>), so the architect decides the shape before the code."

fn forward_each(
  work: Work,
  found: Brief,
  statuses: List(String),
  lines: List(Said),
) -> Steps {
  case statuses {
    [] -> with_next(work, found, lines)
    [new, ..later] -> {
      // A fast-forward checked the records of the stacks before any change:
      // with none, the records of the areas still wait for their owners.
      let waits = case later {
        [] ->
          case acceptance_of(work, found) {
            Ok(NoStackRecord) -> acceptance_of_areas(work)
            asked -> asked
          }
        _ -> Ok(NoneWaits)
      }
      use waits <- result.try(or_no_records(waits, lines))
      case waits {
        Awaits(path:, by:) -> Ok(stop_for_record(work, found, path, by, lines))
        NoStackRecord | NoneWaits -> {
          use #(lines, changed) <- result.try(step(work, found, new, lines))
          forward_each(work, changed, later, lines)
        }
      }
    }
  }
}

/// Who accepts a proposed record of the planning.
pub type Accepter {
  Architect
  /// The owner of the area, by name, or none: then the Product Owner
  /// accepts. The second text is the name of the area.
  AreaOwner(owner: Option(String), area: String)
}

/// A record that the planning adds, and if its status is still proposed.
pub type Added {
  Added(path: String, proposed: Bool)
}

/// What the records of the planning ask before its last status (engine
/// records 0027 and 0028).
pub type Acceptance {
  /// "Architecture" is yes, and the planning adds no record of a stack.
  NoStackRecord
  /// This record is proposed: this person accepts it first.
  Awaits(path: String, by: Accepter)
  /// No record waits.
  NoneWaits
}

/// What the records ask: a record of a stack first, for the architect, then
/// a record of an area, for its owner. The records of the stacks are read
/// only with "Architecture: yes", and the records of the areas only when the
/// map has areas and no record of a stack waits.
pub fn acceptance(
  architecture: Bool,
  areas: List(feature_map.Area),
  stack_records: fn() -> Result(List(Added), String),
  area_records: fn() -> Result(List(Added), String),
) -> Result(Acceptance, String) {
  // The architect accepts a record of a stack before the code is built on
  // it, whatever the line "Architecture" says. The line decides only that a
  // planning with "yes" has such a record.
  use added <- result.try(stack_records())
  case added, architecture {
    [], True -> Ok(NoStackRecord)
    _, _ ->
      case list.find(added, fn(each) { each.proposed }) {
        Ok(Added(path:, ..)) -> Ok(Awaits(path, Architect))
        Error(Nil) -> area_acceptance(areas, area_records)
      }
  }
}

fn area_acceptance(
  areas: List(feature_map.Area),
  records: fn() -> Result(List(Added), String),
) -> Result(Acceptance, String) {
  use records <- result.map(case areas {
    [] -> Ok([])
    _ -> records()
  })
  case list.find(records, fn(each) { each.proposed }) {
    Error(Nil) -> NoneWaits
    Ok(Added(path:, ..)) -> {
      // <the records>/areas/<id>/<record>: the id is the folder of the
      // record, where the folder of the documents can be at any place.
      let id = case list.reverse(string.split(path, "/")) {
        [_, id, ..] -> feature_map.AreaId(id)
        _ -> feature_map.AreaId("")
      }
      Awaits(
        path,
        AreaOwner(
          feature_map.area_owner(areas, id),
          feature_map.area_name(areas, id),
        ),
      )
    }
  }
}

/// What the records of the planning of this brief ask, read from the files
/// and from git.
fn acceptance_of(work: Work, found: Brief) -> Result(Acceptance, String) {
  acceptance(
    feature_work.architecture(brief.text(found)),
    map_areas(work),
    fn() { added(work, new_records.added(work.files, "main...HEAD")) },
    fn() { added(work, new_records.added_to_areas(work.files, "main...HEAD")) },
  )
}

/// What the records of the areas ask, read from the files and from git.
fn acceptance_of_areas(work: Work) -> Result(Acceptance, String) {
  acceptance(False, map_areas(work), fn() { Ok([]) }, fn() {
    added(work, new_records.added_to_areas(work.files, "main...HEAD"))
  })
}

fn map_areas(work: Work) -> List(feature_map.Area) {
  case feature_map.read_map(work.files) {
    Ok(map) -> map.areas
    Error(_) -> []
  }
}

fn added(
  work: Work,
  paths: Result(List(String), String),
) -> Result(List(Added), String) {
  use paths <- result.map(paths)
  list.map(paths, fn(path) {
    Added(
      path,
      work.files.read(path) |> result.unwrap("") |> record.is_proposed,
    )
  })
}

/// The person who accepts, and the reason, before this status.
fn accepts(who: Accepter, path: String, before: String) -> String {
  path
  <> " has the status proposed. "
  <> case who {
    Architect ->
      "The architect accepts it before "
      <> before
      <> ": the code is built on it."
    AreaOwner(owner: None, area:) ->
      "The Product Owner accepts it before "
      <> before
      <> ": the area \""
      <> area
      <> "\" has no owner."
    AreaOwner(owner: Some(owner), area:) ->
      owner
      <> ", the owner of the area \""
      <> area
      <> "\", accepts it before "
      <> before
      <> "."
  }
}

fn stop_for_record(
  work: Work,
  found: Brief,
  path: String,
  who: Accepter,
  lines: List(Said),
) -> List(Said) {
  let #(person, role) = case who {
    Architect -> #("The architect", "architect")
    AreaOwner(owner: None, ..) -> #("The Product Owner", "Product Owner")
    AreaOwner(owner: Some(owner), area:) -> #(
      owner,
      "owner of the area \"" <> area <> "\"",
    )
  }
  list.append(lines, [
    Stopped(accepts(who, path, "the last status")),
    Text(""),
    Field("brief", work.path),
    Field("status", brief.status(found)),
    Field(
      "next",
      person
        <> " accepts "
        <> path
        <> ". Then: emrys brief advance "
        <> work.name
        <> " --by <Product Owner>",
    ),
    Field("who", role <> ", then Product Owner"),
  ])
}

/// Where the planning is, for the current branch (engine record 0028).
pub type PlanBranch {
  /// On the branch of the planning already.
  OnPlan
  /// On main, and the branch of the planning does not exist: create it.
  CreatePlan
  /// On main, and the branch of the planning exists already.
  PlanExists
  /// On a branch of another brief.
  WrongBranch
  /// On a branch that is not of emrys, or on a commit with no branch, and
  /// the branch of the planning does not exist: create it from there, when
  /// the place has no commit that main does not have.
  CreatePlanFrom(Start)
}

/// Where a planning starts, when it is not the main branch.
pub type Start {
  /// A branch that is not of emrys, such as the branch of a harness.
  OtherBranch(name: String)
  /// A worktree with no branch: git names it "HEAD".
  NoBranch
}

/// The branch of the planning, from the current branch, the name of the
/// branch of the planning, if it exists, and the folder of the branches.
pub fn plan_branch(
  branch: String,
  plan: String,
  plan_exists: Bool,
  prefix: Option(String),
) -> PlanBranch {
  case branch {
    "main" if plan_exists -> PlanExists
    "main" -> CreatePlan
    _ if branch == plan -> OnPlan
    _ ->
      case is_of_emrys(branch, prefix), plan_exists, branch {
        True, _, _ -> WrongBranch
        False, True, _ -> PlanExists
        False, False, "HEAD" -> CreatePlanFrom(NoBranch)
        False, False, _ -> CreatePlanFrom(OtherBranch(branch))
      }
  }
}

/// A branch of a brief, by its name: "plan/" or "impl/" at its start, with
/// or without the folder of the branches.
fn is_of_emrys(branch: String, prefix: Option(String)) -> Bool {
  let name = case prefix {
    Some(folder) ->
      case string.starts_with(branch, folder <> "/") {
        True -> string.drop_start(branch, string.length(folder) + 1)
        False -> branch
      }
    None -> branch
  }
  string.starts_with(name, "plan/") || string.starts_with(name, "impl/")
}

/// What a start that is not main says: the line of the new branch, or the
/// refusal for commits that main does not have.
pub fn from_start(
  start: Start,
  plan: String,
  ahead: Int,
) -> Result(String, String) {
  let #(from, subject) = case start {
    OtherBranch(name) -> #(name, "The branch \"" <> name <> "\"")
    NoBranch -> #("a commit with no branch", "This worktree")
  }
  case ahead {
    0 -> Ok("created the branch " <> plan <> " from " <> from)
    _ ->
      Error(
        subject
        <> " has "
        <> int.to_string(ahead)
        <> " commit(s) that main does not have. A planning starts from the commits of main. Merge them into main first.",
      )
  }
}

fn on_plan_branch(work: Work, branch: String) -> Steps {
  let exists = git.branch_exists(work.files, work.plan)
  case plan_branch(branch, work.plan, exists, work.prefix) {
    PlanExists ->
      fail(
        [],
        "The planning branch "
          <> work.plan
          <> " exists already. Run: git checkout "
          <> work.plan,
      )
    CreatePlan ->
      acted(git.create_branch(work.files, work.plan), [], fn() {
        "Could not create the branch " <> work.plan <> "."
      })
      |> result.map(fn(_) { [Done("created the branch " <> work.plan)] })
    OnPlan -> Ok([])
    CreatePlanFrom(start) ->
      case git.commits_not_in(work.files, "main") {
        Error(said) ->
          fail(
            [],
            "Could not count the commits that main does not have."
              <> files.said(said),
          )
        Ok(ahead) ->
          case from_start(start, work.plan, ahead) {
            Error(refusal) -> fail([], refusal)
            Ok(line) ->
              acted(git.create_branch(work.files, work.plan), [], fn() {
                "Could not create the branch " <> work.plan <> "."
              })
              |> result.map(fn(_) { [Done(line)] })
          }
      }
    WrongBranch ->
      fail(
        [],
        "The planning of this brief belongs on the branch "
          <> work.plan
          <> ". You are on \""
          <> branch
          <> "\".",
      )
  }
}

/// What the records ask, or the fault that git did not give them.
fn or_no_records(
  asked: Result(Acceptance, String),
  lines: List(Said),
) -> Result(Acceptance, List(Said)) {
  result.try_recover(asked, fn(said) {
    fail(lines, new_records.not_given(said, unchanged(lines, "planning")))
  })
}

/// What a stop says about the changes of this run: with no line before it,
/// nothing changed.
fn unchanged(lines: List(Said), side: String) -> String {
  case lines {
    [] -> " Nothing changed."
    _ -> " The " <> side <> " was not merged, and main did not change."
  }
}

/// Each answer of git that the last status of a planning needs, asked before
/// the first change: with no answer, the decision changes nothing. The
/// landing asks again, when the status is committed. Gives what the records
/// of the planning ask.
fn answers_of_git(
  work: Work,
  branch: String,
  found: Brief,
) -> Result(Acceptance, List(Said)) {
  let exists = git.branch_exists(work.files, work.plan)
  case plan_branch(branch, work.plan, exists, work.prefix) {
    // The refusal of the branch comes next.
    WrongBranch | PlanExists -> Ok(NoneWaits)
    OnPlan | CreatePlan | CreatePlanFrom(_) -> {
      use waits <- result.try(or_no_records(acceptance_of(work, found), []))
      // git is asked about the landing only when no record waits.
      let lands = fn() {
        implementation_actions(
          on_implementation: False,
          implementation_exists: git.branch_exists(work.files, work.impl),
          planning_on_main: git.has_path(work.files, "main", work.path),
          pull_requests: work.pull_requests,
        )
        |> list.contains(MergePlan)
      }
      case waits == NoneWaits && lands() {
        True ->
          behind_main(work, work.plan, [], "planning") |> result.replace(waits)
        False -> Ok(waits)
      }
    }
  }
}

/// The number of the commits of main that the current branch does not have.
/// A join also needs the files that differ from main: they are asked here,
/// before the merge of main into the branch.
fn behind_main(
  work: Work,
  branch: String,
  lines: List(Said),
  side: String,
) -> Result(Int, List(Said)) {
  use count <- result.try(
    git.commits_behind(work.files, "main")
    |> result.try_recover(fn(said) {
      fail(
        lines,
        "git did not give the number of the commits of main that "
          <> branch
          <> " does not have."
          <> unchanged(lines, side)
          <> files.said(said),
      )
    }),
  )
  case count {
    0 -> Ok(0)
    _ -> differing(work, lines, side) |> result.replace(count)
  }
}

/// The files of the branch that differ from main.
fn differing(
  work: Work,
  lines: List(Said),
  side: String,
) -> Result(List(String), List(Said)) {
  git.paths_not_as(work.files, "main")
  |> result.try_recover(fn(said) {
    fail(
      lines,
      "git did not give the files that differ from main."
        <> unchanged(lines, side)
        <> files.said(said),
    )
  })
}

/// The code is built on the records of the stacks, so the architect accepts
/// them before the last status; then the owner of an area accepts its records.
fn records_accepted(waits: Acceptance, lines: List(Said)) -> Steps {
  case waits {
    NoStackRecord -> fail(lines, no_stack_record)
    Awaits(path:, by:) -> fail(lines, accepts(by, path, "\"specified\""))
    NoneWaits -> Ok(lines)
  }
}

/// The briefs of other changes among the changed paths: each path directly
/// in the folder of the briefs that is not this brief. The commit of a
/// decision leaves them out.
pub fn briefs_of_other_changes(
  changed: List(String),
  folder: String,
  own: String,
) -> List(String) {
  list.filter(changed, fn(path) {
    path != own
    && string.starts_with(path, folder <> "/")
    && string.ends_with(path, ".md")
    && !string.contains(string.drop_start(path, string.length(folder) + 1), "/")
  })
  |> list.unique
  |> list.sort(string.compare)
}

/// The briefs of other changes that are changed in the folder now.
fn left_out(work: Work) -> List(String) {
  briefs_of_other_changes(
    result.unwrap(work.files.changed(), []),
    paths.docs(paths.read(work.files), "briefs"),
    work.path,
  )
}

/// One line for each brief that a commit left out, when the lines do not
/// have it yet: a fast-forward says it one time.
fn with_left_out(lines: List(Said), out: List(String)) -> List(Said) {
  list.fold(out, lines, fn(lines, path) {
    let note =
      Noted(
        path
        <> " is the brief of another change. It stays in this folder, and is not in the commit.",
      )
    case list.contains(lines, note) {
      True -> lines
      False -> list.append(lines, [note])
    }
  })
}

fn commit(
  work: Work,
  before: String,
  status: String,
  new: String,
  lines: List(Said),
) -> Steps {
  let message =
    commit_message(work.name, new, work.by, work.mode, work.other_owner)
  let out = left_out(work)
  case
    git.commit_without(
      work.files,
      with_trailers(work, message, trailers.Reached(new)),
      out,
    )
  {
    Error(said) -> {
      // The status and what git holds for the commit go back.
      let _ = work.files.write(work.path, before)
      let _ = git.stage(work.files, work.path)
      fail(
        lines,
        "The commit failed, and the status is \""
          <> status
          <> "\" again."
          <> files.said(said),
      )
    }
    Ok(_) -> {
      let count = git.last_commit_size(work.files)
      Ok(
        list.append(lines, [
          Done(
            "committed on "
            <> work.plan
            <> ": \""
            <> message
            <> "\" ("
            <> int.to_string(count)
            <> " file(s))",
          ),
        ])
        |> with_left_out(out),
      )
    }
  }
}

/// A git action toward the branch of the implementation (engine record
/// 0028).
pub type ToImplementation {
  /// Switch to the branch of the implementation, which exists.
  SwitchToImplementation
  /// Merge the planning into main.
  MergePlan
  /// Create the branch of the implementation from main.
  CreateImplementation
}

/// The actions toward the branch of the implementation: from where git is,
/// if that branch exists, if the brief is on main, and if a person merges
/// pull requests. None when a pull request of the planning must merge
/// first: the next step names it.
pub fn implementation_actions(
  on_implementation is_there: Bool,
  implementation_exists exists: Bool,
  planning_on_main is_on_main: Bool,
  pull_requests pull_requests: Bool,
) -> List(ToImplementation) {
  case is_there, exists, is_on_main, pull_requests {
    True, _, _, _ -> []
    False, True, _, _ -> [SwitchToImplementation]
    False, False, False, True -> []
    False, False, True, _ -> [CreateImplementation]
    False, False, False, False -> [MergePlan, CreateImplementation]
  }
}

/// The branch of the implementation, after the planning is on main.
/// If this run of the command checked the files of the planning already.
type Checked {
  /// The step to the last status ran the checks, before its commit.
  CheckedNow
  /// The brief was specified before this run: no check ran.
  NotChecked
}

fn to_implementation(work: Work, lines: List(Said), checked: Checked) -> Steps {
  let is_there = git.current_branch(work.files) == work.impl
  let exists = git.branch_exists(work.files, work.impl)
  let is_on_main = git.has_path(work.files, "main", work.path)
  implementation_actions(
    on_implementation: is_there,
    implementation_exists: exists,
    planning_on_main: is_on_main,
    pull_requests: work.pull_requests,
  )
  |> list.fold(Ok(lines), fn(done, action) {
    use lines <- result.try(done)
    case action {
      SwitchToImplementation ->
        acted(git.switch(work.files, work.impl), lines, fn() {
          "Could not switch to the branch " <> work.impl <> "."
        })
        |> result.map(fn(_) {
          list.append(lines, [Done("switched to the branch " <> work.impl)])
        })
      MergePlan -> merge_plan(work, lines, checked)
      CreateImplementation ->
        case turn_on_main(work) {
          #(queue.HasTurn, None) ->
            create_implementation(work, work.impl, "main", lines)
          #(queue.HasTurn, Some(below)) -> {
            let base = implementation_of(work, below)
            create_implementation(
              work,
              work.impl,
              base,
              list.append(lines, [
                Noted(
                  below
                  <> " is closed on "
                  <> base
                  <> ", and main does not have it yet. "
                  <> work.name
                  <> " builds on "
                  <> base
                  <> ".",
                ),
              ]),
            )
          }
          #(waits, _) -> Ok(list.append(lines, [Noted(wait(work, waits))]))
        }
    }
  })
}

fn create_implementation(
  work: Work,
  branch: String,
  from: String,
  lines: List(Said),
) -> Steps {
  acted(git.create_branch_from(work.files, branch, from), lines, fn() {
    "Could not create the branch " <> branch <> " from " <> from <> "."
  })
  |> result.map(fn(_) {
    list.append(lines, [
      Done("created the branch " <> branch <> " from " <> from),
    ])
  })
}

/// The queue of a feature and its open briefs, as the main branch has them.
/// The tree of a planning branch or of a worktree can be older.
fn feature_on_main(work: Work, id: String) -> #(List(String), List(Brief)) {
  let places = paths.read(work.files)
  let queue =
    git.file_at(work.files, "main", feature_map.path(places))
    |> result.try(fn(text) {
      feature_map.parse(text) |> result.replace_error(Nil)
    })
    |> result.unwrap([])
    |> list.find(fn(feature) { feature.id == id })
    |> result.map(fn(feature) { feature.queue })
    |> result.unwrap([])
  let folder = paths.docs(places, "briefs")
  let open =
    git.files_at(work.files, "main", folder)
    |> list.filter(string.ends_with(_, ".md"))
    |> list.filter_map(fn(path) {
      git.file_at(work.files, "main", path)
      |> result.map(brief.parse(path, _))
    })
    |> brief.for_feature(id)
  #(queue, open)
}

fn implementation_of(work: Work, name: String) -> String {
  in_folder(settings.branch_prefix(settings.read(work.files)), "impl/" <> name)
}

/// The turn of the brief of this advance, from the main branch, and the
/// brief that its implementation builds on, when one is closed and waits for
/// its merge. A brief with no feature has no queue.
fn turn_on_main(work: Work) -> #(queue.Turn, Option(String)) {
  case work.feature {
    brief.Maintenance | brief.NoFeature -> #(queue.HasTurn, None)
    brief.OfFeature(id) -> {
      let #(names, briefs) = feature_on_main(work, id)
      let others =
        list.map(briefs, brief.name)
        |> list.filter(fn(each) { each != work.name })
      // One brief asks git nothing more.
      case others {
        [] -> #(queue.HasTurn, None)
        _ -> {
          // A brief that is closed on its branch is not open for the turn.
          let waiting = brief_next.closed_and_waiting(work.files, others)
          let open =
            list.filter(others, fn(each) { !list.contains(waiting, each) })
          #(
            queue.turn(
              work.name,
              names,
              [work.name, ..open],
              list.filter(open, fn(other) {
                git.branch_exists(work.files, implementation_of(work, other))
              }),
            ),
            queue.base(work.name, names, waiting),
          )
        }
      }
    }
  }
}

/// The words of a brief that waits for its turn.
fn wait(work: Work, turn: queue.Turn) -> String {
  let feature = brief.feature_word(work.feature)
  let again = fn(other) {
    "When "
    <> other
    <> " is closed and merged: emrys brief advance "
    <> work.name
    <> " --by <developer>"
  }
  case turn {
    queue.HasTurn -> ""
    queue.After(before) ->
      work.name
      <> " waits in the queue of the feature \""
      <> feature
      <> "\", after "
      <> before
      <> ". "
      <> again(before)
    queue.InWork(other) ->
      work.name
      <> " waits: the implementation of "
      <> other
      <> " is in work on "
      <> implementation_of(work, other)
      <> ". One implementation for each feature. "
      <> again(other)
    queue.NoPlace(others) ->
      work.name
      <> " waits: it has no place in the queue of the feature \""
      <> feature
      <> "\", and "
      <> and_list(others)
      <> case others {
        [_] -> " is"
        _ -> " are"
      }
      <> " open too. The Product Owner decides the order. Then: emrys map queue "
      <> feature
      <> " <names in order>"
  }
}

/// "y", "y and z", or "x, y and z".
fn and_list(names: List(String)) -> String {
  case list.reverse(names) {
    [last, before, ..more] ->
      string.join(list.reverse([before, ..more]), ", ") <> " and " <> last
    _ -> string.join(names, "")
  }
}

/// After the implementation of a brief merged: start the next brief of the
/// queue of its feature, when it is specified and has no branch yet.
fn start_next(work: Work, lines: List(Said)) -> Steps {
  let next = case work.feature {
    brief.Maintenance | brief.NoFeature -> Error(Nil)
    brief.OfFeature(id) -> {
      let #(names, briefs) = feature_on_main(work, id)
      use name <- result.try(
        queue.first(names, list.map(briefs, brief.name))
        |> option.to_result(Nil),
      )
      use found <- result.try(
        list.find(briefs, fn(each) { brief.name(each) == name }),
      )
      let branch = implementation_of(work, name)
      case
        brief.status(found) == kind.last(feature_work.shape()),
        git.branch_exists(work.files, branch)
      {
        True, False -> Ok(#(id, found, branch))
        _, _ -> Error(Nil)
      }
    }
  }
  case next {
    Error(Nil) -> Ok(lines)
    Ok(#(id, found, branch)) -> {
      let lines =
        list.append(lines, [
          Noted(
            brief.name(found)
            <> " is the next brief of the queue of the feature \""
            <> id
            <> "\".",
          ),
        ])
      use lines <- result.try(create_implementation(work, branch, "main", lines))
      with_next(work, found, lines)
    }
  }
}

fn merge_plan(work: Work, lines: List(Said), checked: Checked) -> Steps {
  use lines <- result.try(joined(work, lines, checked))
  let holder = git.worktree_of(work.files, "main")
  use _ <- result.map(merge(
    work,
    holder,
    work.plan,
    with_trailers(
      work,
      "Merge the planning of "
        <> work.name
        <> " (specified by "
        <> work.by
        <> mark(work.mode)
        <> ")",
      trailers.PlanningMerged,
    ),
    lines,
    ", then run this command again.",
  ))
  list.append(lines, [
    Done(
      "merged "
      <> work.plan
      <> " into main"
      <> place(holder)
      <> " (specified by "
      <> work.by
      <> mark(work.mode)
      <> ")",
    ),
  ])
}

/// What a planning needs before it lands, from the count of the commits of
/// main that it does not have, the files where the two collide, and if this
/// run checked the files already.
pub type Join {
  /// The planning has each commit of main, and the checks ran: merge.
  NoJoin
  /// The planning has each commit of main, and no check ran in this run.
  CheckOnly
  /// The planning and main changed the same lines of these files.
  Collides(files: List(String))
  /// Merge main into the planning branch, then check.
  JoinMain
}

/// The join of a planning, decided from facts. git is asked for a collision
/// only when main has a commit that the planning does not have.
pub fn join(
  behind: Int,
  collision: fn() -> List(String),
  checked_now: Bool,
) -> Join {
  case behind, checked_now {
    0, True -> NoJoin
    0, False -> CheckOnly
    _, _ ->
      case collision() {
        [] -> JoinMain
        files -> Collides(files)
      }
  }
}

/// The planning has each commit of main, and its files pass the checks; or
/// the advance stops, and main did not change. Only on the planning branch:
/// from another branch, the merge is as before.
fn joined(work: Work, lines: List(Said), checked: Checked) -> Steps {
  let correct =
    " The planning was not merged, and main did not change. Correct the faults on this branch, and commit. Then run this command again."
  case git.current_branch(work.files) == work.plan {
    False -> Ok(lines)
    True -> {
      use behind <- result.try(behind_main(work, work.plan, lines, "planning"))
      case
        join(
          behind,
          fn() { git.collision(work.files, "main", work.plan) },
          checked == CheckedNow,
        )
      {
        NoJoin -> Ok(lines)
        CheckOnly -> {
          use changed <- result.try(differing(work, lines, "planning"))
          checked_against_main(
            Files(..work.files, changed: fn() { Ok(changed) }),
            lines,
            "The checks fail." <> correct,
          )
        }
        Collides(files) ->
          fail(
            lines,
            work.plan
              <> " collides with main in: "
              <> string.join(files, ", ")
              <> ". Nothing was merged, and main did not change. In this folder: git merge main, correct each file, and commit. Then run this command again.",
          )
        JoinMain -> {
          use lines <- result.try(
            acted(
              git.merge(work.files, "main", "Merge main into " <> work.plan),
              lines,
              fn() { "Could not merge main into " <> work.plan <> "." },
            )
            |> result.map(
              list.append(_, [Done("merged main into " <> work.plan)]),
            ),
          )
          use #(lines, files) <- result.try(renumbered(
            work,
            work.plan,
            lines,
            "planning",
          ))
          checked_against_main(
            files,
            lines,
            "With the commits of main, the checks fail." <> correct,
          )
        }
      }
    }
  }
}

/// The implementation has each commit of main, and the gate passed on the
/// joined files; or the advance stops, and main did not change. The gate
/// runs only after a join: a branch that has each commit of main does not
/// wait.
fn gated(work: Work) -> Steps {
  let again =
    " Then ask for the approval again: emrys brief advance "
    <> work.name
    <> " --by <the architect or the lead developer>"
  use behind <- result.try(behind_main(work, work.impl, [], "implementation"))
  case
    join(behind, fn() { git.collision(work.files, "main", work.impl) }, True)
  {
    NoJoin | CheckOnly -> Ok([])
    Collides(files) ->
      fail(
        [],
        work.impl
          <> " collides with main in: "
          <> string.join(files, ", ")
          <> ". Nothing was merged, and main did not change. In this folder: git merge main, correct each file, run the gate, and commit."
          <> again,
      )
    JoinMain -> {
      use lines <- result.try(
        acted(
          git.merge(work.files, "main", "Merge main into " <> work.impl),
          [],
          fn() { "Could not merge main into " <> work.impl <> "." },
        )
        |> result.map(fn(_) { [Done("merged main into " <> work.impl)] }),
      )
      use #(lines, files) <- result.try(renumbered(
        work,
        work.impl,
        lines,
        "implementation",
      ))
      let stopped =
        " The implementation was not merged, and main did not change. Correct it on this branch, run the gate, and commit."
        <> again
      case settings.gate(settings.read(work.files)) {
        [] ->
          checked_against_main(
            files,
            lines,
            "With the commits of main, the checks fail." <> stopped,
          )
          |> result.map(
            list.append(_, [
              Noted(
                "The settings name no gate. Only the checks of emrys ran on the joined files.",
              ),
            ]),
          )
        command -> {
          let name = string.join(command, " ")
          case work.files.run(files.root, command) {
            Ok(_) ->
              Ok(
                list.append(lines, [
                  Done("the gate passes with the commits of main: " <> name),
                ]),
              )
            Error(_) ->
              fail(
                lines,
                "The gate fails with the commits of main: "
                  <> name
                  <> "."
                  <> stopped,
              )
          }
        }
      }
    }
  }
}

/// After a join: each new record of the branch whose number a record of
/// main has gets the next number of its folder, in one commit. Gives the
/// lines, and the files as they are after it, for the checks.
fn renumbered(
  work: Work,
  branch: String,
  lines: List(Said),
  side: String,
) -> Result(#(List(Said), Files), List(Said)) {
  let files = work.files
  let folder = record.folder(paths.read(files)) <> "/"
  use changed <- result.try(differing(work, lines, side))
  // A record of the branch is new when main does not have it. git is asked
  // only for a record whose number another record of its folder has.
  let added =
    list.filter(changed, fn(path) {
      string.starts_with(path, folder)
      && string.ends_with(path, ".md")
      && record.number_faults(
        path,
        files.in_folder(files, record_number.folder_of(path)),
      )
      != []
      && !git.has_path(files, "main", path)
    })
  case record_number.plan(added, files.in_folder(files, _)) {
    [] -> Ok(#(lines, Files(..files, changed: fn() { Ok(changed) })))
    all -> {
      // The new text of each file of the branch that has an old path.
      let texts =
        list.filter_map(changed, fn(path) {
          use text <- result.try(files.read(path))
          let new = record_number.written(path, text, all)
          let to = case list.find(all, fn(each) { each.from == path }) {
            Ok(each) -> each.to
            Error(Nil) -> path
          }
          case new == text && to == path {
            True -> Error(Nil)
            False -> Ok(#(to, new))
          }
        })
      let moved = list.map(all, fn(each) { each.from })
      let done =
        list.try_each(texts, fn(file) { files.write(file.0, file.1) })
        |> result.try(fn(_) { list.try_each(moved, files.remove) })
        |> result.replace_error("the files were not written")
        |> result.try(fn(_) {
          git.commit_without(files, record_number.message(all), left_out(work))
        })
      use _ <- result.try(
        acted(done, lines, fn() {
          "Could not give a new number to " <> string.join(moved, ", ") <> "."
        }),
      )
      let linked =
        list.map(texts, fn(file) { file.0 })
        |> list.filter(fn(path) { !list.any(all, fn(each) { each.to == path }) })
      let said =
        list.flatten([
          list.map(all, fn(each) {
            Done(
              each.from
              <> " is now "
              <> each.to
              <> ": main has a record "
              <> record.four_digits(each.old)
              <> " in that folder."
              <> case linked {
                [] -> ""
                _ -> " The path changed in: " <> string.join(linked, ", ")
              },
            )
          }),
          [
            Done(
              "committed on "
              <> branch
              <> ": \""
              <> record_number.message(all)
              <> "\"",
            ),
          ],
          list.flat_map(changed, fn(path) {
            let text =
              list.key_find(texts, path)
              |> result.lazy_or(fn() { files.read(path) })
              |> result.unwrap("")
            record_number.in_words(text, all)
            |> list.map(fn(found) {
              Warned(
                path
                <> ", line "
                <> int.to_string(found.0)
                <> ", has \""
                <> found.1
                <> "\". If it names the record that is now "
                <> record.four_digits(found.2)
                <> ", change it.",
              )
            })
          }),
        ])
      // The files as they are now: each old path is gone, and each new text
      // is read.
      let renamed = fn(path) {
        case list.find(all, fn(each) { each.from == path }) {
          Ok(each) -> each.to
          Error(Nil) -> path
        }
      }
      Ok(#(
        list.append(lines, said),
        Files(
          ..files,
          read: fn(path) {
            case list.key_find(texts, path), list.contains(moved, path) {
              Ok(text), _ -> Ok(text)
              Error(Nil), True -> Error(Nil)
              Error(Nil), False -> files.read(path)
            }
          },
          list: fn(folder) {
            files.list(folder) |> list.map(renamed) |> list.unique
          },
          changed: fn() { Ok(list.map(changed, renamed) |> list.unique) },
        ),
      ))
    }
  }
}

/// The checks, where a changed file is a file that differs from main: the
/// files of the branch. A fault of another file stays a warning.
fn checked_against_main(
  files: Files,
  lines: List(Said),
  fault: String,
) -> Steps {
  let faults =
    list.filter_map(checks.changed(files), fn(printed) {
      case printed {
        Fault(text:) | FileFault(text:, ..) -> Ok(Failed(text))
        Line(_) -> Error(Nil)
      }
    })
  case faults {
    [] -> Ok(lines)
    _ -> fail(list.append(lines, faults), fault)
  }
}

/// What the end of a change does, after the close (engine record 0028).
pub type Landing {
  /// This is not the branch of the implementation, and the brief is not
  /// here: there is nothing to land.
  NotOnImplementation
  /// The branch has changes that are not committed.
  NotClean
  /// A person merges the pull request of the implementation.
  OpenPullRequest
  /// emrys merges the implementation into main.
  MergeImplementation
}

/// The landing, from the current branch, the branch of the implementation, if
/// the branch is clean, and if a person merges pull requests. Git is asked if
/// the branch is clean only on the branch of the implementation.
pub fn landing(
  branch: String,
  impl: String,
  is_clean: fn() -> Bool,
  pull_requests: Bool,
) -> Landing {
  case branch == impl {
    False -> NotOnImplementation
    True ->
      case is_clean(), pull_requests {
        False, _ -> NotClean
        True, True -> OpenPullRequest
        True, False -> MergeImplementation
      }
  }
}

/// With pull requests, the approval of an implementation is a commit of its
/// branch that changes no file: the merge of a person on the host has no
/// trailers. It is recorded one time: not when the last commit is the
/// approval of this brief, and not when main does not have the brief, because
/// the implementation is merged then.
fn approval(work: Work, brief_on_main: Bool) -> Steps {
  let is_recorded = fn() {
    git.last_message(work.files)
    |> trailers.records(
      work.feature,
      work.name,
      trailers.ImplementationApproved,
    )
  }
  case brief_on_main && !is_recorded() {
    False -> Ok([])
    True -> {
      let subject =
        commit_message(work.name, "approved", work.by, work.mode, None)
      use lines <- result.map(
        acted(
          git.commit_nothing(
            work.files,
            with_trailers(work, subject, trailers.ImplementationApproved),
          ),
          [],
          fn() { "The approval was not recorded: the commit failed." },
        ),
      )
      list.flatten([
        lines,
        [Done("committed on " <> work.impl <> ": \"" <> subject <> "\"")],
        case work.hand_off {
          True -> []
          False -> [
            Noted(
              "Push "
              <> work.impl
              <> " before a person merges the pull request: its last commit is the approval.",
            ),
          ]
        },
      ])
    }
  }
}

/// After the close, the brief is gone. What remains is to land the
/// implementation.
fn land(work: Work, branch: String) -> Steps {
  case
    landing(
      branch,
      work.impl,
      fn() { git.is_clean(work.files) },
      work.pull_requests,
    )
  {
    NotOnImplementation ->
      fail(
        [],
        work.path
          <> " does not exist on the branch \""
          <> branch
          <> "\". For a new change: emrys brief new "
          <> work.name
          <> " <feature>",
      )
    NotClean ->
      fail(
        [],
        "The brief is closed, but some changes are not committed. Commit them, then run this command again.",
      )
    OpenPullRequest -> {
      // The brief is closed here: main has it until the pull request merges.
      let on_main = git.file_at(work.files, "main", work.path)
      let work =
        Work(
          ..work,
          feature: on_main
            |> result.map(brief.feature_of_text)
            |> result.unwrap(brief.NoFeature),
          ticket: on_main
            |> option.from_result
            |> option.then(in_message(_, settings.read(work.files))),
        )
      use lines <- result.map(approval(work, result.is_ok(on_main)))
      // The words for the description, from the ticket of the brief of main.
      let words = case
        ticket_words.of_brief(
          result.unwrap(on_main, ""),
          ticket_words.system(settings.ticket_system(settings.read(work.files))),
          ticket_words.Implementation,
          settings.implementation_ticket_state(settings.read(work.files)),
        )
      {
        Some(sentence) -> " " <> sentence
        None -> ""
      }
      let base = case turn_on_main(work).1 {
        Some(below) -> {
          let base = implementation_of(work, below)
          ", with the base "
          <> base
          <> ": main does not have "
          <> base
          <> " yet"
        }
        None -> ""
      }
      // With draft pull requests, the pull request can exist already.
      let start = case
        settings.draft_pull_requests(settings.read(work.files)),
        turn_on_main(work).1
      {
        False, _ ->
          "Open the implementation pull request for the branch "
          <> work.impl
          <> base
          <> "."
        True, below ->
          "Mark the implementation pull request for the branch "
          <> work.impl
          <> " ready for review, or open it when none exists."
          <> case below {
            Some(below) -> {
              let base = implementation_of(work, below)
              " Its base is "
              <> base
              <> ": main does not have "
              <> base
              <> " yet."
            }
            None -> ""
          }
      }
      list.append(lines, [
        Field(
          "next",
          start <> words <> " The architect or the lead developer approves it.",
        ),
      ])
    }
    MergeImplementation -> {
      // The brief is closed here: main has it until this merge.
      let on_main = git.file_at(work.files, "main", work.path)
      let work =
        Work(
          ..work,
          feature: on_main
            |> result.map(brief.feature_of_text)
            |> result.unwrap(brief.NoFeature),
          // The merge of an implementation closes the issue of GitHub.
            ticket: on_main
            |> option.from_result
            |> option.then(fn(text) {
              let system =
                ticket_words.system(
                  settings.ticket_system(settings.read(work.files)),
                )
              ticket_words.ticket(text, system)
              |> option.map(ticket_words.in_merge_of_implementation(_, system))
            }),
        )
      use joined <- result.try(gated(work))
      let holder = git.worktree_of(work.files, "main")
      use _ <- result.try(merge(
        work,
        holder,
        work.impl,
        with_trailers(
          work,
          "Merge the implementation of "
            <> work.name
            <> " (approved by "
            <> work.by
            <> ")",
          trailers.ImplementationMerged,
        ),
        joined,
        ".",
      ))
      let merged =
        list.append(joined, [
          Done(
            "merged "
            <> work.impl
            <> " into main"
            <> place(holder)
            <> " (approved by "
            <> work.by
            <> ")",
          ),
        ])
      let product_owner = [
        Field(
          "next",
          "The Product Owner compares the result with the done-when sentence, and decides the horizon of the feature in "
            <> feature_map.path(paths.read(work.files))
            <> ".",
        ),
        Field("who", "Product Owner"),
      ]
      // The next brief of the queue starts first: then this folder is on its
      // branch, and git permits the deletion of the branch that merged. The
      // lines keep their order.
      case start_next(work, []) {
        Ok(started) ->
          Ok(
            list.flatten([
              merged,
              branch_prune.after_landing(work.files, [work.plan, work.impl]),
              product_owner,
              started,
            ]),
          )
        Error(failed) -> Error(list.flatten([merged, product_owner, failed]))
      }
    }
  }
}

fn merge(
  work: Work,
  holder: Option(String),
  branch: String,
  message: String,
  lines: List(Said),
  end: String,
) -> Steps {
  case holder {
    // Another worktree holds main: git merges into main only there.
    Some(worktree) ->
      acted(git.merge_in(work.files, worktree, branch, message), lines, fn() {
        "The merge of "
        <> branch
        <> " into main failed in the worktree "
        <> worktree
        <> ". Resolve it there by hand"
        <> end
      })
    None -> {
      let fault = fn() {
        "The merge of "
        <> branch
        <> " into main failed. Resolve it by hand"
        <> end
      }
      use _ <- result.try(acted(git.switch(work.files, "main"), lines, fault))
      acted(git.merge(work.files, branch, message), lines, fault)
    }
  }
}

/// The words " in the worktree <folder>" of a merge that another worktree
/// holds, or no words.
fn place(holder: Option(String)) -> String {
  case holder {
    Some(worktree) -> " in the worktree " <> worktree
    None -> ""
  }
}

fn with_next(work: Work, found: Brief, lines: List(Said)) -> Steps {
  brief_next.lines(work.files, found)
  |> result.map(fn(next) {
    list.flatten([lines, [Text("")], report.texts(next)])
  })
  |> result.map_error(report.texts)
}

/// An action of git: the lines go on, or they end with the fault and what
/// git said.
fn acted(
  done: Result(Nil, String),
  lines: List(Said),
  fault: fn() -> String,
) -> Steps {
  case done {
    Ok(Nil) -> Ok(lines)
    Error(said) -> fail(lines, fault() <> files.said(said))
  }
}

/// The folder is in a git repository. When it is not, git is asked whether it
/// is installed, so that a person with no git is not told to make a
/// repository.
fn in_repository(
  files: Files,
  next: fn(Nil) -> Result(a, List(Said)),
) -> Result(a, List(Said)) {
  case git.is_repository(files) {
    True -> next(Nil)
    False ->
      case git.is_installed(files) {
        True -> fail([], "This folder is not a git repository.")
        False ->
          fail(
            [],
            "git is not installed: it is not on the PATH. Install git, then run this command again.",
          )
      }
  }
}

fn needs(
  is_so: Bool,
  lines: List(Said),
  fault: String,
  next: fn(Nil) -> Result(a, List(Said)),
) -> Result(a, List(Said)) {
  case is_so {
    True -> next(Nil)
    False -> fail(lines, fault)
  }
}

fn fail(lines: List(Said), fault: String) -> Result(a, List(Said)) {
  Error(list.append(lines, [Failed(fault)]))
}
