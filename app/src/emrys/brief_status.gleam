//// The change of the status of a brief to the next one.

import emrys/checks
import emrys/document
import emrys/feature_map
import emrys/feature_work
import emrys/files.{type Files}
import emrys/kind.{type Kind}
import emrys/settings
import gleam/list
import gleam/result
import gleam/string

/// A brief that a person can write, and what they read then.
pub type Change {
  Change(path: String, text: String, lines: List(String))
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
  use features <- result.try(
    feature_map.read(files) |> result.map_error(fn(fault) { [fault] }),
  )
  let work =
    feature_work.kind(
      list.map(features, fn(feature) { feature.id }),
      files.read(settings.path) |> result.unwrap(""),
    )
  case kind.move(work, text, new) {
    Ok(entered) ->
      Ok(
        Change(path, document.with_first_field(text, "Status", new), [
          path <> ": " <> document.field(text, "Status") <> " -> " <> new,
          ..entered
        ]),
      )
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
