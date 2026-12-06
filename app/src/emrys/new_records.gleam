//// The stack-level records that a change adds: an architect must review.

import emrys/document
import emrys/feature_work
import emrys/files.{type Files}
import emrys/record
import emrys/settings
import gleam/list
import gleam/result
import gleam/string

/// The records that are not in this git revision, and the ones that git does
/// not have, in the order of their paths.
pub fn added(files: Files, since: String) -> List(String) {
  let folders =
    list.map(
      feature_work.stack_levels(files.read(settings.path) |> result.unwrap("")),
      fn(level) { record.folder <> "/" <> level },
    )
  let git = fn(words) {
    files.git(
      list.flatten([["-c", "core.quotepath=off"], words, ["--"], folders]),
    )
    |> result.unwrap("")
    |> document.lines
    // A warning of git is not a path.
    |> list.filter(string.starts_with(_, record.folder <> "/"))
  }
  list.append(
    git(["diff", "--name-only", "--relative", "--diff-filter=A", since]),
    git(["ls-files", "--others", "--exclude-standard"]),
  )
  |> list.unique
  |> list.sort(string.compare)
}

/// The folder of the architecture model: MODEL_DIR in the settings. An empty
/// MODEL_DIR is the same as none.
pub fn model_folder(files: Files) -> String {
  case
    files.read(settings.path)
    |> result.unwrap("")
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
  let git = fn(words) {
    files.git(
      list.flatten([["-c", "core.quotepath=off"], words, ["--", folder]]),
    )
    |> result.unwrap("")
    |> document.lines
    // A warning of git is not a path.
    |> list.filter(string.starts_with(_, folder <> "/"))
  }
  list.append(
    git(["diff", "--name-only", "--relative", since]),
    git(["ls-files", "--others", "--exclude-standard"]),
  )
  |> list.unique
  |> list.sort(string.compare)
}
