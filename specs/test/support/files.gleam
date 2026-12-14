//// The files of a repository, for the core: path and text.

import emrys/files.{type Files, type RunFault, Files}
import gleam/list
import gleam/string

/// With no git, on 2026-12-02. A test that writes,
/// deletes or starts a program fails.
pub fn files(content: List(#(String, String))) -> Files {
  Files(
    read: fn(path) { list.key_find(content, path) },
    list: fn(folder) {
      list.map(content, fn(file) { file.0 })
      |> list.filter(string.starts_with(_, folder <> "/"))
    },
    changed: fn() { Error(Nil) },
    on_main: fn(_) { True },
    today: fn() { "2026-12-02" },
    write: fn(path, _) { panic as { "a write of " <> path } },
    git: fn(_) { Error("no git") },
    remove: fn(path) { panic as { "a deletion of " <> path } },
    remove_folder: fn(path) { panic as { "a removal of " <> path } },
    run: fn(folder, words) { panic as { "a run of " <> asked(folder, words) } },
    home: fn() { "/home/person" },
    here: fn() { "/home/person/repository" },
    terminal: fn() { False },
    ask: fn(text) { panic as { "a question: " <> text } },
  )
}

/// With git, which shows these paths as changed.
pub fn files_changed(
  content: List(#(String, String)),
  changed: List(String),
) -> Files {
  Files(..files(content), changed: fn() { Ok(changed) })
}

/// Files on a branch, with briefs that main does not have.
pub fn files_not_on_main(content: List(#(String, String))) -> Files {
  Files(..files(content), on_main: fn(_) { False })
}

/// Files where only this write is right, with this path and this text.
pub fn files_to_write(
  content: List(#(String, String)),
  path: String,
  text: String,
) -> Files {
  Files(..files(content), write: fn(found_path, found_text) {
    case found_path == path && found_text == text {
      True -> Ok(Nil)
      False -> panic as { "a write of " <> found_path <> ": " <> found_text }
    }
  })
}

/// Files with programs: each command, and what it prints, or an error when
/// it ends with a fault.
pub fn files_and_programs(
  content: List(#(String, String)),
  programs: List(#(String, Result(String, Nil))),
) -> Files {
  files_and_runs(
    content,
    list.map(programs, fn(program) {
      #(program.0, case program.1 {
        Ok(output) -> Ok(output)
        Error(Nil) -> Error(files.Failed)
      })
    }),
  )
}

/// Files with programs: each command, and what it prints or why it gave no
/// answer. A command that starts in a folder that is not the root is
/// "(<folder>) <words>".
pub fn files_and_runs(
  content: List(#(String, String)),
  runs: List(#(String, Result(String, RunFault))),
) -> Files {
  Files(..files(content), run: fn(folder, words) {
    case list.key_find(runs, asked(folder, words)) {
      Ok(answer) -> answer
      Error(Nil) -> panic as { "a run of " <> asked(folder, words) }
    }
  })
}

/// A command as the fakes name it: its words, after its folder when it is
/// not the root.
fn asked(folder: String, words: List(String)) -> String {
  case folder == files.root {
    True -> string.join(words, " ")
    False -> "(" <> folder <> ") " <> string.join(words, " ")
  }
}

/// Files where git gives these answers, each one for its words, and no other
/// words are right.
pub fn files_and_git(
  content: List(#(String, String)),
  answers: List(#(String, Result(String, String))),
) -> Files {
  Files(..files(content), git: fn(words) {
    case list.key_find(answers, string.join(words, " ")) {
      Ok(answer) -> answer
      Error(Nil) -> panic as { "git " <> string.join(words, " ") }
    }
  })
}

pub fn no_files() -> Files {
  files([])
}
