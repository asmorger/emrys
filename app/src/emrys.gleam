import argv
import emrys/cli.{Answer, Refusal, Report}
import emrys/feature_map
import emrys/files.{type Files, Files}
import emrys/paths
import emrys/root
import emrys/settings
import gleam/bool
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import gleam/time/calendar
import gleam/time/timestamp
import shellout
import simplifile

pub fn main() -> Nil {
  let outcome = cli.run(argv.load().arguments, files())
  case outcome {
    Answer(text: "") -> Nil
    Answer(text:) | Report(text:) -> io.println(text)
    Refusal(text:) -> io.println_error(text)
  }
  exit(cli.exit_code(outcome))
}

/// The files of the repository of the current folder, by their path from its
/// root.
fn files() -> Files {
  let before =
    root.prefix(simplifile.current_directory() |> result.unwrap(""), fn(prefix) {
      simplifile.is_file(prefix <> settings.toml_path) == Ok(True)
      || simplifile.is_file(prefix <> feature_map.path(paths.at_root()))
      == Ok(True)
    })
  let folder = case before {
    "" -> "."
    _ -> before
  }
  Files(
    read: fn(path) {
      simplifile.read(root.from_current(before, path))
      |> result.replace_error(Nil)
    },
    // An absolute folder stays as it is, as in `read` (engine record 0025).
    list: fn(folder) {
      simplifile.get_files(in: root.from_current(before, folder))
      |> result.unwrap([])
      |> list.map(root.to_root(before, _))
    },
    changed: fn() { changed(folder) },
    on_main: fn(path) { on_main(folder, path) },
    today:,
    write: fn(path, text) {
      write(root.from_current(before, path), text)
      |> result.replace_error(Nil)
    },
    run: fn(folder, words) { run(root.from_current(before, folder), words) },
    git: fn(words) {
      shellout.command(run: "git", with: words, in: folder, opt: [])
      |> result.map_error(fn(fault) { fault.1 })
    },
    remove: fn(path) {
      simplifile.delete_file(root.from_current(before, path))
      |> result.replace_error(Nil)
    },
    remove_folder: fn(path) { remove_folder(root.from_current(before, path)) },
    home:,
    here: fn() {
      simplifile.current_directory()
      |> result.unwrap(".")
      |> string.replace("\\", "/")
    },
    terminal:,
    ask:,
  )
}

/// Start a program in a folder. shellout finds the program before it starts
/// it, on the PATH or in the folder, as here.
fn run(folder: String, words: List(String)) -> Result(String, files.RunFault) {
  use #(program, words) <- result.try(case words {
    [] -> Error(files.NotFound)
    [program, ..words] -> Ok(#(program, words))
  })
  let found =
    result.is_ok(shellout.which(program))
    || result.is_ok(shellout.which(folder <> "/" <> program))
  use <- bool.guard(!found, Error(files.NotFound))
  // The person sees the error stream of the program.
  shellout.command(run: program, with: words, in: folder, opt: [
    shellout.LetBeStderr,
  ])
  |> result.replace_error(files.Failed)
}

fn today() -> String {
  let #(date, _) =
    timestamp.system_time() |> timestamp.to_calendar(calendar.utc_offset)
  let two = fn(number) {
    int.to_string(number) |> string.pad_start(to: 2, with: "0")
  }
  int.to_string(date.year)
  <> "-"
  <> two(calendar.month_to_int(date.month))
  <> "-"
  <> two(date.day)
}

fn write(path: String, text: String) -> Result(Nil, simplifile.FileError) {
  let folder =
    string.split(path, "/")
    |> list.reverse
    |> list.drop(1)
    |> list.reverse
    |> string.join("/")
  use _ <- result.try(simplifile.create_directory_all(folder))
  simplifile.write(to: path, contents: text)
}

fn changed(root: String) -> Result(List(String), Nil) {
  let git = git(root, _)
  use _ <- result.map(git(["rev-parse", "--is-inside-work-tree"]))
  [
    // With no commit, only the new files.
    git(["diff", "--name-only", "--relative", "HEAD"]),
    git(["ls-files", "--others", "--exclude-standard"]),
  ]
  |> list.flat_map(fn(output) {
    result.unwrap(output, "")
    |> string.replace("\r", "")
    |> string.split("\n")
  })
}

fn on_main(root: String, path: String) -> Bool {
  let git = git(root, _)
  let branch =
    git(["rev-parse", "--abbrev-ref", "HEAD"]) |> result.map(string.trim)
  result.is_error(git(["rev-parse", "--is-inside-work-tree"]))
  || branch == Ok("main")
  || result.is_ok(git(["cat-file", "-e", "main:./" <> path]))
}

fn git(root: String, arguments: List(String)) -> Result(String, Nil) {
  shellout.command(run: "git", with: arguments, in: root, opt: [])
  |> result.replace_error(Nil)
}

/// The home folder of the person, with "/" between its folders.
@external(erlang, "emrys_ffi", "home")
@external(javascript, "./emrys_ffi.mjs", "home")
fn home() -> String

/// Remove a folder only when it is empty (engine record 0025).
@external(erlang, "emrys_ffi", "remove_folder")
@external(javascript, "./emrys_ffi.mjs", "removeFolder")
fn remove_folder(path: String) -> Result(Nil, Nil)

@external(erlang, "emrys_ffi", "terminal")
@external(javascript, "./emrys_ffi.mjs", "terminal")
fn terminal() -> Bool

/// Print the text, and read one line from the standard input (client record
/// 0005).
@external(erlang, "emrys_ffi", "ask")
@external(javascript, "./emrys_ffi.mjs", "ask")
fn ask(text: String) -> Result(String, Nil)

@external(erlang, "erlang", "halt")
@external(javascript, "./emrys_ffi.mjs", "exit")
fn exit(code: Int) -> Nil
