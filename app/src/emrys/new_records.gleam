//// The stack-level records that a change adds: an architect must review.

import emrys/feature_work
import emrys/files.{type Files}
import emrys/git
import emrys/record
import emrys/settings
import gleam/list
import gleam/string

/// The records that are not in this git revision, and the ones that git does
/// not have, in the order of their paths.
pub fn added(files: Files, since: String) -> List(String) {
  list.map(feature_work.stack_levels(settings.read(files)), fn(level) {
    record.folder <> "/" <> level
  })
  |> added_in(files, since, _)
}

/// The records of the areas that are not in this git revision, and the ones
/// that git does not have, in the order of their paths (engine record 0027).
pub fn added_to_areas(files: Files, since: String) -> List(String) {
  added_in(files, since, [record.folder <> "/areas"])
}

fn added_in(
  files: Files,
  since: String,
  folders: List(String),
) -> List(String) {
  git.added_paths(files, since, folders, record.folder <> "/")
  |> list.unique
  |> list.sort(string.compare)
}

/// The folder of the architecture model: MODEL_DIR in the settings. An empty
/// MODEL_DIR is the same as none.
pub fn model_folder(files: Files) -> String {
  case
    settings.read(files)
    |> settings.value("MODEL_DIR")
  {
    Ok(folder) if folder != "" -> folder
    _ -> "docs/architecture"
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
