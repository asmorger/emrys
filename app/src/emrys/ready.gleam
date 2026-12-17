//// The conditions of a repository that works with emrys. It checks no program
//// of a stack: an adapter or the gate that does not run shows it (engine
//// record 0011).

import emrys/adapter.{Adapter, NoAdapter, NoStack}
import emrys/checks
import emrys/feature_map
import emrys/files.{type Files}
import emrys/foundation
import emrys/gh
import emrys/git
import emrys/issue
import emrys/new_records
import emrys/paths
import emrys/record
import emrys/report
import emrys/settings
import emrys/stack_install
import emrys/stacks
import emrys/ticket_words
import gleam/int
import gleam/list
import gleam/result
import gleam/string

type Condition {
  Complete(text: String)
  ToDo(text: String)
  Warning(text: String)
  /// A line below the condition before it, which says what to do.
  Below(text: String)
}

/// The lines, when all conditions are complete, or when some are not.
pub fn lines(files: Files) -> Result(List(String), List(String)) {
  let sections =
    list.flatten([
      [#("The repository", repository(files))],
      of_the_stacks(files),
      [#("The architecture model", [model(files)])],
      tickets_section(files),
      foundation_section(files),
    ])
  let before = list.flat_map(sections, fn(section) { section.1 })
  let gate = case to_do(before) {
    0 -> gate(files)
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

/// What each stack needs. With no stack, the one thing to do is to add the
/// first (engine record 0051).
fn of_the_stacks(files: Files) -> List(#(String, List(Condition))) {
  case stacks.names(settings.read(files)) {
    [] -> [#("The stacks", [ToDo(stacks.add_the_first)])]
    names -> [
      #("The specifications", specifications(files)),
      #(
        "The adapters",
        list.flat_map(adapter.all(files), adapter_runs(files, _)),
      ),
      #("The records", list.flat_map(names, records(files, _))),
    ]
  }
}

/// The skills of the steps of a Product Owner: the brief, the review of a
/// fast-forward, and the discovery.
pub const skills_of_a_product_owner = [
  "emrys-brief", "emrys-fast-forward", "emrys-discover",
]

/// The lines of `ready` for a Product Owner (engine record 0035): what the
/// steps of a Product Owner need, with no gate and no adapter.
pub fn lines_for_product_owner(
  files: Files,
) -> Result(List(String), List(String)) {
  let sections = [
    #("The repository", repository(files)),
    #("The files of the process", process_files(files)),
    #("The skills of a Product Owner", [skills(files)]),
    ..tickets_section(files)
  ]
  let conditions = list.flat_map(sections, fn(section) { section.1 })
  let shown =
    list.flatten([
      [
        "emrys checks this repository for a Product Owner, who needs git and emrys only.",
      ],
      list.flat_map(sections, fn(section) {
        [section.0, ..list.map(section.1, show)]
      }),
      [
        "The gate and the adapters",
        "      They are checks of a developer, and were not run.",
      ],
    ])
  case to_do(conditions) {
    0 ->
      Ok(
        list.append(shown, [
          "",
          "The repository is ready for a Product Owner. What can start now: emrys map next",
        ]),
      )
    count ->
      Error(list.append(shown, ["", int.to_string(count) <> " item(s) to do."]))
  }
}

fn process_files(files: Files) -> List(Condition) {
  let places = paths.read(files)
  let map = feature_map.path(places)
  [
    when(
      exists(files, map),
      map,
      "This folder has no "
        <> map
        <> ", so it is not the root of a repository of emrys. Go to the root of the repository, or ask a developer to set up emrys with: emrys init",
    ),
    ..list.map(["brief.md", "discovery.md"], fn(name) {
      let path = paths.templates(places, name)
      when(
        exists(files, path),
        path,
        path <> " does not exist. A developer writes it with: emrys init",
      )
    })
  ]
  |> list.append([
    when(
      exists(files, settings.path),
      settings.path,
      settings.path <> " does not exist. A developer writes it with: emrys init",
    ),
  ])
}

/// The skills are files in the profile of the person or in the root, under
/// .agents/skills or .claude/skills. A skill that is not found is a warning:
/// a harness can have it as a plugin, in a folder that emrys does not read.
fn skills(files: Files) -> Condition {
  let home = files.home()
  let folders = [
    home <> "/.agents/skills",
    home <> "/.claude/skills",
    ".agents/skills",
    ".claude/skills",
  ]
  let missing =
    list.filter(skills_of_a_product_owner, fn(skill) {
      !list.any(folders, fn(folder) {
        exists(files, folder <> "/" <> skill <> "/SKILL.md")
      })
    })
  case missing {
    [] ->
      Complete(
        "the skills "
        <> string.join(skills_of_a_product_owner, ", ")
        <> " are installed",
      )
    _ ->
      Warning(
        "The skills of a Product Owner, "
        <> string.join(missing, ", ")
        <> ", are not found as files in ~/.agents/skills, ~/.claude/skills, .agents/skills or .claude/skills. If your harness has them as a plugin, nothing is missing. If not, install them with emrys skills install, or as the plugin of emrys.",
      )
  }
}

fn exists(files: Files, path: String) -> Bool {
  result.is_ok(files.read(path))
}

fn to_do(conditions: List(Condition)) -> Int {
  list.count(conditions, fn(condition) {
    case condition {
      ToDo(_) -> True
      Complete(_) | Warning(_) | Below(_) -> False
    }
  })
}

fn show(condition: Condition) -> String {
  case condition {
    Complete(text) -> report.render(report.Done(text))
    ToDo(text) -> report.render(report.ToDo(text))
    Warning(text) -> report.render(report.Warned(text))
    Below(text) -> report.render(report.Text("      " <> text))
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

/// The program gh, only when the settings ask emrys to create the tickets
/// (engine record 0047). With no such setting, emrys does not start gh.
fn tickets_section(files: Files) -> List(#(String, List(Condition))) {
  let env = settings.read(files)
  case
    issue.create(
      ticket_words.system(settings.ticket_system(env)),
      settings.create_tickets(env),
    )
  {
    issue.NoCreate | issue.NotPossible -> []
    issue.WithGh -> [
      #("The tickets", case gh.is_installed(files) {
        False -> [
          ToDo("gh is not on the PATH. Install it from https://cli.github.com"),
        ]
        True -> [
          Complete("gh is installed"),
          when(
            gh.is_signed_in(files),
            "gh is signed in",
            "gh is not signed in. Run: gh auth login",
          ),
        ]
      }),
    ]
  }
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

/// "none" is the id of no feature: the adapter has nothing to print. An
/// adapter that does not run is followed by the install of its stack (engine
/// record 0040).
fn adapter_runs(files: Files, adapter: adapter.Adapter) -> List(Condition) {
  case adapter {
    NoStack -> [ToDo(stacks.add_the_first)]
    NoAdapter(lacks:, ..) -> [ToDo(lacks <> ".")]
    Adapter(stack:, command:, folder:) ->
      case adapter.ask(files, command, folder, ["results", "none"]) {
        Ok(_) -> [Complete("the " <> stack <> " adapter runs")]
        Error(fault) -> [ToDo(fault), ..installs(files, [stack])]
      }
  }
}

/// The line of the install of each stack, below a fault.
fn installs(files: Files, names: List(String)) -> List(Condition) {
  let env = settings.read(files)
  list.filter_map(names, fn(name) {
    stacks.find(env, name)
    |> result.map(stack_install.line)
    |> result.map(Below)
  })
}

fn records(files: Files, level: String) -> List(Condition) {
  let folder = record.folder(paths.read(files)) <> "/" <> level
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
      <> " has no file of the architecture model. Write the model, or set "
      <> settings.named(settings.ModelFolder)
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

/// The gate, and the install of each stack that names one when it fails: the
/// gate runs the tools of each stack.
fn gate(files: Files) -> List(Condition) {
  let env = settings.read(files)
  case settings.gate(env) {
    [] -> [ToDo(settings.lacks(settings.Gate) <> ".")]
    command -> {
      let name = string.join(command, " ")
      case files.run(files.root, command) {
        Ok(_) -> [Complete(name <> " passes")]
        Error(_) -> [
          ToDo(name <> " fails. Run it and correct the faults."),
          ..installs(
            files,
            stacks.all(env)
              |> list.filter(fn(stack) { stack.install != [] })
              |> list.map(fn(stack) { stack.name }),
          )
        ]
      }
    }
  }
}
