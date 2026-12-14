//// The bookkeeping of a decision: the status, the commit with the name of
//// the person, the branches, and the local merges (engine record 0010).
////
//// Each step adds the lines that a person reads. A fault gives the lines
//// before it, and then its own.

import emrys/brief.{type Brief}
import emrys/brief_next
import emrys/brief_pending
import emrys/brief_status
import emrys/checks.{Fault, FileFault, Line}
import emrys/feature_map
import emrys/feature_pages
import emrys/feature_work
import emrys/files.{type Files, Files}
import emrys/git
import emrys/kind
import emrys/new_records
import emrys/record
import emrys/report.{
  type Said, Done, Failed, Field, Noted, Stopped, Text, Warned,
}
import emrys/role
import emrys/settings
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
    pull_requests: Bool,
    /// emrys pushes the branches that this run changed (engine record 0036).
    hand_off: Bool,
    mode: Mode,
    /// The owner of the area of the feature of the brief, when the person is
    /// not that owner: then the commit of a status names them.
    other_owner: Option(OtherOwner),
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

fn start(files: Files, name: String, by: String, mode: Mode) -> Steps {
  let path = checks.brief_path(name)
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
      use lines <- result.try(to_implementation(work, []))
      with_next(work, found, lines) |> with_pushes(work)
    }
    Next(found, new, is_last) ->
      plan(work, branch, found, new, is_last)
      |> with_pushes(work)
      |> with_owner_note(work)
  }
}

/// The branches that the lines of a run say it changed: the planning, when a
/// status was committed on it, and main, when a branch was merged into it.
/// These are the lines that the gate of the model reads too (engine record
/// 0016). A branch that the run only created or switched to is not there.
pub fn pushes(lines: List(Said), plan: String) -> List(String) {
  let committed =
    list.any(lines, fn(line) {
      case line {
        Done(text) -> string.starts_with(text, "committed on " <> plan <> ":")
        _ -> False
      }
    })
  let merged =
    list.any(lines, fn(line) {
      case line {
        Done("merged " <> text) -> string.contains(text, " into main")
        _ -> False
      }
    })
  list.flatten([
    case committed {
      True -> [plan]
      False -> []
    },
    case merged {
      True -> ["main"]
      False -> []
    },
  ])
}

/// With HAND_OFF=yes, each branch that the run changed is pushed to the
/// remote of main, and the lines of the pushes come before the next step. A
/// push that fails is a warning: the decision stays (engine record 0036).
fn with_pushes(steps: Steps, work: Work) -> Steps {
  case steps, work.hand_off {
    Ok(lines), True ->
      case pushes(lines, work.plan) {
        [] -> steps
        branches -> {
          let #(done, rest) =
            list.split_while(lines, fn(line) {
              case line {
                Done(_) -> True
                _ -> False
              }
            })
          Ok(list.flatten([done, push_each(work, branches), rest]))
        }
      }
    _, _ -> steps
  }
}

fn push_each(work: Work, branches: List(String)) -> List(Said) {
  case git.remote_of(work.files, "main") {
    None -> [
      Warned(
        "HAND_OFF is yes, but main has no remote: nothing was pushed, and the brief stays on this computer.",
      ),
    ]
    Some(remote) ->
      list.map(branches, fn(branch) {
        case git.push(work.files, remote, branch) {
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
  use lines <- result.try(on_plan_branch(work, branch))
  use _ <- result.try(case is_last {
    True -> records_accepted(work, found, lines)
    False -> Ok(lines)
  })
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
  let faults =
    list.filter_map(
      checks.changed(with_brief(work.files, change.brief)),
      fn(printed) {
        case printed {
          Fault(text:) | FileFault(text:, ..) -> Ok(Failed(text))
          Line(_) -> Error(Nil)
        }
      },
    )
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
        work.path <> " could not be written.",
      )
      let lines = list.append(lines, [Done(brief_status.moved(change))])
      use lines <- result.try(commit(
        work,
        brief.text(found),
        status,
        new,
        lines,
      ))
      use lines <- result.try(case kind.is_last(change.move) {
        True -> to_implementation(work, lines)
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
  use lines <- result.try(on_plan_branch(work, branch))
  forward_each(work, found, later, lines)
}

/// Each fault that would stop a status of the fast-forward, before any change.
fn fast_forward_faults(work: Work, found: Brief) -> Steps {
  let rules = case brief_status.kind_of(work.files) {
    Error(faults) -> faults
    Ok(work_kind) ->
      kind.faults_at(work_kind, found, kind.last(work_kind))
      |> feature_work.describe_faults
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
  records_added: fn() -> List(String),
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
    case architecture && records_added() == [] {
      True -> [no_stack_record]
      False -> []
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
            NoStackRecord -> acceptance_of_areas(work)
            asked -> asked
          }
        _ -> NoneWaits
      }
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
  stack_records: fn() -> List(Added),
  area_records: fn() -> List(Added),
) -> Acceptance {
  case architecture {
    False -> area_acceptance(areas, area_records)
    True ->
      case stack_records() {
        [] -> NoStackRecord
        added ->
          case list.find(added, fn(each) { each.proposed }) {
            Ok(Added(path:, ..)) -> Awaits(path, Architect)
            Error(Nil) -> area_acceptance(areas, area_records)
          }
      }
  }
}

fn area_acceptance(
  areas: List(feature_map.Area),
  records: fn() -> List(Added),
) -> Acceptance {
  let proposed = case areas {
    [] -> Error(Nil)
    _ -> list.find(records(), fn(each) { each.proposed })
  }
  case proposed {
    Error(Nil) -> NoneWaits
    Ok(Added(path:, ..)) -> {
      // docs/records/areas/<id>/<record>
      let id = case string.split(path, "/") {
        [_, _, _, id, ..] -> feature_map.AreaId(id)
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
fn acceptance_of(work: Work, found: Brief) -> Acceptance {
  acceptance(
    feature_work.architecture(brief.text(found)),
    map_areas(work),
    fn() { added(work, new_records.added(work.files, "main...HEAD")) },
    fn() { added(work, new_records.added_to_areas(work.files, "main...HEAD")) },
  )
}

/// What the records of the areas ask, read from the files and from git.
fn acceptance_of_areas(work: Work) -> Acceptance {
  acceptance(False, map_areas(work), fn() { [] }, fn() {
    added(work, new_records.added_to_areas(work.files, "main...HEAD"))
  })
}

fn map_areas(work: Work) -> List(feature_map.Area) {
  case feature_map.read_map(work.files) {
    Ok(map) -> map.areas
    Error(_) -> []
  }
}

fn added(work: Work, paths: List(String)) -> List(Added) {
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
  /// On a branch that is not main and not the planning.
  WrongBranch
}

/// The branch of the planning, from the current branch, the name of the
/// branch of the planning, and if it exists.
pub fn plan_branch(
  branch: String,
  plan: String,
  plan_exists: Bool,
) -> PlanBranch {
  case branch {
    "main" if plan_exists -> PlanExists
    "main" -> CreatePlan
    _ if branch == plan -> OnPlan
    _ -> WrongBranch
  }
}

fn on_plan_branch(work: Work, branch: String) -> Steps {
  let exists = git.branch_exists(work.files, work.plan)
  case plan_branch(branch, work.plan, exists) {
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

/// The code is built on the records of the stacks, so the architect accepts
/// them before the last status; then the owner of an area accepts its records.
fn records_accepted(work: Work, found: Brief, lines: List(Said)) -> Steps {
  case acceptance_of(work, found) {
    NoStackRecord -> fail(lines, no_stack_record)
    Awaits(path:, by:) -> fail(lines, accepts(by, path, "\"specified\""))
    NoneWaits -> Ok(lines)
  }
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
  case git.commit_all(work.files, message) {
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
        ]),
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
fn to_implementation(work: Work, lines: List(Said)) -> Steps {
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
      MergePlan -> merge_plan(work, lines)
      CreateImplementation ->
        acted(
          git.create_branch_from(work.files, work.impl, "main"),
          lines,
          fn() { "Could not create the branch " <> work.impl <> " from main." },
        )
        |> result.map(fn(_) {
          list.append(lines, [
            Done("created the branch " <> work.impl <> " from main"),
          ])
        })
    }
  })
}

fn merge_plan(work: Work, lines: List(Said)) -> Steps {
  use _ <- result.map(merge(
    work,
    work.plan,
    "Merge the planning of "
      <> work.name
      <> " (specified by "
      <> work.by
      <> mark(work.mode)
      <> ")",
    lines,
    ", then run this command again.",
  ))
  list.append(lines, [
    Done(
      "merged "
      <> work.plan
      <> " into main (specified by "
      <> work.by
      <> mark(work.mode)
      <> ")",
    ),
  ])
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
    OpenPullRequest ->
      Ok([
        Field(
          "next",
          "Open the implementation pull request for the branch "
            <> work.impl
            <> ". The architect or the lead developer approves it.",
        ),
      ])
    MergeImplementation -> {
      use _ <- result.map(merge(
        work,
        work.impl,
        "Merge the implementation of "
          <> work.name
          <> " (approved by "
          <> work.by
          <> ")",
        [],
        ".",
      ))
      [
        Done(
          "merged " <> work.impl <> " into main (approved by " <> work.by <> ")",
        ),
        Field(
          "next",
          "The Product Owner compares the result with the done-when sentence, and decides the horizon of the feature in "
            <> feature_map.path
            <> ".",
        ),
        Field("who", "Product Owner"),
      ]
    }
  }
}

fn merge(
  work: Work,
  branch: String,
  message: String,
  lines: List(Said),
  end: String,
) -> Steps {
  let fault = fn() {
    "The merge of " <> branch <> " into main failed. Resolve it by hand" <> end
  }
  use _ <- result.try(acted(git.switch(work.files, "main"), lines, fault))
  acted(git.merge(work.files, branch, message), lines, fault)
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
