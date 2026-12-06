//// Runs the Node build of emrys as a process, the way a person runs it, and
//// matchers for what they see. Build it first:
//// (cd ../app && gleam build --target javascript)

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import gleam/int
import gleam/list
import gleam/option.{Some}
import gleam/result
import gleam/string
import shellout
import simplifile

pub type Terminal {
  Terminal(output: String, exit_code: Int)
}

/// Run emrys with these arguments: emrys(["help"]) is "emrys help".
pub fn emrys(arguments: List(String)) -> Terminal {
  emrys_in(".", arguments)
}

/// Run emrys at the root of a new repository with these files, as path and
/// text.
pub fn emrys_with_files(
  files: List(#(String, String)),
  arguments: List(String),
) -> Terminal {
  emrys_in_folder("", files, arguments)
}

/// Run emrys in a folder of a new repository. The repository is outside of
/// this one, so that the search for the root does not find its map.
pub fn emrys_in_folder(
  folder: String,
  files: List(#(String, String)),
  arguments: List(String),
) -> Terminal {
  let repository = new_folder()
  write_files(repository, files)
  let terminal = emrys_in(repository <> "/" <> folder, arguments)
  let _ = simplifile.delete(repository)
  terminal
}

/// Run emrys at the root of a new repository with these files, and read the
/// file at this path after it.
pub fn emrys_and_file(
  files: List(#(String, String)),
  arguments: List(String),
  path: String,
) -> #(Terminal, Result(String, Nil)) {
  let repository = new_folder()
  write_files(repository, files)
  let terminal = emrys_in(repository, arguments)
  let text =
    simplifile.read(repository <> "/" <> path) |> result.replace_error(Nil)
  let _ = simplifile.delete(repository)
  #(terminal, text)
}

/// The date of today in UTC, as Node gives it.
pub fn today() -> String {
  let assert Ok(date) =
    shellout.command(
      run: "node",
      with: ["-p", "new Date().toISOString().slice(0, 10)"],
      in: ".",
      opt: [],
    )
  string.trim(date)
}

/// Run emrys in a folder of a new git repository, where the first files are
/// committed and the second files are new.
pub fn emrys_in_git(
  folder: String,
  committed: List(#(String, String)),
  new: List(#(String, String)),
  arguments: List(String),
) -> Terminal {
  emrys_on_branch("main", folder, committed, new, arguments)
}

/// The same on a new branch of main. The new files are not committed.
pub fn emrys_on_branch(
  branch: String,
  folder: String,
  committed: List(#(String, String)),
  new: List(#(String, String)),
  arguments: List(String),
) -> Terminal {
  on_branch(branch, committed, new, fn(repository) {
    emrys_in(repository <> "/" <> folder, arguments)
  })
}

/// Run emrys in a folder of a new git repository, and then git with these
/// words, at its top.
pub fn emrys_and_git(
  folder: String,
  committed: List(#(String, String)),
  new: List(#(String, String)),
  arguments: List(String),
  words: List(String),
) -> #(Terminal, String) {
  on_branch("main", committed, new, fn(repository) {
    let terminal = emrys_in(repository <> "/" <> folder, arguments)
    let assert Ok(output) =
      shellout.command(run: "git", with: words, in: repository, opt: [])
    #(terminal, output)
  })
}

fn on_branch(
  branch: String,
  committed: List(#(String, String)),
  new: List(#(String, String)),
  run: fn(String) -> a,
) -> a {
  let repository = new_folder()
  write_files(repository, committed)
  list.each(
    [
      ["init", "-q", "-b", "main"],
      ["add", "-A"],
      [
        "-c", "user.name=t", "-c", "user.email=t@example.com", "commit", "-q",
        "-m", "x",
      ],
      ..case branch {
        "main" -> []
        _ -> [["checkout", "-q", "-B", branch]]
      }
    ],
    fn(git) {
      let assert Ok(_) =
        shellout.command(run: "git", with: git, in: repository, opt: [])
    },
  )
  write_files(repository, new)
  let result = run(repository)
  let _ = simplifile.delete(repository)
  result
}

fn write_files(repository: String, files: List(#(String, String))) -> Nil {
  list.each(files, fn(file) {
    let path = repository <> "/" <> file.0
    let assert Ok(Nil) = simplifile.create_directory_all(folder_of(path))
    let assert Ok(Nil) = simplifile.write(to: path, contents: file.1)
  })
}

fn new_folder() -> String {
  let path = temporary_folder()
  let assert Ok(Nil) = simplifile.create_directory_all(path)
  path
}

@external(erlang, "terminal_ffi", "new_folder")
fn temporary_folder() -> String

fn folder_of(path: String) -> String {
  let parts = string.split(path, "/")
  list.take(parts, list.length(parts) - 1) |> string.join("/")
}

fn emrys_in(folder: String, arguments: List(String)) -> Terminal {
  let assert Ok(here) = simplifile.current_directory()
  case
    shellout.command(
      run: "node",
      with: [here <> "/../app/bin/emrys.mjs", ..arguments],
      in: folder,
      opt: [],
    )
  {
    Ok(output) -> Terminal(output:, exit_code: 0)
    Error(#(exit_code, output)) -> Terminal(output:, exit_code:)
  }
}

/// The run ended with this exit code. The chain continues with the terminal.
pub fn have_exit_code(
  result: MatchResult(Terminal),
  expected: Int,
) -> MatchResult(Terminal) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(terminal) ->
      case terminal.exit_code == expected {
        True -> MatchOk(terminal)
        False ->
          MatchFailed(AssertionFailure(
            operator: "have_exit_code",
            message: "",
            payload: Some(CustomMatcherFailure(
              actual: "the exit code "
                <> int.to_string(terminal.exit_code)
                <> ", with the output: "
                <> terminal.output,
              description: "expected the exit code " <> int.to_string(expected),
            )),
          ))
      }
  }
}

/// The chain continues with the text that the person sees.
pub fn have_output(result: MatchResult(Terminal)) -> MatchResult(String) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(terminal) -> MatchOk(terminal.output)
  }
}

/// Run emrys with these arguments, and keep only its standard output.
pub fn emrys_standard_output(arguments: List(String)) -> Terminal {
  in_shell(command_line(arguments) <> " 2>/dev/null")
}

/// Run emrys with these arguments, and keep only its error stream.
pub fn emrys_error_stream(arguments: List(String)) -> Terminal {
  in_shell(command_line(arguments) <> " 2>&1 1>/dev/null")
}

/// Run `emrys help --json`, and validate its document with the schema of
/// OpenCLI (tools/opencli/validate.mjs, engine record 0018).
pub fn emrys_document_validated() -> Terminal {
  let assert Ok(here) = simplifile.current_directory()
  in_shell(
    command_line(["help", "--json"])
    <> " | node '"
    <> here
    <> "/../tools/opencli/validate.mjs'",
  )
}

fn command_line(arguments: List(String)) -> String {
  let assert Ok(here) = simplifile.current_directory()
  ["node", here <> "/../app/bin/emrys.mjs", ..arguments]
  |> list.map(fn(word) { "'" <> string.replace(word, "'", "'\\''") <> "'" })
  |> string.join(" ")
}

fn in_shell(script: String) -> Terminal {
  case shellout.command(run: "sh", with: ["-c", script], in: ".", opt: []) {
    Ok(output) -> Terminal(output:, exit_code: 0)
    Error(#(exit_code, output)) -> Terminal(output:, exit_code:)
  }
}
