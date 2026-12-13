//// The change of the status of a brief to the next one.

import emrys/brief.{type Brief}
import emrys/checks
import emrys/feature_map
import emrys/feature_work.{type Kind}
import emrys/files.{type Files}
import emrys/kind
import emrys/settings
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string

/// A brief that a person can write, with the move that the kind allowed.
pub type Change {
  Change(brief: Brief, move: kind.Move)
}

/// The line of the move: "<path>: <from> -> <to>".
pub fn moved(change: Change) -> String {
  brief.path(change.brief)
  <> ": "
  <> kind.from(change.move)
  <> " -> "
  <> kind.to(change.move)
}

/// What a person reads after the change: the move, then what the new status
/// says.
pub fn lines(change: Change) -> List(String) {
  [moved(change), ..kind.entered(change.move)]
}

/// The change, or the lines that stop it.
pub fn change(
  files: Files,
  name: String,
  new: String,
) -> Result(Change, List(String)) {
  let path = checks.brief_path(name)
  use found <- result.try(
    brief.read(files, path)
    |> result.replace_error([path <> " does not exist."]),
  )
  of_brief(files, found, new)
}

/// The change of this brief, which may not be written yet.
pub fn of_brief(
  files: Files,
  found: Brief,
  new: String,
) -> Result(Change, List(String)) {
  use work <- result.try(kind_of(files))
  let path = brief.path(found)
  case kind.move(work, found, new) {
    Ok(move) -> Ok(Change(brief: kind.written(move, found), move:))
    Error(stop) -> Error(explain(stop, work, path, new))
  }
}

fn explain(
  stop: kind.Stop(feature_work.Fault),
  work: Kind,
  path: String,
  new: String,
) -> List(String) {
  case stop {
    kind.UnknownStatus -> [
      "\""
      <> new
      <> "\" is not a status. Use one of: "
      <> string.join(kind.names(work), " ")
      <> ". To end a brief, use \"emrys brief close\". To drop a brief, delete the file and give the reason in the commit message.",
    ]
    kind.CurrentNotValid(current) -> [
      "The current status \""
      <> current
      <> "\" is not valid. Correct the Status line by hand.",
    ]
    kind.NotNext(current, next) -> [
      "A brief moves one step at a time. The status is \""
      <> current
      <> case next {
        Some(next) -> "\", so the next status is \"" <> next <> "\"."
        None -> "\", and it is the last one."
      },
    ]
    kind.HasFaults(faults) -> [
      path <> " cannot become \"" <> new <> "\":",
      ..list.map(faults, fn(fault) {
        "      - " <> feature_work.describe_fault(fault)
      })
    ]
  }
}

/// The kind of work of a brief, for the features of the map and the settings.
pub fn kind_of(files: Files) -> Result(Kind, List(String)) {
  use features <- result.try(
    feature_map.read(files) |> result.map_error(fn(fault) { [fault] }),
  )
  Ok(feature_work.kind(
    list.map(features, fn(feature) { feature.id }),
    settings.read(files),
  ))
}
