//// The check of one record of reasons.

import emrys/document
import emrys/feature_map
import gleam/int
import gleam/list
import gleam/result
import gleam/string

pub const folder = "docs/records"

/// The status of a record (engine record 0028). A superseded record names
/// the record that replaces it.
pub type RecordStatus {
  Proposed
  Accepted
  Superseded(by: String)
}

/// Why the line "Status" of a record is no status.
pub type StatusProblem {
  /// A text that is not proposed, accepted or superseded.
  NotAStatus(text: String)
  /// "superseded", with no line "Superseded by:".
  NoSuccessor
}

/// The status of the text of a record.
pub fn status(text: String) -> Result(RecordStatus, StatusProblem) {
  case document.field(text, "Status") {
    "proposed" -> Ok(Proposed)
    "accepted" -> Ok(Accepted)
    "superseded" ->
      case document.field(text, "Superseded by") {
        "" -> Error(NoSuccessor)
        by -> Ok(Superseded(by))
      }
    other -> Error(NotAStatus(other))
  }
}

/// The record is true now: it is not superseded, even with no successor.
pub fn in_force(text: String) -> Bool {
  case status(text) {
    Ok(Superseded(_)) | Error(NoSuccessor) -> False
    Ok(Proposed) | Ok(Accepted) | Error(NotAStatus(_)) -> True
  }
}

/// The record waits for a person to accept it.
pub fn is_proposed(text: String) -> Bool {
  status(text) == Ok(Proposed)
}

/// The number of a record: the text of its file name before the first "-",
/// read as a whole number. `emrys record new` and the check read it here.
pub fn number(path: String) -> Result(Int, Nil) {
  let name = case string.split(path, "/") |> list.last {
    Ok(name) -> name
    Error(Nil) -> path
  }
  string.split_once(name, "-")
  |> result.try(fn(parts) { int.parse(parts.0) })
}

/// A number of a record in its form of four digits.
pub fn four_digits(number: Int) -> String {
  int.to_string(number) |> string.pad_start(to: 4, with: "0")
}

/// A fault of one record (engine record 0028). `describe_fault` gives its
/// words.
pub type RecordFault {
  /// The line "Status" is no status of a record.
  StatusNotAllowed(text: String)
  /// Superseded, but "Superseded by:" names no record that exists.
  NoSuccessorRecord
  NoDecision
  NoReason
  /// The folder of "features" is not a feature id of the map.
  NotAFeatureFolder(id: String)
  /// The folder of "areas" is not an area id of the map.
  NotAnAreaFolder(id: String)
  /// Other records of the folder have the number of this one.
  NumberUsedTwice(number: Int, others: List(String), next: Int)
}

/// The words of a fault of the record of this path.
pub fn describe_fault(path: String, fault: RecordFault) -> String {
  path
  <> ": "
  <> case fault {
    StatusNotAllowed(text) ->
      "Status is \"" <> text <> "\". Use proposed, accepted, or superseded."
    NoSuccessorRecord ->
      "The status is superseded, but \"Superseded by:\" does not give a record that exists."
    NoDecision -> "\"## Decision or non-goal\" is empty."
    NoReason ->
      "\"## Reason\" is empty. A record without a reason has no value."
    NotAFeatureFolder(id) ->
      "The folder \""
      <> id
      <> "\" is not a feature id in "
      <> feature_map.path
      <> "."
    NotAnAreaFolder(id) ->
      "The folder \""
      <> id
      <> "\" is not an area id in "
      <> feature_map.path
      <> "."
    NumberUsedTwice(own, others, next) ->
      "The number "
      <> four_digits(own)
      <> " is also used by "
      <> and_list(others)
      <> ". Give one of them the next number of the folder, "
      <> four_digits(next)
      <> ", and change each link to it."
  }
}

/// The fault of a record whose number another record of its folder has.
/// "folder" is each record of the folder of the path.
pub fn number_faults(path: String, folder: List(String)) -> List(String) {
  number_fault(path, folder) |> list.map(describe_fault(path, _))
}

fn number_fault(path: String, folder: List(String)) -> List(RecordFault) {
  case number(path) {
    Error(Nil) -> []
    Ok(own) -> {
      let others =
        list.filter(folder, fn(other) {
          other != path && number(other) == Ok(own)
        })
      let next =
        list.filter_map(folder, number)
        |> list.fold(0, int.max)
        |> int.add(1)
      case others {
        [] -> []
        _ -> [NumberUsedTwice(own, others, next)]
      }
    }
  }
}

/// "a, b and c".
fn and_list(words: List(String)) -> String {
  case list.reverse(words) {
    [] -> ""
    [one] -> one
    [last, ..before] ->
      string.join(list.reverse(before), ", ") <> " and " <> last
  }
}

/// Each fault of the record, with its path. "exists" says if a file exists,
/// and "ids" are the features of the map.
pub fn faults(
  path: String,
  text: String,
  exists: fn(String) -> Bool,
  ids: List(String),
) -> List(String) {
  record_faults(path, text, exists, ids) |> list.map(describe_fault(path, _))
}

/// Each fault of the record, as values.
pub fn record_faults(
  path: String,
  text: String,
  exists: fn(String) -> Bool,
  ids: List(String),
) -> List(RecordFault) {
  list.flatten([
    status_faults(text, exists),
    empty_fault(text, "Decision or non-goal", NoDecision),
    empty_fault(text, "Reason", NoReason),
    folder_faults(path, ids),
  ])
}

fn status_faults(
  text: String,
  exists: fn(String) -> Bool,
) -> List(RecordFault) {
  case status(text) {
    Ok(Proposed) | Ok(Accepted) -> []
    Ok(Superseded(by)) ->
      case exists(by) {
        True -> []
        False -> [NoSuccessorRecord]
      }
    Error(NoSuccessor) -> [NoSuccessorRecord]
    Error(NotAStatus(other)) -> [StatusNotAllowed(other)]
  }
}

fn empty_fault(
  text: String,
  heading: String,
  fault: RecordFault,
) -> List(RecordFault) {
  case document.section(text, heading) |> document.written {
    [] -> [fault]
    _ -> []
  }
}

/// The fault of a record in a folder of "areas" that is not an area of the
/// map (engine record 0027).
pub fn area_folder_faults(
  path: String,
  area_ids: List(String),
) -> List(String) {
  case string.split(path, "/") {
    ["docs", "records", "areas", id, ..] ->
      case list.contains(area_ids, id) {
        True -> []
        False -> [describe_fault(path, NotAnAreaFolder(id))]
      }
    _ -> []
  }
}

fn folder_faults(path: String, ids: List(String)) -> List(RecordFault) {
  case string.split(path, "/") {
    ["docs", "records", "features", id, ..] ->
      case list.contains(ids, id) {
        True -> []
        False -> [NotAFeatureFolder(id)]
      }
    _ -> []
  }
}
