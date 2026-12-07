//// The questions and the actions of git that emrys has, each by its intent,
//// on the one function `files.git` (engine records 0010 and 0028). The words
//// of git are written here, and only here. An error is what git said.

import emrys/document
import emrys/files.{type Files}
import gleam/list
import gleam/result
import gleam/string

/// git is on the PATH.
pub fn is_installed(files: Files) -> Bool {
  succeeds(files, ["--version"])
}

/// The folder is in a git repository.
pub fn is_repository(files: Files) -> Bool {
  succeeds(files, ["rev-parse", "--is-inside-work-tree"])
}

/// A branch with this name exists.
pub fn branch_exists(files: Files, name: String) -> Bool {
  succeeds(files, ["rev-parse", "--verify", "-q", name])
}

/// The name of the current branch, or "" with none.
pub fn current_branch(files: Files) -> String {
  files.git(["rev-parse", "--abbrev-ref", "HEAD"])
  |> result.unwrap("")
  |> string.trim
}

/// No change in the root is waiting to be committed. git starts in the root,
/// so the path "." is the root; a change outside it is not asked. A warning of
/// git is not a change: a change has two signs and a space.
pub fn is_clean(files: Files) -> Bool {
  case files.git(["status", "--porcelain", "--", "."]) {
    Error(_) -> False
    Ok(text) ->
      document.lines(text)
      |> list.all(fn(line) { string.slice(line, 2, 1) != " " })
  }
}

/// The branch has this path.
pub fn has_path(files: Files, branch: String, path: String) -> Bool {
  succeeds(files, ["cat-file", "-e", branch <> ":./" <> path])
}

/// Create a branch from the current one, and switch to it.
pub fn create_branch(files: Files, name: String) -> Result(Nil, String) {
  act(files, ["checkout", "-q", "-b", name])
}

/// Create a branch from another one, and switch to it.
pub fn create_branch_from(
  files: Files,
  name: String,
  from: String,
) -> Result(Nil, String) {
  act(files, ["checkout", "-q", "-b", name, from])
}

/// Switch to a branch that exists.
pub fn switch(files: Files, name: String) -> Result(Nil, String) {
  act(files, ["checkout", "-q", name])
}

/// Stage each change in the root, and commit it with this message. A change
/// outside the root stays as it is.
pub fn commit_all(files: Files, message: String) -> Result(Nil, String) {
  use _ <- result.try(act(files, ["add", "-A", "--", "."]))
  act(files, ["commit", "-q", "-m", message])
}

/// Stage the text of one path as it is now.
pub fn stage(files: Files, path: String) -> Result(Nil, String) {
  act(files, ["add", "--", path])
}

/// The number of paths that the last commit changed.
pub fn last_commit_size(files: Files) -> Int {
  files.git(["show", "--name-only", "--format=", "HEAD"])
  |> result.unwrap("")
  |> document.lines
  |> list.count(fn(line) { line != "" })
}

/// Merge a branch into the current one, always with a merge commit.
pub fn merge(
  files: Files,
  branch: String,
  message: String,
) -> Result(Nil, String) {
  act(files, ["merge", "-q", "--no-ff", branch, "-m", message])
}

/// git has this path.
pub fn is_tracked(files: Files, path: String) -> Bool {
  succeeds(files, ["ls-files", "--error-unmatch", "--", path])
}

/// git ignores this path: a file there is never committed.
pub fn is_ignored(files: Files, path: String) -> Bool {
  succeeds(files, ["check-ignore", "-q", "--", path])
}

/// Delete a path that git has, and stage the deletion, also when it has
/// changes.
pub fn remove(files: Files, path: String) -> Result(Nil, String) {
  act(files, ["rm", "-q", "-f", "--", path])
}

/// The paths in these folders that are new since this revision, and the
/// paths that git does not have yet. Only lines under the prefix count: a
/// warning of git is not a path.
pub fn added_paths(
  files: Files,
  since: String,
  folders: List(String),
  prefix: String,
) -> List(String) {
  list.append(
    paths(
      files,
      ["diff", "--name-only", "--relative", "--diff-filter=A", since],
      folders,
      prefix,
    ),
    paths(
      files,
      ["ls-files", "--others", "--exclude-standard"],
      folders,
      prefix,
    ),
  )
}

/// The paths in these folders that differ from this revision (added, edited
/// or deleted), and the paths that git does not have yet.
pub fn changed_paths(
  files: Files,
  since: String,
  folders: List(String),
  prefix: String,
) -> List(String) {
  list.append(
    paths(files, ["diff", "--name-only", "--relative", since], folders, prefix),
    paths(
      files,
      ["ls-files", "--others", "--exclude-standard"],
      folders,
      prefix,
    ),
  )
}

fn paths(
  files: Files,
  words: List(String),
  folders: List(String),
  prefix: String,
) -> List(String) {
  files.git(
    list.flatten([["-c", "core.quotepath=off"], words, ["--"], folders]),
  )
  |> result.unwrap("")
  |> document.lines
  |> list.filter(string.starts_with(_, prefix))
}

fn succeeds(files: Files, words: List(String)) -> Bool {
  result.is_ok(files.git(words))
}

fn act(files: Files, words: List(String)) -> Result(Nil, String) {
  files.git(words) |> result.replace(Nil)
}
