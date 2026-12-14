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

/// Run emrys in a folder of a new repository with these files, once for each
/// list of arguments, one after the other. Gives what each run showed, and the
/// path of each file of the repository after the last, in order (engine
/// record 0030).
pub fn emrys_runs_in_folder(
  folder: String,
  files: List(#(String, String)),
  runs: List(List(String)),
) -> #(List(Terminal), List(String)) {
  let repository = new_folder()
  write_files(repository, files)
  let assert Ok(Nil) =
    simplifile.create_directory_all(repository <> "/" <> folder)
  let terminals = list.map(runs, emrys_in(repository <> "/" <> folder, _))
  let paths =
    simplifile.get_files(repository)
    |> result.unwrap([])
    |> list.map(string.drop_start(_, string.length(repository) + 1))
    |> list.sort(string.compare)
  let _ = simplifile.delete(repository)
  #(terminals, paths)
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

/// Run emrys in each folder of a new git repository, one after the other,
/// with git back on main after each, and then git with each of these words,
/// at its top. Gives what each emrys showed, and what git showed, in order.
pub fn emrys_in_roots_and_git(
  committed: List(#(String, String)),
  new: List(#(String, String)),
  runs: List(#(String, List(String))),
  words: List(List(String)),
) -> #(List(Terminal), String) {
  on_branch("main", committed, new, fn(repository) {
    let terminals =
      list.map(runs, fn(run) {
        let terminal = emrys_in(repository <> "/" <> run.0, run.1)
        let assert Ok(_) =
          shellout.command(
            run: "git",
            with: ["checkout", "-q", "main"],
            in: repository,
            opt: [],
          )
        terminal
      })
    let output =
      list.map(words, fn(words) {
        let assert Ok(output) =
          shellout.command(run: "git", with: words, in: repository, opt: [])
        output
      })
      |> string.concat
    #(terminals, output)
  })
}

/// Run emrys at the top of a new git repository with these files, committed
/// on main. Gives what emrys showed, the id of the commit, and the file at
/// this path after the run.
pub fn emrys_in_git_and_file(
  committed: List(#(String, String)),
  arguments: List(String),
  path: String,
) -> #(Terminal, String, Result(String, Nil)) {
  on_branch("main", committed, [], fn(repository) {
    let terminal = emrys_in(repository, arguments)
    let assert Ok(id) =
      shellout.command(
        run: "git",
        with: ["rev-parse", "HEAD"],
        in: repository,
        opt: [],
      )
    #(
      terminal,
      string.trim(id),
      simplifile.read(repository <> "/" <> path) |> result.replace_error(Nil),
    )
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

/// Run emrys with a new, empty home: the role and the skills of the person
/// who runs the specifications do not change what emrys shows (engine record
/// 0035).
fn emrys_in(folder: String, arguments: List(String)) -> Terminal {
  let home = new_folder()
  let terminal = emrys_in_home(folder, home, arguments)
  let _ = simplifile.delete(home)
  terminal
}

fn emrys_in_home(
  folder: String,
  home: String,
  arguments: List(String),
) -> Terminal {
  let assert Ok(here) = simplifile.current_directory()
  case
    shellout.command(
      run: "node",
      with: [here <> "/../app/bin/emrys.mjs", ..arguments],
      in: folder,
      opt: [shellout.SetEnvironment(in_home(home))],
    )
  {
    Ok(output) -> Terminal(output:, exit_code: 0)
    Error(#(exit_code, output)) -> Terminal(output:, exit_code:)
  }
}

/// The variables of the home folder: HOME, and USERPROFILE on Windows.
fn in_home(home: String) -> List(#(String, String)) {
  [#("HOME", home), #("USERPROFILE", home)]
}

/// Run emrys in a new repository with these files, once for each list of
/// arguments, one after the other, all with one new home. Gives what each run
/// showed.
pub fn emrys_runs_in_home(
  files: List(#(String, String)),
  runs: List(List(String)),
) -> List(Terminal) {
  let repository = new_folder()
  let home = new_folder()
  write_files(repository, files)
  let terminals = list.map(runs, emrys_in_home(repository, home, _))
  let _ = simplifile.delete(repository)
  let _ = simplifile.delete(home)
  terminals
}

/// Run the release file, build/release/emrys-v<version>.mjs, copied alone to
/// a new folder, in that folder (client record 0002). Build it first:
/// node tools/bundle
pub fn release_file_alone(arguments: List(String)) -> Terminal {
  let folder = new_folder()
  let copy = copy_of_release_file(folder)
  let terminal = node_in(folder, copy, arguments)
  let _ = simplifile.delete(folder)
  terminal
}

/// Run the release file, copied alone to a new folder, and then the source
/// build, at the root of a new repository with these files.
pub fn release_file_and_source_build(
  files: List(#(String, String)),
  arguments: List(String),
) -> #(Terminal, Terminal) {
  let folder = new_folder()
  let copy = copy_of_release_file(folder)
  let repository = new_folder()
  write_files(repository, files)
  let release = node_in(repository, copy, arguments)
  let source = emrys_in(repository, arguments)
  let _ = simplifile.delete(repository)
  let _ = simplifile.delete(folder)
  #(release, source)
}

/// Install the package of npm, build/release/emrys-<version>.tgz, with
/// `npm install -g` in a new folder, and run its command emrys there
/// (client record 0004). Build it first: node tools/bundle
pub fn npm_package_installed(arguments: List(String)) -> Terminal {
  let prefix = new_folder()
  let assert Ok(_) =
    shellout.command(
      run: "npm",
      with: [
        "install",
        "-g",
        "--silent",
        "--prefix",
        prefix,
        package_file(),
      ],
      in: prefix,
      opt: [],
    )
  let terminal = program_in(prefix, prefix <> "/bin/emrys", arguments)
  let _ = simplifile.delete(prefix)
  terminal
}

/// Run the package of npm with `npx`, and then the release file, at the root
/// of a new repository with these files. The lines "npm notice" of npm are
/// left out: they are not the text of emrys.
pub fn npx_and_release_file(
  files: List(#(String, String)),
  arguments: List(String),
) -> #(Terminal, Terminal) {
  let folder = new_folder()
  let copy = copy_of_release_file(folder)
  let repository = new_folder()
  write_files(repository, files)
  let npx =
    program_in(repository, "npx", [
      "--yes",
      "--package",
      package_file(),
      "emrys",
      ..arguments
    ])
  let release = node_in(repository, copy, arguments)
  let _ = simplifile.delete(repository)
  let _ = simplifile.delete(folder)
  #(Terminal(..npx, output: without_npm_notices(npx.output)), release)
}

fn without_npm_notices(output: String) -> String {
  string.split(output, "\n")
  |> list.filter(fn(line) { !string.starts_with(line, "npm notice") })
  |> string.join("\n")
}

fn package_file() -> String {
  let assert Ok(here) = simplifile.current_directory()
  here <> "/../build/release/emrys-" <> version_of_app() <> ".tgz"
}

/// The version of app/gleam.toml.
pub fn version_of_app() -> String {
  let assert Ok(toml) = simplifile.read("../app/gleam.toml")
  let assert Ok(#(_, rest)) = string.split_once(toml, "\nversion = \"")
  let assert Ok(#(version, _)) = string.split_once(rest, "\"")
  version
}

fn program_in(
  folder: String,
  program: String,
  arguments: List(String),
) -> Terminal {
  case shellout.command(run: program, with: arguments, in: folder, opt: []) {
    Ok(output) -> Terminal(output:, exit_code: 0)
    Error(#(exit_code, output)) -> Terminal(output:, exit_code:)
  }
}

fn copy_of_release_file(folder: String) -> String {
  let name = "emrys-v" <> version_of_app() <> ".mjs"
  let assert Ok(Nil) =
    simplifile.copy_file("../build/release/" <> name, folder <> "/" <> name)
  folder <> "/" <> name
}

fn node_in(folder: String, file: String, arguments: List(String)) -> Terminal {
  case
    shellout.command(run: "node", with: [file, ..arguments], in: folder, opt: [
      shellout.SetEnvironment(in_home(folder)),
    ])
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

/// The texts of these files of the package of npm,
/// build/release/emrys-<version>.tgz, by their path in the package, as a
/// harness reads them when it installs the package (client record 0006).
/// Build it first: node tools/bundle
pub fn files_of_package(paths: List(String)) -> List(Result(String, Nil)) {
  let folder = new_folder()
  let assert Ok(_) =
    shellout.command(
      run: "tar",
      with: ["-xzf", package_file(), "-C", folder],
      in: folder,
      opt: [],
    )
  let texts =
    list.map(paths, fn(path) {
      simplifile.read(folder <> "/package/" <> path)
      |> result.replace_error(Nil)
    })
  let _ = simplifile.delete(folder)
  texts
}

/// A value of a JSON document, as JSON on one line: `expression` is
/// JavaScript, with the document as `json`. Node reads it, as a harness
/// does: the specifications have no JSON library.
pub fn json_value(document: String, expression: String) -> String {
  let script =
    "const json = JSON.parse(process.argv[1]); console.log(JSON.stringify("
    <> expression
    <> "))"
  case
    shellout.command(
      run: "node",
      with: ["-e", script, document],
      in: ".",
      opt: [],
    )
  {
    Ok(output) -> string.trim(output)
    Error(#(_, output)) -> "not JSON: " <> string.trim(output)
  }
}
