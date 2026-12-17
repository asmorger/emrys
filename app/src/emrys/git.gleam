//// The questions and the actions of git that emrys has, each by its intent,
//// on the one function `files.git` (engine records 0010 and 0028). The words
//// of git are written here, and only here. An error is what git said.

import emrys/document
import emrys/files.{type Files}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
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

/// Commit each changed file of the root, but not these paths: they stay as
/// they are, staged or not. With no such path, git gets the words of
/// `commit_all`.
pub fn commit_without(
  files: Files,
  message: String,
  out: List(String),
) -> Result(Nil, String) {
  case out {
    [] -> commit_all(files, message)
    _ -> {
      let paths = [".", ..list.map(out, fn(path) { ":(exclude)" <> path })]
      use _ <- result.try(act(files, ["add", "-A", "--", ..paths]))
      act(files, ["commit", "-q", "-m", message, "--", ..paths])
    }
  }
}

/// Make a commit with this message that changes no file.
pub fn commit_nothing(files: Files, message: String) -> Result(Nil, String) {
  act(files, ["commit", "-q", "--allow-empty", "-m", message])
}

/// The whole message of the last commit, or "" when git gives none.
pub fn last_message(files: Files) -> String {
  files.git(["log", "-1", "--format=%B"]) |> result.unwrap("")
}

/// Stage the text of one path as it is now.
pub fn stage(files: Files, path: String) -> Result(Nil, String) {
  act(files, ["add", "--", path])
}

/// The number of commits of the current place that a branch does not have.
pub fn commits_not_in(files: Files, branch: String) -> Result(Int, String) {
  use text <- result.try(files.git(["rev-list", "--count", branch <> "..HEAD"]))
  int.parse(string.trim(text)) |> result.replace_error(text)
}

/// The number of commits of a branch that the current place does not have.
/// An error when git gives no number: 0 would mean that there is none.
pub fn commits_behind(files: Files, branch: String) -> Result(Int, String) {
  use text <- result.try(files.git(["rev-list", "--count", "HEAD.." <> branch]))
  int.parse(string.trim(text)) |> result.replace_error(text)
}

/// The files where a merge of these two branches collides, with no change
/// of a folder. None when they merge, and none when git gives an answer
/// that has no form of a collision: an older git does not know this form.
pub fn collision(files: Files, into: String, branch: String) -> List(String) {
  case files.git(["merge-tree", "--write-tree", "--name-only", into, branch]) {
    Ok(_) -> []
    Error(text) -> collision_files(text)
  }
}

/// The files of a collision, from what `git merge-tree` printed: the id of
/// a tree, then one line for each file, then an empty line and messages.
pub fn collision_files(text: String) -> List(String) {
  case string.replace(text, "\r\n", "\n") |> string.split("\n") {
    [tree, ..rest] ->
      case is_id(tree) {
        True -> list.take_while(rest, fn(line) { line != "" })
        False -> []
      }
    [] -> []
  }
}

fn is_id(text: String) -> Bool {
  string.length(text) >= 40
  && string.to_graphemes(text)
  |> list.all(string.contains("0123456789abcdef", _))
}

/// The paths that differ from a revision, from the root. An error when git
/// does not give them: an empty list would mean that no path differs.
pub fn paths_not_as(
  files: Files,
  revision: String,
) -> Result(List(String), String) {
  use text <- result.map(
    files.git([
      "-c", "core.quotepath=off", "diff", "--name-only", "--relative", revision,
    ]),
  )
  document.lines(text) |> list.filter(fn(line) { line != "" })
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

/// Merge a branch into the branch of another worktree, in that worktree,
/// always with a merge commit.
pub fn merge_in(
  files: Files,
  worktree: String,
  branch: String,
  message: String,
) -> Result(Nil, String) {
  act(files, ["-C", worktree, "merge", "-q", "--no-ff", branch, "-m", message])
}

/// The folder of the worktree that holds this branch, when one does. git
/// checks a branch out in one worktree only.
pub fn worktree_of(files: Files, branch: String) -> Option(String) {
  files.git(["worktree", "list", "--porcelain"])
  |> result.unwrap("")
  |> worktrees
  |> list.find(fn(each) { each.branch == Some(branch) })
  |> result.map(fn(each) { each.folder })
  |> option.from_result
}

/// The worktrees of the repository. The first one is the first folder of
/// the repository.
pub fn worktree_list(files: Files) -> List(Worktree) {
  files.git(["worktree", "list", "--porcelain"])
  |> result.unwrap("")
  |> worktrees
}

/// The branches that main has in full: each commit of the branch is a
/// commit of main. A new branch with no commit of its own is one of them.
pub fn merged_into_main(files: Files) -> List(String) {
  files.git(["branch", "--merged", "main", "--format=%(refname:short)"])
  |> result.unwrap("")
  |> document.lines
  |> list.map(string.trim)
  |> list.filter(fn(name) { name != "" })
}

/// Delete a branch, also when the current branch does not have its commits:
/// the caller asked first that main has them.
pub fn delete_branch(files: Files, name: String) -> Result(Nil, String) {
  files.git(["branch", "-D", name]) |> result.replace(Nil)
}

/// A worktree of the repository: its folder, and its branch when it is on
/// one.
pub type Worktree {
  Worktree(folder: String, branch: Option(String))
}

/// The worktrees in the answer of git to "worktree list --porcelain": for
/// each one a line "worktree <folder>", and a line "branch refs/heads/<name>"
/// when it is on a branch. An empty line ends a worktree.
pub fn worktrees(text: String) -> List(Worktree) {
  document.lines(text)
  |> list.fold([], fn(found, line) {
    case line, found {
      "worktree " <> folder, _ -> [Worktree(folder, None), ..found]
      "branch refs/heads/" <> name, [Worktree(folder, None), ..rest] -> [
        Worktree(folder, Some(name)),
        ..rest
      ]
      _, _ -> found
    }
  })
  |> list.reverse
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
/// warning of git is not a path. An error when git does not give them.
pub fn added_paths(
  files: Files,
  since: String,
  folders: List(String),
  prefix: String,
) -> Result(List(String), String) {
  use added <- result.try(paths(
    files,
    ["diff", "--name-only", "--relative", "--diff-filter=A", since],
    folders,
    prefix,
  ))
  use others <- result.map(paths(
    files,
    ["ls-files", "--others", "--exclude-standard"],
    folders,
    prefix,
  ))
  list.append(added, others)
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
    paths(files, ["diff", "--name-only", "--relative", since], folders, prefix)
      |> result.unwrap([]),
    paths(
      files,
      ["ls-files", "--others", "--exclude-standard"],
      folders,
      prefix,
    )
      |> result.unwrap([]),
  )
}

/// A file that differs between two commits.
pub type Change {
  /// The file is new, or its text changed.
  Edited(path: String)
  Deleted(path: String)
}

/// The path of a changed file.
pub fn changed_path(change: Change) -> String {
  change.path
}

/// The full id of the last commit that changed a path of the root, or none:
/// no git, or no commit of the path.
pub fn last_commit_of(files: Files, path: String) -> Result(String, Nil) {
  case files.git(["log", "-1", "--format=%H", "--", path]) {
    Ok(text) ->
      case string.trim(text) {
        "" -> Error(Nil)
        id -> Ok(id)
      }
    Error(_) -> Error(Nil)
  }
}

/// The files of the root that differ between a commit and the last commit,
/// in the order of git. A renamed file is a deleted one and a new one.
pub fn changes_since(files: Files, commit: String) -> List(Change) {
  files.git([
    "-c", "core.quotepath=off", "diff", "--no-renames", "--name-status",
    "--relative", commit, "HEAD",
  ])
  |> result.unwrap("")
  |> changes
}

/// The changes in the lines of git: a mark, a tab and a path in each.
pub fn changes(text: String) -> List(Change) {
  text
  |> string.replace("\r\n", "\n")
  |> string.split("\n")
  |> list.filter_map(fn(line) {
    case string.split_once(line, "\t") {
      Ok(#(_, "")) | Error(Nil) -> Error(Nil)
      Ok(#("D", path)) -> Ok(Deleted(path))
      Ok(#(_, path)) -> Ok(Edited(path))
    }
  })
}

/// The full id of the commit of a revision, if git has that commit. "HEAD"
/// gives the last commit.
pub fn commit_of(files: Files, revision: String) -> Result(String, Nil) {
  case files.git(["rev-parse", "--verify", "-q", revision <> "^{commit}"]) {
    Ok(text) ->
      case string.trim(text) {
        "" -> Error(Nil)
        id -> Ok(id)
      }
    Error(_) -> Error(Nil)
  }
}

/// The text of a path of the root as it was at a revision.
pub fn file_at(
  files: Files,
  revision: String,
  path: String,
) -> Result(String, Nil) {
  files.git(["show", revision <> ":./" <> path]) |> result.replace_error(Nil)
}

/// The paths of the files of a folder of the root, as a revision has them.
/// None for a folder that the revision does not have.
pub fn files_at(
  files: Files,
  revision: String,
  folder: String,
) -> List(String) {
  files.git(["ls-tree", "--name-only", revision, "./" <> folder <> "/"])
  |> result.unwrap("")
  |> document.lines
  |> list.filter(fn(line) { line != "" })
}

/// The paths of a folder of the root that a commit deleted, each with the
/// commit, newest first: since a revision, or in the whole history.
pub fn deleted(
  files: Files,
  since: Option(String),
  folder: String,
) -> List(#(String, String)) {
  let range = case since {
    Some(revision) -> revision <> "..HEAD"
    None -> "HEAD"
  }
  files.git([
    "-c", "core.quotepath=off", "log", "--diff-filter=D", "--name-only",
    "--relative", "--format=commit %H", range, "--", folder,
  ])
  |> result.unwrap("")
  |> document.lines
  |> list.fold(#("", []), fn(state, line) {
    let #(commit, found) = state
    case line {
      "commit " <> id -> #(string.trim(id), found)
      _ ->
        case string.starts_with(line, folder <> "/") && commit != "" {
          True -> #(commit, [#(commit, line), ..found])
          False -> state
        }
    }
  })
  |> fn(state) { list.reverse(state.1) }
}

/// The remote of a branch, from the config of git, or none (engine record
/// 0036).
pub fn remote_of(files: Files, branch: String) -> Option(String) {
  case files.git(["config", "--get", "branch." <> branch <> ".remote"]) {
    Ok(text) ->
      case string.trim(text) {
        "" -> None
        remote -> Some(remote)
      }
    Error(_) -> None
  }
}

/// Push one branch to a remote, with no force.
pub fn push(
  files: Files,
  remote: String,
  branch: String,
) -> Result(Nil, String) {
  act(files, ["push", "-q", remote, branch])
}

/// Fetch the branches of a remote.
pub fn fetch(files: Files, remote: String) -> Result(Nil, String) {
  act(files, ["fetch", "-q", remote])
}

/// The names of the branches in a folder, such as "plan".
pub fn branches_in(files: Files, folder: String) -> List(String) {
  files.git([
    "for-each-ref",
    "--format=%(refname:short)",
    "refs/heads/" <> folder,
  ])
  |> result.unwrap("")
  |> document.lines
  |> list.filter(string.starts_with(_, folder <> "/"))
}

fn paths(
  files: Files,
  words: List(String),
  folders: List(String),
  prefix: String,
) -> Result(List(String), String) {
  use text <- result.map(
    files.git(
      list.flatten([["-c", "core.quotepath=off"], words, ["--"], folders]),
    ),
  )
  document.lines(text) |> list.filter(string.starts_with(_, prefix))
}

fn succeeds(files: Files, words: List(String)) -> Bool {
  result.is_ok(files.git(words))
}

fn act(files: Files, words: List(String)) -> Result(Nil, String) {
  files.git(words) |> result.replace(Nil)
}
