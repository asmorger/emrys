//// How the core sees the files of the repository. The edge and the
//// specifications each give one.

import gleam/list
import gleam/string

pub type Files {
  Files(
    /// The text of a file, by its path from the root.
    read: fn(String) -> Result(String, Nil),
    /// The path of each file in a folder and its folders.
    list: fn(String) -> List(String),
    /// The paths that git shows as changed or new, or an error with no git.
    changed: fn() -> Result(List(String), Nil),
    /// This path is on the main branch, or there is nothing to wait for: the
    /// branch is main, or there is no git.
    on_main: fn(String) -> Bool,
    /// The date of today in UTC: "2026-12-02".
    today: fn() -> String,
    /// Make the folders of a file, and write its text.
    write: fn(String, String) -> Result(Nil, Nil),
    /// Start a program with its words, in a folder from the root ("." for the
    /// root), with no shell. What it prints, or why it gave no answer.
    run: fn(String, List(String)) -> Result(String, RunFault),
    /// Start git with these words, at the root. What it printed, or what it
    /// said when it ends with a fault (engine record 0010).
    git: fn(List(String)) -> Result(String, String),
    /// Delete one file.
    remove: fn(String) -> Result(Nil, Nil),
    /// Remove one folder only when it is empty, and an error otherwise (engine
    /// record 0025).
    remove_folder: fn(String) -> Result(Nil, Nil),
    /// The home folder of the person, as an absolute path (engine record 0024).
    home: fn() -> String,
    /// The current folder, as an absolute path.
    here: fn() -> String,
    /// A person is at a terminal and can answer a question.
    terminal: fn() -> Bool,
    /// Print this text, and read one line of the answer, with no line ending.
    /// An error at the end of input.
    ask: fn(String) -> Result(String, Nil),
  )
}

/// Why a program gave no answer.
pub type RunFault {
  /// The first word of the command is not a program of this computer.
  NotFound
  /// The program started, and ended with a fault.
  Failed
}

/// The folder of the root, for `run`.
pub const root = "."

/// The documents "*.md" in a folder, and not in its folders, in the order of
/// their paths.
pub fn in_folder(files: Files, folder: String) -> List(String) {
  files.list(folder)
  |> list.filter(fn(path) {
    string.ends_with(path, ".md")
    && !string.contains(string.drop_start(path, string.length(folder) + 1), "/")
  })
  |> list.sort(string.compare)
}

/// What git said, as lines below a fault.
pub fn said(text: String) -> String {
  case string.trim(text) {
    "" -> ""
    text ->
      string.replace("\n" <> text, "\r\n", "\n")
      |> string.replace("\n", "\n      ")
  }
}
