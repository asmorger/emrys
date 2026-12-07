//// The change of the status of a brief to the next one.

import emrys/checks
import emrys/feature_map
import emrys/feature_work
import emrys/files.{type Files}
import emrys/kind.{type Kind}
import emrys/settings
import gleam/list
import gleam/result
import gleam/string

/// A brief that a person can write, the move that the kind allowed, and what
/// they read then.
pub type Change {
  Change(path: String, text: String, lines: List(String), move: kind.Move)
}

/// The change, or the lines that stop it.
pub fn change(
  files: Files,
  name: String,
  new: String,
) -> Result(Change, List(String)) {
  let path = checks.brief_path(name)
  use text <- result.try(
    files.read(path) |> result.replace_error([path <> " does not exist."]),
  )
  of_text(files, path, text, new)
}

/// The change of this text of the brief, which may not be written yet.
pub fn of_text(
  files: Files,
  path: String,
  text: String,
  new: String,
) -> Result(Change, List(String)) {
  use work <- result.try(kind_of(files))
  case kind.move(work, text, new) {
    Ok(move) ->
      Ok(Change(
        path:,
        text: kind.written(move, text),
        lines: [
          path <> ": " <> kind.from(move) <> " -> " <> kind.to(move),
          ..kind.entered(move)
        ],
        move:,
      ))
    Error(stop) -> Error(explain(stop, work, path, new))
  }
}

fn explain(
  stop: kind.Stop,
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
        Ok(next) -> "\", so the next status is \"" <> next <> "\"."
        Error(Nil) -> "\", and it is the last one."
      },
    ]
    kind.HasFaults(faults) -> [
      path <> " cannot become \"" <> new <> "\":",
      ..list.map(faults, fn(fault) { "      - " <> fault })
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
