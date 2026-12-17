//// The recorded cases of specs/fixtures: what emrys answers for each one
//// (engine record 0021). The first run of a new case writes its
//// expected.snap, and a person reads it in the diff before the commit. To
//// record a case again, delete its expected.snap and run the tests.

import dream_test/matchers.{match_snapshot, or_fail_with, should}
import dream_test/types.{type AssertionResult}
import dream_test/unit.{type UnitNode, it}
import emrys/cli.{Answer, Refusal, Report}
import emrys/files.{Files}
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import simplifile
import support/files.{with_two_stacks} as _
import support/status_move

/// Two tests for each case of a check: "map", "record", "spec",
/// "brief", "all", "changed", "next", "render", "context",
/// "search", "finding", "finding-new",
/// "record-new", "brief-new", "brief-next", "brief-status",
/// "feature-pending", "feature-specs", "feature-check" or
/// "brief-close".
pub fn cases(check: String) -> List(UnitNode) {
  let assert Ok(names) = simplifile.read_directory("fixtures/" <> check)
  let assert [_, ..] = names
  names
  |> list.sort(string.compare)
  |> list.flat_map(fn(name) {
    let folder = "fixtures/" <> check <> "/" <> name
    let sentence = string.replace(name, "-", " ")
    [
      it("answers as recorded: " <> sentence, fn() {
        answers_as_recorded(check, folder, files_in(folder), "lf")
      }),
      it("answers the same with Windows line endings: " <> sentence, fn() {
        answers_as_recorded(
          check,
          folder,
          with_windows_endings(files_in(folder)),
          "crlf",
        )
      }),
    ]
  })
}

fn with_windows_endings(files: files.Files) -> files.Files {
  let endings = fn(answer) {
    result.map(answer, string.replace(_, "\n", "\r\n"))
  }
  Files(
    ..files,
    read: fn(path) { files.read(path) |> endings },
    run: fn(folder, words) {
      files.run(folder, words)
      |> result.map(string.replace(_, "\n", "\r\n"))
    },
  )
}

fn answers_as_recorded(
  check: String,
  folder: String,
  files: files.Files,
  variant: String,
) -> Result(AssertionResult, String) {
  let snapshot = folder <> "/expected.snap"
  // The run with Windows line endings writes no snapshot: it compares with
  // the one that the first run wrote.
  case variant {
    "crlf" -> {
      let assert Ok(True) = simplifile.is_file(snapshot)
      Nil
    }
    _ -> Nil
  }
  let written = "build/written/" <> folder <> "/" <> variant
  let _ = simplifile.delete(written)
  let to_written =
    Files(
      ..files,
      write: fn(path, text) { files_in(written).write(path, text) },
      remove: fn(path) { files_in(written).write(path <> " deleted", "") },
    )
  let outcome = case check {
    // The move of a status has no command of its own: `brief advance` asks
    // it of the core.
    "brief-status" -> status_move.run(words(folder), to_written)
    _ -> cli.run(arguments(check, folder), to_written)
  }
  let shown = shown(outcome) <> shown_files(written)
  shown
  |> should
  |> match_snapshot(snapshot)
  |> or_fail_with("emrys should answer as recorded")
}

fn arguments(check: String, folder: String) -> List(String) {
  case check {
    "all" -> ["check"]
    "next" -> ["map", "next"]
    "render" -> ["map", "list"]
    // A case of "context", "search", "brief-next", "brief-close" or "feature-*" has its word in the file ARGUMENT.
    "context" -> [check, argument(folder)]
    "finding" -> ["finding", "list"]
    // A case of "finding-new", "record-new", "brief-new" or "brief-status" has its words in the file ARGUMENT, one on each line.
    "finding-new" -> ["finding", "new", ..words(folder)]
    "record-new" -> ["record", "new", ..words(folder)]
    "brief-new" -> ["brief", "new", ..words(folder)]
    "brief-close" -> ["brief", "close", argument(folder)]
    "brief-next" -> ["brief", "next", argument(folder)]
    "feature-pending" -> ["spec", "list", argument(folder), "--pending"]
    "feature-check" -> ["feature", "verify", argument(folder)]
    "feature-specs" -> ["spec", "list", argument(folder)]
    "search" -> ["spec", "search", argument(folder)]
    "changed" -> ["check", "--changed"]
    _ -> [check, "check"]
  }
}

fn words(folder: String) -> List(String) {
  simplifile.read(folder <> "/ARGUMENT")
  |> result.unwrap("")
  |> string.split("\n")
  |> list.filter(fn(word) { word != "" })
}

fn argument(folder: String) -> String {
  simplifile.read(folder <> "/ARGUMENT")
  |> result.unwrap("")
  |> string.replace("\n", "")
}

fn shown(outcome: cli.Outcome) -> String {
  let text = case outcome {
    Answer(text:) | Report(text:) | Refusal(text:) -> text
  }
  // The snapshot leaves out the empty lines at the end.
  string.trim_end(text)
  <> "\nexit code "
  <> int.to_string(cli.exit_code(outcome))
}

/// Each file that the command wrote, as the snapshot has it.
fn shown_files(root: String) -> String {
  simplifile.get_files(root)
  |> result.unwrap([])
  |> list.sort(string.compare)
  |> list.map(fn(path) {
    let assert Ok(text) = simplifile.read(path)
    let shown = string.drop_start(path, string.length(root) + 1)
    "\n--- "
    <> shown
    <> "\n"
    <> string.trim_end(string.replace(text, "\r\n", "\n"))
  })
  |> string.concat
}

fn files_in(root: String) -> files.Files {
  Files(
    read: with_two_stacks(_, fn(path) {
      simplifile.read(root <> "/" <> path) |> result.replace_error(Nil)
    }),
    list: fn(folder) {
      simplifile.get_files(root <> "/" <> folder)
      |> result.unwrap([])
      |> list.map(string.drop_start(_, string.length(root) + 1))
    },
    // A case of "changed" names its changed files in the file CHANGED.
    changed: fn() {
      simplifile.read(root <> "/CHANGED")
      |> result.map(string.split(_, "\n"))
      |> result.replace_error(Nil)
    },
    // A case with the file WAITS is on a branch, and main has no brief.
    on_main: fn(_) { simplifile.is_file(root <> "/WAITS") != Ok(True) },
    today: fn() { "2026-12-02" },
    write: fn(path, text) {
      let path = root <> "/" <> path
      let folders = string.split(path, "/") |> list.reverse |> list.drop(1)
      let assert Ok(Nil) =
        simplifile.create_directory_all(
          list.reverse(folders) |> string.join("/"),
        )
      simplifile.write(to: path, contents: text) |> result.replace_error(Nil)
    },
    // A case is not in git.
    git: fn(_) { Error("") },
    remove: fn(_) { Error(Nil) },
    remove_folder: fn(_) { Error(Nil) },
    // The adapters of a case print its files ENGINE and CLIENT. With no such
    // file, the adapter ends with a fault.
    run: fn(_, words) {
      case words {
        ["tools/adapters/engine", ..] ->
          simplifile.read(root <> "/ENGINE")
          |> result.replace_error(files.Failed)
        ["tools/adapters/client", ..] ->
          simplifile.read(root <> "/CLIENT")
          |> result.replace_error(files.Failed)
        _ -> Error(files.Failed)
      }
    },
    // A case has no person to answer.
    home: fn() { "/home/person" },
    here: fn() { root },
    terminal: fn() { False },
    ask: fn(text) { panic as { "a question: " <> text } },
  )
}
