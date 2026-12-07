//// The bookkeeping of a decision: the status, the commit with the name of
//// the person, the branches, and the local merges (engine record 0010).
////
//// Each step adds the lines that a person reads. A fault gives the lines
//// before it, and then its own.

import emrys/brief
import emrys/brief_next
import emrys/brief_status
import emrys/checks.{Fault, FileFault, Line}
import emrys/document
import emrys/feature_map
import emrys/feature_pages
import emrys/feature_work
import emrys/files.{type Files}
import emrys/git
import emrys/kind
import emrys/new_records
import emrys/record
import emrys/report.{type Said, Done, Failed, Field, Noted, Stopped, Text}
import emrys/settings
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// A branch of a brief, in the folder of the branches of the root, if the
/// settings name one: `samples/demo` and `plan/x` give `samples/demo/plan/x`.
pub fn in_folder(prefix: Option(String), branch: String) -> String {
  case prefix {
    None -> branch
    Some(folder) -> folder <> "/" <> branch
  }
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
  /// A fast-forward of the text from the first status, through these
  /// statuses.
  Forward(text: String, statuses: List(String))
  /// A fast-forward of a brief that is not at the first status.
  NotFromFirst(first: String, status: String)
  /// The last status of the planning is there: the implementation starts.
  ToImplementation(text: String)
  /// One status of the planning, and if it is the last.
  Next(text: String, status: String, is_last: Bool)
  /// The status of the brief is not one of these.
  StatusNotValid(status: String, names: List(String))
  KindHasNoStatus
}

/// Where an advance goes, for the statuses of this kind.
pub fn route(text: Result(String, Nil), mode: Mode, shape: kind.Kind) -> Route {
  case text, mode {
    Error(Nil), FastForward -> NoBrief
    Error(Nil), OneStatus -> Land
    Ok(text), FastForward -> {
      let status = document.field(text, "Status")
      case kind.first(shape), kind.after(shape, status) {
        Ok(first), Ok(later) if first == status -> Forward(text, later)
        Ok(first), _ -> NotFromFirst(first, status)
        Error(Nil), _ -> KindHasNoStatus
      }
    }
    Ok(text), OneStatus -> {
      let status = document.field(text, "Status")
      case kind.after(shape, status) {
        Error(Nil) -> StatusNotValid(status, kind.names(shape))
        Ok([]) -> ToImplementation(text)
        Ok([new, ..later]) -> Next(text, new, later == [])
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
fn mark(work: Work) -> String {
  case work.mode {
    FastForward -> ", fast-forward"
    OneStatus -> ""
  }
}

fn start(files: Files, name: String, by: String, mode: Mode) -> Steps {
  let path = checks.brief_path(name)
  let name = brief.name_of(path)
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
      mode:,
      other_owner: other_owner(
        files.read(path) |> result.unwrap("") |> document.field("Feature"),
        feature_map.read_map(files) |> result.unwrap(feature_map.Map([], [])),
        by,
      ),
    )
  use _ <- needs(
    git.is_repository(work.files),
    [],
    "This folder is not a git repository.",
  )
  use _ <- needs(
    git.branch_exists(work.files, "main"),
    [],
    "No branch named main.",
  )
  let branch = git.current_branch(work.files)
  case route(files.read(path), mode, feature_work.shape()) {
    NoBrief -> fail([], path <> " does not exist.")
    Land -> land(work, branch)
    KindHasNoStatus -> fail([], "The kind of work has no status.")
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
    Forward(text, later) ->
      forward(work, branch, text, later) |> with_owner_note(work)
    ToImplementation(text) -> {
      use _ <- needs(
        git.is_clean(work.files),
        [],
        "Some changes are not committed. Commit them, then run this command again.",
      )
      use lines <- result.try(to_implementation(work, []))
      with_next(work, text, lines)
    }
    Next(text, new, is_last) ->
      plan(work, branch, text, new, is_last)
      |> with_owner_note(work)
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
  feature: String,
  map: feature_map.Map,
  by: String,
) -> Option(OtherOwner) {
  let same = fn(name) { string.lowercase(string.trim(name)) }
  let area =
    list.find(map.features, fn(each) { each.id == feature })
    |> result.map(fn(each) { each.area })
    |> result.unwrap(None)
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
  text: String,
  new: String,
  is_last: Bool,
) -> Steps {
  use lines <- result.try(on_plan_branch(work, branch))
  use _ <- result.try(case is_last {
    True -> records_accepted(work, text, lines)
    False -> Ok(lines)
  })
  use #(lines, changed) <- result.try(step(work, text, new, lines))
  with_next(work, changed, lines)
}

/// The status, the checks, the commit, and after the last status the branch
/// of the implementation. The lines and the new text of the brief.
fn step(
  work: Work,
  text: String,
  new: String,
  lines: List(Said),
) -> Result(#(List(Said), String), List(Said)) {
  use change <- result.try(
    brief_status.of_text(work.files, work.path, text, new)
    |> result.map_error(fn(fault) {
      list.append(lines, [Failed(string.join(fault, "\n"))])
    }),
  )
  use _ <- needs(
    work.files.write(work.path, change.text) |> result.is_ok,
    lines,
    work.path <> " could not be written.",
  )
  let lines = list.append(lines, [Done(first(change.lines))])
  let faults =
    list.filter_map(checks.changed(work.files), fn(printed) {
      case printed {
        Fault(text:) | FileFault(text:, ..) -> Ok(Failed(text))
        Line(_) -> Error(Nil)
      }
    })
  let status = document.field(text, "Status")
  case faults {
    [_, ..] -> {
      let _ = work.files.write(work.path, text)
      fail(
        list.append(lines, faults),
        "The checks fail, so nothing was committed and the status is \""
          <> status
          <> "\" again. Correct the faults, then run this command again.",
      )
    }
    [] -> {
      use lines <- result.try(commit(work, text, status, new, lines))
      use lines <- result.try(case kind.is_last(change.move) {
        True -> to_implementation(work, lines)
        False -> Ok(lines)
      })
      Ok(#(lines, change.text))
    }
  }
}

/// A fast-forward: the faults of every status first, then each status in
/// order. It stops before the last status while the architect has a record
/// to accept.
fn forward(
  work: Work,
  branch: String,
  text: String,
  later: List(String),
) -> Steps {
  use _ <- result.try(forward_faults(work, text, later))
  use lines <- result.try(on_plan_branch(work, branch))
  forward_each(work, text, later, lines)
}

/// Each fault that would stop a status of the fast-forward, before any change.
fn forward_faults(work: Work, text: String, later: List(String)) -> Steps {
  let last = list.last(later) |> result.unwrap("")
  let rules = case brief_status.kind_of(work.files) {
    Error(faults) -> faults
    Ok(work_kind) -> kind.faults_at(work_kind, text, last)
  }
  let feature = document.field(text, "Feature")
  let pending = case feature_pages.has_pending(work.files, feature) {
    Ok(True) -> []
    Ok(False) -> [
      "The feature \""
      <> feature
      <> "\" has no pending specification. Write the stubs, and read them with: emrys feature pending "
      <> feature,
    ]
    Error(fault) -> [fault]
  }
  let record = case
    feature_work.architecture(text)
    && new_records.added(work.files, "HEAD") == []
  {
    True -> [
      "\"Architecture\" is yes, but the planning adds no engine or client record. Write it now (emrys record new <engine|client> <slug>), so the architect decides the shape before the code.",
    ]
    False -> []
  }
  case list.flatten([rules, pending, record]) {
    [] -> Ok([])
    faults ->
      Error([
        Failed(work.path <> " cannot be fast-forwarded, and nothing changed:"),
        ..list.map(faults, fn(fault) { Text("      - " <> fault) })
      ])
  }
}

fn forward_each(
  work: Work,
  text: String,
  statuses: List(String),
  lines: List(Said),
) -> Steps {
  case statuses {
    [] -> with_next(work, text, lines)
    [new, ..later] -> {
      let is_last = later == []
      case is_last, to_accept(work, text) {
        True, Ok(#(path, who)) ->
          Ok(stop_for_record(work, text, path, who, lines))
        _, _ -> {
          use #(lines, changed) <- result.try(step(work, text, new, lines))
          forward_each(work, changed, later, lines)
        }
      }
    }
  }
}

/// Who accepts a proposed record of the planning.
type Accepter {
  Architect
  /// The owner of the area, by name, or none: then the Product Owner
  /// accepts. The second text is the name of the area.
  AreaOwner(owner: Option(String), area: String)
}

/// The first record of the planning that is not accepted yet, and who accepts
/// it: a record of a stack first, for the architect, then a record of an area,
/// for its owner.
fn to_accept(work: Work, text: String) -> Result(#(String, Accepter), Nil) {
  case proposed_of_stacks(work, text) {
    Ok(path) -> Ok(#(path, Architect))
    Error(Nil) -> proposed_of_areas(work)
  }
}

/// A record of a stack that the architect has not accepted yet.
fn proposed_of_stacks(work: Work, text: String) -> Result(String, Nil) {
  case feature_work.architecture(text) {
    False -> Error(Nil)
    True ->
      new_records.added(work.files, "main...HEAD")
      |> list.find(is_proposed(work, _))
  }
}

/// A record of an area that its owner has not accepted yet (engine record
/// 0027). A map with no areas has none, and git is not asked.
fn proposed_of_areas(work: Work) -> Result(#(String, Accepter), Nil) {
  case feature_map.read_map(work.files) {
    Ok(feature_map.Map(areas: [_, ..] as areas, ..)) -> {
      use path <- result.map(
        new_records.added_to_areas(work.files, "main...HEAD")
        |> list.find(is_proposed(work, _)),
      )
      let id = case string.split(path, "/") {
        [_, _, _, id, ..] -> id
        _ -> ""
      }
      #(
        path,
        AreaOwner(
          feature_map.area_owner(areas, feature_map.AreaId(id)),
          feature_map.area_name(areas, feature_map.AreaId(id)),
        ),
      )
    }
    _ -> Error(Nil)
  }
}

fn is_proposed(work: Work, path: String) -> Bool {
  work.files.read(path) |> result.unwrap("") |> record.is_proposed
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
  text: String,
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
    Field("status", document.field(text, "Status")),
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
fn records_accepted(work: Work, text: String, lines: List(Said)) -> Steps {
  case feature_work.architecture(text) {
    False -> areas_accepted(work, lines)
    True -> {
      let added = new_records.added(work.files, "main...HEAD")
      let proposed = list.find(added, is_proposed(work, _))
      case added, proposed {
        [], _ ->
          fail(
            lines,
            "\"Architecture\" is yes, but the planning adds no engine or client record. Write it now (emrys record new <engine|client> <slug>), so the architect decides the shape before the code.",
          )
        _, Ok(path) -> fail(lines, accepts(Architect, path, "\"specified\""))
        _, Error(Nil) -> areas_accepted(work, lines)
      }
    }
  }
}

/// The owner of an area accepts its records before "specified": the code of
/// its briefs is built on them.
fn areas_accepted(work: Work, lines: List(Said)) -> Steps {
  case proposed_of_areas(work) {
    Ok(#(path, who)) -> fail(lines, accepts(who, path, "\"specified\""))
    Error(Nil) -> Ok(lines)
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
    "Brief "
    <> work.name
    <> ": "
    <> new
    <> " (decided by "
    <> work.by
    <> mark(work)
    <> case work.other_owner {
      Some(OtherOwner(owner:, ..)) -> ", owner " <> owner
      None -> ""
    }
    <> ")"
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
  is_there: Bool,
  exists: Bool,
  is_on_main: Bool,
  pull_requests: Bool,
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
  implementation_actions(is_there, exists, is_on_main, work.pull_requests)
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
      <> mark(work)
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
      <> mark(work)
      <> ")",
    ),
  ])
}

/// After the close, the brief is gone. What remains is to land the
/// implementation.
fn land(work: Work, branch: String) -> Steps {
  use _ <- needs(
    branch == work.impl,
    [],
    work.path
      <> " does not exist on the branch \""
      <> branch
      <> "\". For a new change: emrys brief new "
      <> work.name
      <> " <feature>",
  )
  use _ <- needs(
    git.is_clean(work.files),
    [],
    "The brief is closed, but some changes are not committed. Commit them, then run this command again.",
  )
  case work.pull_requests {
    True ->
      Ok([
        Field(
          "next",
          "Open the implementation pull request for the branch "
            <> work.impl
            <> ". The architect or the lead developer approves it.",
        ),
      ])
    False -> {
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

fn with_next(work: Work, text: String, lines: List(Said)) -> Steps {
  brief_next.lines(work.files, work.path, text)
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

fn first(lines: List(String)) -> String {
  list.first(lines) |> result.unwrap("")
}
