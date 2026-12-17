//// The briefs that other worktrees of the repository hold: a worktree that
//// is on the planning branch or the implementation branch of a brief. emrys
//// reads the commits of that branch, and not the files of that folder.

import emrys/branch_prune
import emrys/brief.{type FeatureRef}
import emrys/checks
import emrys/files.{type Files}
import emrys/git.{type Worktree}
import emrys/settings
import gleam/list
import gleam/option.{type Option, Some}
import gleam/result

/// Another worktree, on a branch of the brief of this name.
pub type Held {
  Held(folder: String, branch: String, name: String)
}

/// The decision, from the worktrees, the branch of this folder and the prefix
/// of the branches of the settings. This folder is known by its branch: git
/// gives a branch to one worktree only.
pub fn held(
  worktrees: List(Worktree),
  here: String,
  prefix: Option(String),
) -> List(Held) {
  list.filter_map(worktrees, fn(worktree) {
    case worktree.branch {
      Some(branch) if branch != here ->
        branch_prune.brief_of(branch, prefix)
        |> result.map(Held(worktree.folder, branch, _))
      _ -> Error(Nil)
    }
  })
}

/// The briefs that other worktrees hold. With no git, or with one folder,
/// none, and git is not asked for the branch of this folder.
pub fn read(files: Files) -> List(Held) {
  case git.worktree_list(files) {
    [] | [_] -> []
    worktrees ->
      held(
        worktrees,
        git.current_branch(files),
        settings.branch_prefix(settings.read(files)),
      )
  }
}

/// The worktree that holds a branch of this brief, or none.
pub fn of(all: List(Held), name: String) -> Result(Held, Nil) {
  list.find(all, fn(each) { each.name == name })
}

/// The text of the brief, as the branch of the worktree has it in a commit.
pub fn brief_text(files: Files, held: Held) -> Result(String, Nil) {
  git.file_at(files, held.branch, checks.brief_path(files, held.name))
}

/// The feature of the brief of a worktree, from the commits of its branch.
pub fn feature_of(files: Files, held: Held) -> FeatureRef {
  brief_text(files, held)
  |> result.map(brief.feature_of_text)
  |> result.unwrap(brief.NoFeature)
}

/// The words "<folder>, on <branch>".
pub fn place(held: Held) -> String {
  held.folder <> ", on " <> held.branch
}
