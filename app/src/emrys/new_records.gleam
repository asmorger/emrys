//// The stack-level records that a change adds: an architect must review.

import emrys/feature_work
import emrys/files.{type Files}
import emrys/git
import emrys/paths
import emrys/record
import emrys/settings
import gleam/list
import gleam/result
import gleam/string

/// The records that are not in this git revision, and the ones that git does
/// not have, in the order of their paths. An error is what git said when it
/// did not give them.
pub fn added(files: Files, since: String) -> Result(List(String), String) {
  let paths = paths.read(files)
  list.map(feature_work.stack_levels(settings.read(files)), fn(level) {
    record.folder(paths) <> "/" <> level
  })
  |> added_in(files, since, _)
}

/// The records of the areas that are not in this git revision, and the ones
/// that git does not have, in the order of their paths (engine record 0027).
pub fn added_to_areas(
  files: Files,
  since: String,
) -> Result(List(String), String) {
  added_in(files, since, [record.folder(paths.read(files)) <> "/areas"])
}

fn added_in(
  files: Files,
  since: String,
  folders: List(String),
) -> Result(List(String), String) {
  use paths <- result.map(git.added_paths(
    files,
    since,
    folders,
    record.folder(paths.read(files)) <> "/",
  ))
  list.unique(paths) |> list.sort(string.compare)
}

/// The fault when git does not give the new records, with what git said.
pub fn not_given(said: String, end: String) -> String {
  "git did not give the records that this change adds."
  <> end
  <> files.said(said)
}

/// The folder of the architecture model: model_folder in the settings. An empty
/// model_folder is the same as none.
pub fn model_folder(files: Files) -> String {
  case
    settings.read(files)
    |> settings.model_folder
  {
    Ok(folder) if folder != "" -> folder
    // With no setting, the model is in the folder of the documents (engine
    // record 0046).
    _ -> paths.docs(paths.read(files), "architecture")
  }
}

/// The files of the model that differ from this git revision (added, edited
/// or deleted), and the ones that git does not have, in the order of their
/// paths.
pub fn model_changes(files: Files, since: String) -> List(String) {
  let folder = model_folder(files)
  git.changed_paths(files, since, [folder], folder <> "/")
  |> list.unique
  |> list.sort(string.compare)
}
