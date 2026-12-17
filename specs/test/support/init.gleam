//// Commands of the core run one after the other in a new folder on the disk,
//// which is the current folder and the root, with no git repository: for
//// `emrys init` and the commands after it (engine record 0030).

import emrys/cli
import emrys/files.{Files}
import gleam/list
import gleam/result
import gleam/string
import simplifile
import support/files as test_files

/// What the runs did: the outcome of each, in order, and each file of the
/// folder after the last, by its path from the folder, with its text.
pub type Runs {
  Runs(outcomes: List(cli.Outcome), files: List(#(String, String)))
}

/// Run each command, in a new folder that holds these files.
pub fn in_new_folder(
  before: List(#(String, String)),
  runs: List(List(String)),
) -> Runs {
  let root = temporary_folder()
  let assert Ok(Nil) = simplifile.create_directory_all(root)
  let at = fn(path) {
    case string.starts_with(path, "/") || string.contains(path, ":") {
      True -> path
      False -> root <> "/" <> path
    }
  }
  list.each(before, fn(file) { write(at(file.0), file.1) })
  let files =
    Files(
      ..test_files.files([]),
      read: fn(path) { simplifile.read(at(path)) |> result.replace_error(Nil) },
      write: fn(path, text) {
        write(at(path), text)
        Ok(Nil)
      },
      remove: fn(path) {
        simplifile.delete(at(path)) |> result.replace_error(Nil)
      },
      list: fn(folder) {
        simplifile.get_files(at(folder))
        |> result.unwrap([])
        |> list.map(string.drop_start(_, string.length(root) + 1))
      },
      here: fn() { root },
      // git is installed, and the folder is not a git repository.
      git: fn(words) {
        case words {
          ["--version"] -> Ok("git version 2")
          _ -> Error("fatal: not a git repository")
        }
      },
    )
  let outcomes = list.map(runs, cli.run(_, files))
  let found =
    simplifile.get_files(root)
    |> result.unwrap([])
    |> list.sort(string.compare)
    |> list.map(fn(path) {
      let assert Ok(text) = simplifile.read(path)
      #(string.drop_start(path, string.length(root) + 1), text)
    })
  let _ = simplifile.delete(root)
  Runs(outcomes:, files: found)
}

fn write(path: String, text: String) -> Nil {
  let parts = string.split(path, "/")
  let folder = list.take(parts, list.length(parts) - 1) |> string.join("/")
  let assert Ok(Nil) = simplifile.create_directory_all(folder)
  let assert Ok(Nil) = simplifile.write(to: path, contents: text)
  Nil
}

@external(erlang, "terminal_ffi", "new_folder")
fn temporary_folder() -> String
