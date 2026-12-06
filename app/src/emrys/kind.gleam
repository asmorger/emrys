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

/// The faults of a document, for the status that it has.
pub fn faults(kind: Kind, text: String) -> List(String) {
  let status = document.field(text, "Status")
  case reached(kind, status) {
    [] -> ["Status is \"" <> status <> "\". " <> use_one_of(kind)]
    statuses -> rule_faults(statuses, text)
  }
}

/// What a person reads when the document gets this status, or why it does
/// not get it.
pub fn move(
  kind: Kind,
  text: String,
  new: String,
) -> Result(List(String), Stop) {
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
        True, [] -> Ok(status.entered())
        True, faults -> Error(HasFaults(faults))
      }
  }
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
