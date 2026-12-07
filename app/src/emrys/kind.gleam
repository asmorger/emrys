//// A kind of work: its statuses in order, and what each status adds (engine
//// record 0006). It knows no status and no section by name.

import emrys/document
import gleam/list
import gleam/result
import gleam/string

/// The faults that a rule finds in the text of a document.
pub type Rule =
  fn(String) -> List(String)

/// The rules apply from this status on, and so do the notes. A note is a line
/// for the person when the document has no fault.
/// The step is what comes next, and entered is what a person reads when a
/// document gets this status (engine record 0008).
pub type Status {
  Status(
    name: String,
    rules: List(Rule),
    notes: List(Rule),
    step: Step,
    entered: fn() -> List(String),
  )
}

/// Why a document does not get a status.
pub type Stop {
  UnknownStatus
  CurrentNotValid(current: String)
  NotNext(current: String, next: Result(String, Nil))
  HasFaults(faults: List(String))
}

/// The step for a document with this name, that waits for a merge or not.
pub type Step =
  fn(String, Bool) -> List(String)

pub type Kind {
  Kind(name: String, statuses: List(Status))
}

/// A move of a document to the next status, that the kind allowed: only
/// `move` makes one, and only a move writes a new status into a text (engine
/// record 0028).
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

/// What a person reads when the document gets the new status.
pub fn entered(move: Move) -> List(String) {
  move.entered
}

/// The text with the new status of the move in its first line "Status".
pub fn written(move: Move, text: String) -> String {
  document.with_first_field(text, "Status", move.to)
}

/// The faults of a document, for the status that it has.
pub fn faults(kind: Kind, text: String) -> List(String) {
  let status = document.field(text, "Status")
  case reached(kind, status) {
    [] -> ["Status is \"" <> status <> "\". " <> use_one_of(kind)]
    statuses -> rule_faults(statuses, text)
  }
}

/// The move of the document to this status, or why it does not get it.
pub fn move(kind: Kind, text: String, new: String) -> Result(Move, Stop) {
  let current = document.field(text, "Status")
  let after =
    list.drop_while(names(kind), fn(name) { name != current })
    |> list.drop(1)
    |> list.first
  case reached(kind, new) |> list.reverse, list.contains(names(kind), current) {
    [], _ -> Error(UnknownStatus)
    _, False -> Error(CurrentNotValid(current))
    [status, ..] as statuses, True ->
      case after == Ok(new), rule_faults(list.reverse(statuses), text) {
        False, _ -> Error(NotNext(current, after))
        True, [] ->
          Ok(Move(
            from: current,
            to: new,
            is_last: last(kind) == Ok(new),
            entered: status.entered(),
          ))
        True, faults -> Error(HasFaults(faults))
      }
  }
}

/// The first status of the kind.
pub fn first(kind: Kind) -> Result(String, Nil) {
  names(kind) |> list.first
}

/// The last status of the kind.
pub fn last(kind: Kind) -> Result(String, Nil) {
  names(kind) |> list.last
}

/// The statuses after this one, in order, or an error when the kind does not
/// have it.
pub fn after(kind: Kind, status: String) -> Result(List(String), Nil) {
  case list.drop_while(names(kind), fn(name) { name != status }) {
    [] -> Error(Nil)
    [_, ..later] -> Ok(later)
  }
}

/// The faults that the text would have with this status.
pub fn faults_at(kind: Kind, text: String, status: String) -> List(String) {
  faults(kind, document.with_first_field(text, "Status", status))
}

/// The names of the statuses, in order.
pub fn names(kind: Kind) -> List(String) {
  list.map(kind.statuses, fn(status) { status.name })
}

fn rule_faults(statuses: List(Status), text: String) -> List(String) {
  apply(list.flat_map(statuses, fn(status) { status.rules }), text)
}

/// The notes for a document that has no fault.
pub fn notes(kind: Kind, text: String) -> List(String) {
  reached(kind, document.field(text, "Status"))
  |> list.flat_map(fn(status) { status.notes })
  |> apply(text)
}

/// The step of a document with this status, or why there is none.
pub fn step(
  kind: Kind,
  status: String,
  name: String,
  waits: Bool,
) -> Result(List(String), String) {
  list.find(kind.statuses, fn(found) { found.name == status })
  |> result.map(fn(found) { found.step(name, waits) })
  |> result.replace_error("The status is not valid. " <> use_one_of(kind))
}

fn use_one_of(kind: Kind) -> String {
  "Use one of: " <> string.join(names(kind), " ") <> "."
}

/// The statuses up to this one, or none when the kind does not have it.
fn reached(kind: Kind, name: String) -> List(Status) {
  let #(before, after) =
    list.split_while(kind.statuses, fn(status) { status.name != name })
  case after {
    [] -> []
    [status, ..] -> list.append(before, [status])
  }
}

fn apply(rules: List(Rule), text: String) -> List(String) {
  list.flat_map(rules, fn(rule) { rule(text) })
}
