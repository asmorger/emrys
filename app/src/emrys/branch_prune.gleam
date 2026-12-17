//// `emrys branch prune`, and the same act at the landing of an
//// implementation: delete the branches of closed briefs that main has in
//// full. A folder of a worktree is never changed.

import emrys/files.{type Files}
import emrys/git.{type Worktree}
import emrys/paths
import emrys/report.{type Said, Done, Failed, Noted, Warned}
import emrys/settings
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// What emrys does with a branch of a closed brief that main has in full.
pub type Fate {
  Delete(branch: String)
  /// A worktree that is not the first folder of the repository is on it.
  HeldByWorktree(branch: String, folder: String)
  /// The first folder of the repository is on it.
  HeldByFirstFolder(branch: String, folder: String)
}

/// The side of a branch of a brief. The planning comes first.
type Side {
  Planning
  Implementation
}

/// The planning comes before the implementation.
fn place(side: Side) -> String {
  case side {
    Planning -> "1"
    Implementation -> "2"
  }
}

/// The decision, from the branches that main has in full, the prefix of the
/// branches of the settings, if a brief is closed, and the worktrees: one
/// fate for each branch of a closed brief, by brief, the planning first.
pub fn fates(
  merged: List(String),
  prefix: Option(String),
  is_closed: fn(String) -> Bool,
  worktrees: List(Worktree),
) -> List(Fate) {
  let first = case worktrees {
    [worktree, ..] -> Some(worktree.folder)
    [] -> None
  }
  merged
  |> list.filter_map(fn(branch) {
    of_brief(branch, prefix)
    |> result.map(fn(found) { #(found.0, found.1, branch) })
  })
  |> list.filter(fn(found) { is_closed(found.0) })
  // A line end is in no name of a branch, so the briefs stay apart.
  |> list.sort(fn(a, b) {
    string.compare(a.0 <> "\n" <> place(a.1), b.0 <> "\n" <> place(b.1))
  })
  |> list.map(fn(found) {
    let branch = found.2
    case list.find(worktrees, fn(each) { each.branch == Some(branch) }) {
      Error(Nil) -> Delete(branch)
      Ok(holder) ->
        case Some(holder.folder) == first {
          True -> HeldByFirstFolder(branch, holder.folder)
          False -> HeldByWorktree(branch, holder.folder)
        }
    }
  })
}

/// The name of the brief of a branch of emrys, and its side: "plan/<name>"
/// or "impl/<name>", after the prefix of the settings when there is one. A
/// branch with another name is not of emrys.
fn of_brief(
  branch: String,
  prefix: Option(String),
) -> Result(#(String, Side), Nil) {
  let name = case prefix {
    None -> Ok(branch)
    Some(folder) ->
      case string.starts_with(branch, folder <> "/") {
        True -> Ok(string.drop_start(branch, string.length(folder) + 1))
        False -> Error(Nil)
      }
  }
  case name {
    Ok("plan/" <> name) if name != "" -> Ok(#(name, Planning))
    Ok("impl/" <> name) if name != "" -> Ok(#(name, Implementation))
    _ -> Error(Nil)
  }
}

/// The name of the brief of a branch of emrys, or an error for a branch with
/// another name.
pub fn brief_of(branch: String, prefix: Option(String)) -> Result(String, Nil) {
  of_brief(branch, prefix) |> result.map(fn(found) { found.0 })
}

/// The command: each branch of a closed brief that main has in full.
pub fn run(files: Files) -> Result(List(Said), List(Said)) {
  case git.is_repository(files) {
    False -> Error([Failed("This folder is not a git repository.")])
    True -> {
      let briefs = paths.docs(paths.read(files), "briefs")
      let lines =
        fates(
          git.merged_into_main(files),
          settings.branch_prefix(settings.read(files)),
          fn(name) {
            !git.has_path(files, "main", briefs <> "/" <> name <> ".md")
          },
          git.worktree_list(files),
        )
        |> act(files, _, "")
      Ok(case lines {
        [] -> [Done("No branch of a closed brief remains.")]
        _ -> lines
      })
    }
  }
}

/// The landing of an implementation: the two branches of its brief, which is
/// closed. A deletion that git refuses is a warning: the merge is done.
pub fn after_landing(files: Files, branches: List(String)) -> List(Said) {
  fates(
    git.merged_into_main(files) |> list.filter(list.contains(branches, _)),
    settings.branch_prefix(settings.read(files)),
    fn(_) { True },
    git.worktree_list(files),
  )
  |> act(files, _, " The implementation is merged.")
}

/// Do each fate, and say it in one line.
fn act(files: Files, fates: List(Fate), merged: String) -> List(Said) {
  list.map(fates, fn(fate) {
    case fate {
      Delete(branch) -> {
        let commit =
          git.commit_of(files, branch)
          |> result.map(string.slice(_, 0, 7))
          |> result.unwrap("no commit")
        case git.delete_branch(files, branch) {
          Ok(Nil) ->
            Done(
              "deleted "
              <> branch
              <> " (was "
              <> commit
              <> "): main has its commits",
            )
          Error(said) ->
            Warned(
              "git did not delete "
              <> branch
              <> ": "
              <> string.trim(said)
              <> "."
              <> merged
              <> " Delete the branch by hand: git branch -D "
              <> branch,
            )
        }
      }
      HeldByWorktree(branch, folder) ->
        Noted(
          "The worktree "
          <> folder
          <> " holds "
          <> branch
          <> ", so the branch stays. When that folder is not needed: git worktree remove "
          <> folder
          <> ". Then: emrys branch prune",
        )
      HeldByFirstFolder(branch, folder) ->
        Noted(
          "The folder "
          <> folder
          <> " is on "
          <> branch
          <> ", so the branch stays. In that folder: git checkout main. Then: emrys branch prune",
        )
    }
  })
}
