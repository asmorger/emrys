//// A kind of work: its statuses in order, and what each status adds (engine
//// record 0006). It knows no status and no section by name, and no word of a
//// fault: each kind gives its faults as values of its own type.

import emrys/brief.{type Brief}
import emrys/document
import gleam/list
import gleam/option.{type Option, None, Some}

/// The faults that a rule finds in the text of a brief.
pub type Rule(fault) =
  fn(String) -> List(fault)

/// The lines that a note gives to the person when the brief has no fault.
pub type Note =
  fn(String) -> List(String)

/// The rules apply from this status on, and so do the notes.
/// The step is what comes next, and entered is what a person reads when a
/// brief gets this status (engine record 0008).
pub type Status(fault) {
  Status(
    name: String,
    rules: List(Rule(fault)),
    notes: List(Note),
    step: Step,
    entered: fn() -> List(String),
  )
}

/// The step for a brief with this name, and where its planning is.
pub type Step =
  fn(String, Planning) -> NextStep

/// Where the planning of a brief is.
pub type Planning {
  /// On the main branch, or there is nothing to wait for.
  OnMain
  /// Not on the main branch, in a repository where a person merges a pull
  /// request.
  WaitsForPullRequest
  /// Not on the main branch, in a repository where the advance merges.
  WaitsForMerge
  /// On the main branch, and another brief of the feature is first: it is
  /// before this one in the queue, or its implementation is in work.
  WaitsForBrief(before: String, feature: String, why: WhyFirst)
  /// On the main branch, with other open briefs of the feature, and the
  /// queue of the feature does not name this brief.
  WaitsForOrder(feature: String)
}

/// Why another brief is first.
pub type WhyFirst {
  BeforeInQueue
  ImplementationInWork
}

/// Where the planning is, from what the files and the settings say.
pub fn planning(
  on_main on_main: Bool,
  pull_requests pull_requests: Bool,
) -> Planning {
  case on_main, pull_requests {
    True, _ -> OnMain
    False, True -> WaitsForPullRequest
    False, False -> WaitsForMerge
  }
}

/// What comes next for a brief (engine record 0008): the lines of the next
/// action, the skill of the step if it has one, and who does it.
pub type NextStep {
  NextStep(next: List(String), skill: Option(String), who: String)
}

/// A kind has one status at least: the first, then the others in order.
pub type Kind(fault) {
  Kind(name: String, first: Status(fault), rest: List(Status(fault)))
}

/// The status of a brief is not a status of the kind.
pub type NotAStatus {
  NotAStatus(status: String, names: List(String))
}

/// Why a brief does not get a status.
pub type Stop(fault) {
  UnknownStatus
  CurrentNotValid(current: String)
  /// The next status, or none after the last one.
  NotNext(current: String, next: Option(String))
  HasFaults(faults: List(fault))
}

/// Where a brief is in the order of a kind: only `locate` makes one, so a
/// position is always a status of the kind (engine record 0028).
pub opaque type Position(fault) {
  Position(status: Status(fault), later: List(String))
}

/// The position of the brief, or why its status is not one of the kind.
pub fn locate(
  kind: Kind(fault),
  brief: Brief,
) -> Result(Position(fault), NotAStatus) {
  let current = brief.status(brief)
  case list.split_while(statuses(kind), fn(status) { status.name != current }) {
    #(_, [status, ..later]) ->
      Ok(Position(status:, later: list.map(later, fn(each) { each.name })))
    #(_, []) -> Error(NotAStatus(current, names(kind)))
  }
}

/// The name of the status at this position.
pub fn name(position: Position(fault)) -> String {
  position.status.name
}

/// The statuses after this position, in order.
pub fn later(position: Position(fault)) -> List(String) {
  position.later
}

/// The step of a brief with this name, at this position.
pub fn step(
  position: Position(fault),
  name: String,
  planning: Planning,
) -> NextStep {
  position.status.step(name, planning)
}

/// A move of a brief to the next status, that the kind allowed: only `move`
/// makes one, and only a move writes a new status into a brief (engine record
/// 0028).
pub opaque type Move {
  Move(from: String, to: String, is_last: Bool, entered: List(String))
}

/// The status before the move.
pub fn from(move: Move) -> String {
  move.from
}

/// The status after the move.
pub fn to(move: Move) -> String {
  move.to
}

/// The move is to the last status of the kind.
pub fn is_last(move: Move) -> Bool {
  move.is_last
}

/// What a person reads when the brief gets the new status.
pub fn entered(move: Move) -> List(String) {
  move.entered
}

/// The brief with the new status of the move in its first line "Status".
pub fn written(move: Move, brief: Brief) -> Brief {
  brief.parse(
    brief.path(brief),
    document.with_first_field(brief.text(brief), "Status", move.to),
  )
}

/// The faults of a brief, for the status that it has, or why its status is
/// not one of the kind.
pub fn faults(
  kind: Kind(fault),
  brief: Brief,
) -> Result(List(fault), NotAStatus) {
  case reached(kind, brief.status(brief)) {
    [] -> Error(NotAStatus(brief.status(brief), names(kind)))
    statuses -> Ok(rule_faults(statuses, brief.text(brief)))
  }
}

/// The faults that the brief would have with this status.
pub fn faults_at(
  kind: Kind(fault),
  brief: Brief,
  status: String,
) -> Result(List(fault), NotAStatus) {
  faults(
    kind,
    brief.parse(
      brief.path(brief),
      document.with_first_field(brief.text(brief), "Status", status),
    ),
  )
}

/// The move of the brief to this status, or why it does not get it.
pub fn move(
  kind: Kind(fault),
  brief: Brief,
  new: String,
) -> Result(Move, Stop(fault)) {
  case reached(kind, new) |> list.reverse, locate(kind, brief) {
    [], _ -> Error(UnknownStatus)
    _, Error(NotAStatus(status:, ..)) -> Error(CurrentNotValid(status))
    [status, ..] as statuses, Ok(position) ->
      case
        position.later,
        rule_faults(list.reverse(statuses), brief.text(brief))
      {
        [next, ..], [] if next == new ->
          Ok(Move(
            from: name(position),
            to: new,
            is_last: new == last(kind),
            entered: status.entered(),
          ))
        [next, ..], faults if next == new -> Error(HasFaults(faults))
        [next, ..], _ -> Error(NotNext(name(position), Some(next)))
        [], _ -> Error(NotNext(name(position), None))
      }
  }
}

/// The first status of the kind.
pub fn first(kind: Kind(fault)) -> String {
  kind.first.name
}

/// The last status of the kind.
pub fn last(kind: Kind(fault)) -> String {
  case list.last(kind.rest) {
    Ok(status) -> status.name
    Error(Nil) -> kind.first.name
  }
}

/// The statuses of the kind, in order.
pub fn statuses(kind: Kind(fault)) -> List(Status(fault)) {
  [kind.first, ..kind.rest]
}

/// The names of the statuses, in order.
pub fn names(kind: Kind(fault)) -> List(String) {
  list.map(statuses(kind), fn(status) { status.name })
}

fn rule_faults(statuses: List(Status(fault)), text: String) -> List(fault) {
  list.flat_map(statuses, fn(status) { status.rules })
  |> list.flat_map(fn(rule) { rule(text) })
}

/// The notes for a brief that has no fault. A status that the kind does not
/// have has none.
pub fn notes(kind: Kind(fault), brief: Brief) -> List(String) {
  reached(kind, brief.status(brief))
  |> list.flat_map(fn(status) { status.notes })
  |> list.flat_map(fn(note) { note(brief.text(brief)) })
}

/// The statuses up to this one, or none when the kind does not have it.
fn reached(kind: Kind(fault), name: String) -> List(Status(fault)) {
  let #(before, after) =
    list.split_while(statuses(kind), fn(status) { status.name != name })
  case after {
    [] -> []
    [status, ..] -> list.append(before, [status])
  }
}
