//// The conditions of a repository that works with emrys. It checks no program
//// of a stack: an adapter or the gate that does not run shows it (engine
//// record 0011).

import emrys/adapter.{Adapter, NoAdapter}
import emrys/checks
import emrys/feature_work
import emrys/files.{type Files}
import emrys/foundation
import emrys/git
import emrys/new_records
import emrys/record
import emrys/report
import emrys/settings
import gleam/int
import gleam/list
import gleam/result
import gleam/string

type Condition {
  Complete(text: String)
  ToDo(text: String)
  Warning(text: String)
}

/// The lines, when all conditions are complete, or when some are not.
pub fn lines(files: Files) -> Result(List(String), List(String)) {
  let sections = [
    #("The repository", repository(files)),
    #("The specifications", specifications(files)),
    #("The adapters", list.map(adapter.all(files), adapter_runs(files, _))),
    #(
      "The records",
      list.flat_map(feature_work.stack_levels(settings.read(files)), records(
        files,
        _,
      )),
    ),
    #("The architecture model", [model(files)]),
    ..foundation_section(files)
  ]
  let before = list.flat_map(sections, fn(section) { section.1 })
  let gate = case to_do(before) {
    0 -> [gate(files)]
    _ -> []
  }
  let shown =
    list.append(
      list.flat_map(sections, fn(section) {
        [section.0, ..list.map(section.1, show)]
      }),
      [
        "The gate",
        ..case gate {
          [] -> [
            "      The gate is not run until the items above are complete.",
          ]
          _ -> list.map(gate, show)
        }
      ],
    )
  case to_do(before) + to_do(gate) {
    0 ->
      Ok(
        list.append(shown, [
          "",
          "The repository is ready. What can start now: emrys map next",
        ]),
      )
    count ->
      Error(list.append(shown, ["", int.to_string(count) <> " item(s) to do."]))
  }
}

fn to_do(conditions: List(Condition)) -> Int {
  list.count(conditions, fn(condition) {
    case condition {
      ToDo(_) -> True
      Complete(_) | Warning(_) -> False
    }
  })
}

fn show(condition: Condition) -> String {
  case condition {
    Complete(text) -> report.render(report.Done(text))
    ToDo(text) -> report.render(report.ToDo(text))
    Warning(text) -> report.render(report.Warned(text))
  }
}

fn when(complete: Bool, text: String, otherwise: String) -> Condition {
  case complete {
    True -> Complete(text)
    False -> ToDo(otherwise)
  }
}

fn repository(files: Files) -> List(Condition) {
  [
    when(git.is_installed(files), "git is installed", "git is not on the PATH."),
    when(
      git.is_repository(files),
      "git repository",
      "This folder is not a git repository. Run: git init -b main",
    ),
    when(
      git.branch_exists(files, "main"),
      "branch main exists",
      "No commit on a branch named main.",
    ),
  ]
}

fn specifications(files: Files) -> List(Condition) {
  let count = list.length(checks.specification_paths(files))
  let folders = checks.specification_folders(files)
  [
    when(
      count > 0,
      int.to_string(count)
        <> " specification file(s) in "
        <> string.join(folders, " and "),
      "No specification file in " <> string.join(folders, " or ") <> ".",
    ),
  ]
}

/// "none" is the id of no feature: the adapter has nothing to print.
fn adapter_runs(files: Files, adapter: adapter.Adapter) -> Condition {
  case adapter {
    NoAdapter(setting:, ..) ->
      ToDo(settings.path <> " has no " <> setting <> ".")
    Adapter(stack:, command:) ->
      case adapter.ask(files, command, ["results", "none"]) {
        Ok(_) -> Complete("the " <> stack <> " adapter runs")
        Error(fault) -> ToDo(fault)
      }
  }
}

fn records(files: Files, level: String) -> List(Condition) {
  let folder = record.folder <> "/" <> level
  let found =
    files.in_folder(files, folder)
    |> list.map(fn(path) { #(path, files.read(path) |> result.unwrap("")) })
  let says = fn(words) {
    list.any(found, fn(found) {
      string.contains(string.lowercase(found.1), words)
    })
  }
  let proposed = list.filter(found, fn(found) { record.is_proposed(found.1) })
  [
    when(
      found != [],
      int.to_string(list.length(found)) <> " record(s) in " <> folder,
      folder <> " has no record.",
    ),
    when(
      says("pending") && says("feature id"),
      "a record in "
        <> folder
        <> " gives the form of a feature id and of a pending specification",
      "No record in "
        <> folder
        <> " says how to write a feature id and a pending specification. The skill emrys-specify needs it.",
    ),
    // A record can be proposed while its brief is in work.
    ..list.map(proposed, fn(found) {
      Warning(found.0 <> " has the status proposed. The architect accepts it.")
    })
  ]
}

/// The model is a file in its folder. The gate validates it: emrys reads no
/// language of a model.
fn model(files: Files) -> Condition {
  let folder = new_records.model_folder(files)
  let count = list.length(files.list(folder))
  when(
    count > 0,
    int.to_string(count) <> " file(s) in " <> folder,
    folder
      <> " has no file of the architecture model. Write the model, or set MODEL_DIR in "
      <> settings.path
      <> ".",
  )
}

/// The section of the checklists, only when the folder has one (engine
/// record 0033).
fn foundation_section(files: Files) -> List(#(String, List(Condition))) {
  case foundation.exists(files) {
    False -> []
    True -> [
      #(
        "The foundation checklist",
        list.map(foundation.conditions(files), fn(condition) {
          case condition {
            foundation.Complete(text) -> Complete(text)
            foundation.Open(text) -> ToDo(text)
            foundation.Warning(text) -> Warning(text)
          }
        }),
      ),
    ]
  }
}

fn gate(files: Files) -> Condition {
  case settings.read(files) |> settings.command("GATE") {
    [] -> ToDo(settings.path <> " has no GATE.")
    command -> {
      let name = string.join(command, " ")
      when(
        result.is_ok(files.run(command)),
        name <> " passes",
        name <> " fails. Run it and correct the faults.",
      )
    }
  }
}
