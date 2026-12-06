//// The check of one record of reasons.

import emrys/document
import emrys/feature_map
import gleam/list
import gleam/string

pub const folder = "docs/records"

/// Each fault of the record, with its path. "exists" says if a file exists,
/// and "ids" are the features of the map.
pub fn faults(
  path: String,
  text: String,
  exists: fn(String) -> Bool,
  ids: List(String),
) -> List(String) {
  list.flatten([
    status_faults(text, exists),
    empty_fault(
      text,
      "Decision or non-goal",
      "\"## Decision or non-goal\" is empty.",
    ),
    empty_fault(
      text,
      "Reason",
      "\"## Reason\" is empty. A record without a reason has no value.",
    ),
    folder_faults(path, ids),
  ])
  |> list.map(fn(fault) { path <> ": " <> fault })
}

fn status_faults(text: String, exists: fn(String) -> Bool) -> List(String) {
  case document.field(text, "Status") {
    "proposed" | "accepted" -> []
    "superseded" -> {
      let by = document.field(text, "Superseded by")
      case by != "" && exists(by) {
        True -> []
        False -> [
          "The status is superseded, but \"Superseded by:\" does not give a record that exists.",
        ]
      }
    }
    other -> [
      "Status is \"" <> other <> "\". Use proposed, accepted, or superseded.",
    ]
  }
}

fn empty_fault(text: String, heading: String, fault: String) -> List(String) {
  case document.section(text, heading) |> document.written {
    [] -> [fault]
    _ -> []
  }
}

fn folder_faults(path: String, ids: List(String)) -> List(String) {
  case string.split(path, "/") {
    ["docs", "records", "features", id, ..] ->
      case list.contains(ids, id) {
        True -> []
        False -> [
          "The folder \""
          <> id
          <> "\" is not a feature id in "
          <> feature_map.path
          <> ".",
        ]
      }
    _ -> []
  }
}
