//// The settings of the process, read once into a value (engine record
//// 0028). They are in emrys.toml at the root, or in tools/settings.env, with
//// lines "NAME=value" (engine record 0045). Only this module knows the two
//// formats and the names of a setting in each one.

import emrys/files.{type Files}
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import tom.{type Toml}

/// The file of the settings with lines "NAME=value".
pub const path = "tools/settings.env"

/// The file of the settings in TOML, at the root.
pub const toml_path = "emrys.toml"

/// The format of the file that the settings came from.
type Format {
  Env
  InToml
}

/// The settings. Only `parse`, `parse_toml` and `read` make one, so a text
/// of a document cannot be passed where the settings belong. The settings
/// with one name for the repository are `lines`, by their names of
/// tools/settings.env. The tables of emrys.toml are apart, so that a setting
/// of a stack cannot have the name of another setting.
pub opaque type Settings {
  Settings(
    format: Format,
    lines: List(#(String, String)),
    stacks: Option(List(Table)),
    trackers: List(Table),
    folders: List(#(MovedFolder, String)),
    faults: List(Fault),
  )
}

/// A folder of emrys that the table "[paths]" of emrys.toml can move (engine
/// record 0046).
pub type MovedFolder {
  Docs
  Templates
  Tools
}

/// A table of emrys.toml: its name, and its values by their endings in
/// tools/settings.env.
type Table {
  Table(name: String, values: List(#(String, String)))
}

/// A setting of a stack.
pub type StackSetting {
  Folder
  SpecFiles
  FeatureId
  Adapter
  Install
  Root
}

/// A setting that a line of emrys names for a person.
pub type Setting {
  Gate
  ModelFolder
  OfStack(stack: String, setting: StackSetting)
  OfTracker(name: String)
}

/// A fault of emrys.toml.
pub type Fault {
  /// The file is not TOML: no setting of it is known.
  NotToml
  NotANumber(name: String)
  NotTrueOrFalse(name: String)
  NotAText(name: String)
  /// "stacks" or "trackers" is not written as tables "[[...]]".
  NotTables(name: String)
  /// A table of this list has no name.
  NoName(list: String)
  /// emrys has no setting with this name.
  UnknownName(name: String)
  /// A folder of "[paths]" is not a folder of the repository, as a path from
  /// the root.
  NotInTheRepository(name: String, value: String)
}

/// The words of a fault of emrys.toml.
pub fn describe_fault(fault: Fault) -> String {
  case fault {
    NotToml ->
      toml_path
      <> " is not correct TOML. Correct the file, and run the command again."
    NotANumber(name) -> toml_path <> ": " <> name <> " is not a number."
    NotTrueOrFalse(name) ->
      toml_path <> ": " <> name <> " is not true or false."
    NotAText(name) -> toml_path <> ": " <> name <> " is not a text."
    NotTables(name) ->
      toml_path
      <> ": "
      <> name
      <> " is not a list of tables. Write one table \"[["
      <> name
      <> "]]\" for each one."
    NoName(list) -> toml_path <> ": a table \"[[" <> list <> "]]\" has no name."
    UnknownName(name) ->
      toml_path <> ": \"" <> name <> "\" is not a setting of emrys."
    NotInTheRepository(name, value) ->
      toml_path
      <> ": "
      <> name
      <> " is \""
      <> value
      <> "\". Write a folder of this repository, as a path from the root."
  }
}

/// The faults of the file of the settings: none for tools/settings.env.
pub fn faults(env: Settings) -> List(Fault) {
  env.faults
}

/// The settings are known: the file is not a broken emrys.toml.
pub fn is_known(env: Settings) -> Bool {
  !list.contains(env.faults, NotToml)
}

/// The settings of a text of tools/settings.env.
pub fn parse(text: String) -> Settings {
  string.split(text, "\n")
  |> list.filter_map(fn(line) {
    case string.split_once(string.trim(line), "=") {
      Ok(#(name, value)) -> Ok(#(name, without_quotes(value)))
      Error(Nil) -> Error(Nil)
    }
  })
  |> Settings(
    format: Env,
    lines: _,
    stacks: None,
    trackers: [],
    folders: [],
    faults: [],
  )
}

/// How a setting with one name for the repository is written in emrys.toml.
type Written {
  Number
  YesOrNo
  OneText
}

/// The name of each such setting in emrys.toml, its name in
/// tools/settings.env, and how it is written (engine record 0045).
const plain = [
  #("now_limit", "NOW_LIMIT", Number),
  #("po_load_limit", "PO_LOAD_LIMIT", Number),
  #("brief_limit", "BRIEF_LIMIT", Number),
  #("require_ticket", "REQUIRE_TICKET", YesOrNo),
  #("contract_compare", "CONTRACT_COMPARE", YesOrNo),
  #("pull_requests", "PULL_REQUESTS", YesOrNo),
  #("draft_pull_requests", "DRAFT_PULL_REQUESTS", YesOrNo),
  #("create_tickets", "CREATE_TICKETS", YesOrNo),
  #("hand_off", "HAND_OFF", YesOrNo),
  #("branch_prefix", "BRANCH_PREFIX", OneText),
  #("ticket_system", "TICKET_SYSTEM", OneText),
  #("first_ticket_status", "FIRST_TICKET_STATUS", OneText),
  #("planning_ticket_state", "PLANNING_TICKET_STATE", OneText),
  #("implementation_ticket_state", "IMPLEMENTATION_TICKET_STATE", OneText),
  #("gate", "GATE", OneText),
  #("model_folder", "MODEL_DIR", OneText),
  #("tests_stack", "TESTS_STACK", OneText),
]

const stacks_list = "stacks"

const trackers_list = "trackers"

/// The name of each setting of a stack in emrys.toml.
const of_a_stack = [
  #("folder", Folder),
  #("spec_files", SpecFiles),
  #("feature_id", FeatureId),
  #("adapter", Adapter),
  #("install", Install),
  #("root", Root),
]

const paths_table = "paths"

/// The name of each folder in the table "[paths]".
const of_paths = [#("docs", Docs), #("templates", Templates), #("tools", Tools)]

const tracker_command_name = "command"

const tracker_ending = "TRACKER"

/// The settings of a text of emrys.toml. A text that is not TOML gives no
/// setting, and the fault `NotToml`.
pub fn parse_toml(text: String) -> Settings {
  let empty =
    Settings(
      format: InToml,
      lines: [],
      stacks: None,
      trackers: [],
      folders: [],
      faults: [],
    )
  case tom.parse(text) {
    Error(_) -> Settings(..empty, faults: [NotToml])
    Ok(found) ->
      dict.to_list(found)
      |> list.sort(fn(one, other) { string.compare(one.0, other.0) })
      |> list.fold(empty, fn(env, entry) {
        let #(name, value) = entry
        case name {
          _ if name == stacks_list ->
            case
              tables(
                value,
                name,
                list.map(of_a_stack, fn(pair) { #(pair.0, ending(pair.1)) }),
              )
            {
              Ok(#(found, faults)) ->
                Settings(
                  ..env,
                  stacks: Some(found),
                  faults: list.append(env.faults, faults),
                )
              Error(fault) -> with_fault(env, fault)
            }
          _ if name == paths_table ->
            case value {
              tom.Table(found) | tom.InlineTable(found) -> {
                let #(folders, faults) = moved_folders(found)
                Settings(
                  ..env,
                  folders:,
                  faults: list.append(env.faults, faults),
                )
              }
              _ -> with_fault(env, NotAText(name))
            }
          _ if name == trackers_list ->
            case
              tables(value, name, [#(tracker_command_name, tracker_ending)])
            {
              Ok(#(found, faults)) ->
                Settings(
                  ..env,
                  trackers: found,
                  faults: list.append(env.faults, faults),
                )
              Error(fault) -> with_fault(env, fault)
            }
          _ ->
            case list.find(plain, fn(known) { known.0 == name }) {
              Error(Nil) -> with_fault(env, UnknownName(name))
              Ok(#(_, env_name, written)) ->
                case one_value(name, value, written) {
                  Ok(text) ->
                    Settings(
                      ..env,
                      lines: list.append(env.lines, [#(env_name, text)]),
                    )
                  Error(fault) -> with_fault(env, fault)
                }
            }
        }
      })
  }
}

/// The folders of the table "[paths]", and the faults of its values. A
/// folder is a path from the root, with no ".." and no "/" at its start; a
/// "/" at its end is ignored.
fn moved_folders(
  found: Dict(String, Toml),
) -> #(List(#(MovedFolder, String)), List(Fault)) {
  let read =
    dict.to_list(found)
    |> list.sort(fn(one, other) { string.compare(one.0, other.0) })
    |> list.map(fn(entry) {
      let #(name, value) = entry
      let full = paths_table <> "." <> name
      case list.key_find(of_paths, name), value {
        Error(Nil), _ -> Error(UnknownName(full))
        Ok(folder), tom.String(text) ->
          case in_the_repository(text) {
            Ok(path) -> Ok(#(folder, path))
            Error(Nil) -> Error(NotInTheRepository(full, text))
          }
        Ok(_), _ -> Error(NotAText(full))
      }
    })
  #(
    result.values(read),
    list.filter_map(read, fn(one) {
      case one {
        Error(fault) -> Ok(fault)
        Ok(_) -> Error(Nil)
      }
    }),
  )
}

fn in_the_repository(text: String) -> Result(String, Nil) {
  let path = without_end_slashes(string.replace(string.trim(text), "\\", "/"))
  let parts = string.split(path, "/")
  case
    path == ""
    || string.starts_with(path, "/")
    || string.contains(path, ":")
    || list.any(parts, fn(part) { part == ".." || part == "." || part == "" })
  {
    True -> Error(Nil)
    False -> Ok(path)
  }
}

/// The folder that the table "[paths]" gives for a folder of emrys, or none.
pub fn moved(env: Settings, folder: MovedFolder) -> Result(String, Nil) {
  list.key_find(env.folders, folder)
}

/// The name of a folder of emrys in the table "[paths]", which is also its
/// name at the root.
pub fn folder_name(folder: MovedFolder) -> String {
  list.find(of_paths, fn(pair) { pair.1 == folder })
  |> result.map(fn(pair) { pair.0 })
  |> result.unwrap("")
}

fn with_fault(env: Settings, fault: Fault) -> Settings {
  Settings(..env, faults: list.append(env.faults, [fault]))
}

/// A value of emrys.toml, as the text of the same setting in
/// tools/settings.env.
fn one_value(
  name: String,
  value: Toml,
  written: Written,
) -> Result(String, Fault) {
  case written, value {
    Number, tom.Int(number) -> Ok(int.to_string(number))
    Number, _ -> Error(NotANumber(name))
    YesOrNo, tom.Bool(True) -> Ok("yes")
    YesOrNo, tom.Bool(False) -> Ok("no")
    YesOrNo, _ -> Error(NotTrueOrFalse(name))
    OneText, tom.String(text) -> Ok(text)
    OneText, _ -> Error(NotAText(name))
  }
}

/// The tables of a list of emrys.toml, in the order of the file, and the
/// faults of their values. `known` gives the ending of each name.
fn tables(
  value: Toml,
  list_name: String,
  known: List(#(String, String)),
) -> Result(#(List(Table), List(Fault)), Fault) {
  use found <- result.try(case value {
    tom.ArrayOfTables(found) -> Ok(found)
    tom.Array(values) ->
      list.try_map(values, fn(value) {
        case value {
          tom.Table(found) | tom.InlineTable(found) -> Ok(found)
          _ -> Error(NotTables(list_name))
        }
      })
    _ -> Error(NotTables(list_name))
  })
  let read = list.map(found, table(_, list_name, known))
  Ok(#(
    list.filter_map(read, fn(one) { one.0 }),
    list.flat_map(read, fn(one) { one.1 }),
  ))
}

fn table(
  found: Dict(String, Toml),
  list_name: String,
  known: List(#(String, String)),
) -> #(Result(Table, Nil), List(Fault)) {
  let entries =
    dict.to_list(found)
    |> list.sort(fn(one, other) { string.compare(one.0, other.0) })
  let read =
    list.filter(entries, fn(entry) { entry.0 != "name" })
    |> list.map(fn(entry) {
      let #(name, value) = entry
      let full = list_name <> "." <> name
      case list.key_find(known, name), value {
        Error(Nil), _ -> Error(UnknownName(full))
        Ok(ending), tom.String(text) -> Ok(#(ending, text))
        Ok(_), _ -> Error(NotAText(full))
      }
    })
  let faults =
    list.filter_map(read, fn(one) {
      case one {
        Error(fault) -> Ok(fault)
        Ok(_) -> Error(Nil)
      }
    })
  case dict.get(found, "name") {
    Ok(tom.String(name)) -> #(Ok(Table(name, result.values(read))), faults)
    Ok(_) -> #(Error(Nil), [NotAText(list_name <> ".name"), ..faults])
    Error(Nil) -> #(Error(Nil), [NoName(list_name), ..faults])
  }
}

/// The settings of the repository: emrys.toml when it exists, then
/// tools/settings.env, and none with no file.
pub fn read(files: Files) -> Settings {
  case files.read(toml_path) {
    Ok(text) -> parse_toml(text)
    Error(Nil) -> files.read(path) |> result.unwrap("") |> parse
  }
}

/// The repository has the two files of the settings.
pub fn two_files(files: Files) -> Bool {
  result.is_ok(files.read(toml_path)) && result.is_ok(files.read(path))
}

/// The words of the fault of two files.
pub const two_files_fault =
  "emrys.toml and tools/settings.env are two settings files. emrys reads emrys.toml. Delete tools/settings.env."

/// The path of the file that the settings came from.
pub fn file(env: Settings) -> String {
  case env.format {
    Env -> path
    InToml -> toml_path
  }
}

/// "<file> has no <setting>", in the words of the file.
pub fn lacks(env: Settings, setting: Setting) -> String {
  file(env) <> " has no " <> name(env, setting)
}

/// "<setting> in <file>", in the words of the file.
pub fn named(env: Settings, setting: Setting) -> String {
  name(env, setting) <> " in " <> file(env)
}

fn name(env: Settings, setting: Setting) -> String {
  case env.format, setting {
    Env, Gate -> "GATE"
    Env, ModelFolder -> "MODEL_DIR"
    Env, OfStack(stack, setting) -> env_name(stack, ending(setting))
    Env, OfTracker(name) -> env_name(name, tracker_ending)
    InToml, Gate -> "gate"
    InToml, ModelFolder -> "model_folder"
    InToml, OfStack(stack, setting) ->
      toml_name(setting) <> " for the stack " <> stack
    InToml, OfTracker(name) ->
      tracker_command_name <> " for the tracker " <> name
  }
}

/// The name of the list of the trackers, in the words of the file.
pub fn trackers_name(env: Settings) -> String {
  case env.format {
    Env -> "TRACKERS"
    InToml -> "[[" <> trackers_list <> "]]"
  }
}

/// The name of a setting of a stack or of a tracker in tools/settings.env:
/// its name in capitals, "_" for "-", then "_" and the ending.
pub fn env_name(name: String, ending: String) -> String {
  string.uppercase(string.replace(name, "-", "_")) <> "_" <> ending
}

fn ending(setting: StackSetting) -> String {
  case setting {
    Folder -> "DIR"
    SpecFiles -> "SPEC_FILES"
    FeatureId -> "FEATURE_ID"
    Adapter -> "ADAPTER"
    Install -> "INSTALL"
    Root -> "ROOT"
  }
}

fn toml_name(setting: StackSetting) -> String {
  list.find(of_a_stack, fn(pair) { pair.1 == setting })
  |> result.map(fn(pair) { pair.0 })
  |> result.unwrap("")
}

/// A table of a stack, as text of emrys.toml: its name, then each setting
/// that has a value.
pub fn stack_table(
  name: String,
  values: List(#(StackSetting, String)),
) -> String {
  list.flatten([
    ["[[" <> stacks_list <> "]]", "name = " <> toml_text(name)],
    list.map(values, fn(pair) {
      toml_name(pair.0) <> " = " <> toml_text(pair.1)
    }),
  ])
  |> string.join("\n")
}

/// Each setting of a stack, in the order of a table.
pub const stack_settings = [Folder, SpecFiles, FeatureId, Adapter, Install, Root]

/// A text, as a value of TOML: between "'" when it has none, where each
/// letter stays as it is.
fn toml_text(text: String) -> String {
  case string.contains(text, "'") {
    False -> "'" <> text <> "'"
    True ->
      "\""
      <> text
      |> string.replace("\\", "\\\\")
      |> string.replace("\"", "\\\"")
      <> "\""
  }
}

/// The names of the stacks, in their order, or none when the settings do not
/// list them.
pub fn stack_names(env: Settings) -> Option(List(String)) {
  case env.format {
    Env ->
      case words(value(env, "STACKS") |> result.unwrap("")) {
        [] -> None
        names -> Some(names)
      }
    InToml -> option.map(env.stacks, list.map(_, fn(table) { table.name }))
  }
}

/// A setting of a stack, or none.
pub fn of_stack(
  env: Settings,
  stack: String,
  setting: StackSetting,
) -> Result(String, Nil) {
  case env.format {
    Env -> value(env, env_name(stack, ending(setting)))
    InToml -> in_table(option.unwrap(env.stacks, []), stack, ending(setting))
  }
}

/// The names of the trackers, in their order.
pub fn tracker_names(env: Settings) -> List(String) {
  case env.format {
    Env -> words(value(env, "TRACKERS") |> result.unwrap(""))
    InToml -> list.map(env.trackers, fn(table) { table.name })
  }
}

/// The words of the command of a tracker, or none.
pub fn tracker_command(env: Settings, name: String) -> List(String) {
  case env.format {
    Env -> command(env, env_name(name, tracker_ending))
    InToml ->
      in_table(env.trackers, name, tracker_ending)
      |> result.unwrap("")
      |> words
  }
}

fn in_table(
  tables: List(Table),
  name: String,
  ending: String,
) -> Result(String, Nil) {
  use table <- result.try(list.find(tables, fn(table) { table.name == name }))
  list.key_find(table.values, ending)
}

/// The folder of the architecture model, or none.
pub fn model_folder(env: Settings) -> Result(String, Nil) {
  value(env, "MODEL_DIR")
}

/// The stack whose adapter gives the page of the tests, or none.
pub fn tests_stack(env: Settings) -> Result(String, Nil) {
  value(env, "TESTS_STACK")
}

/// The words of the command of the gate, or none.
pub fn gate(env: Settings) -> List(String) {
  command(env, "GATE")
}

/// The largest number of features with the horizon "now". 3 with no value.
pub fn now_limit(env: Settings) -> Int {
  number(env, "NOW_LIMIT", 3)
}

/// The largest number of briefs in the folder of the briefs, or no limit
/// with no value.
pub fn brief_limit(env: Settings) -> Option(Int) {
  value(env, "BRIEF_LIMIT") |> result.try(int.parse) |> option.from_result
}

/// The largest load of a brief before a warning. 20 with no value.
pub fn po_load_limit(env: Settings) -> Int {
  number(env, "PO_LOAD_LIMIT", 20)
}

/// The settings ask emrys to create the ticket of a brief. The module issue
/// says if the ticket system allows it.
pub fn create_tickets(env: Settings) -> Bool {
  value(env, "CREATE_TICKETS") == Ok("yes")
}

/// The status that emrys sets on an issue that it creates, as the team
/// wrote it, or none.
pub fn first_ticket_status(env: Settings) -> Option(String) {
  text_or_none(env, "FIRST_TICKET_STATUS")
}

/// The name of the ticket system of the team, as it is written, or none.
/// The module ticket_words gives its meaning.
pub fn ticket_system(env: Settings) -> Option(String) {
  text_or_none(env, "TICKET_SYSTEM")
}

/// The state that the merge of a planning pull request gives the ticket of
/// its brief, or none.
pub fn planning_ticket_state(env: Settings) -> Option(String) {
  text_or_none(env, "PLANNING_TICKET_STATE")
}

/// The state that the merge of an implementation pull request gives the
/// ticket of its brief, or none.
pub fn implementation_ticket_state(env: Settings) -> Option(String) {
  text_or_none(env, "IMPLEMENTATION_TICKET_STATE")
}

fn text_or_none(env: Settings, name: String) -> Option(String) {
  case value(env, name) |> result.map(string.trim) {
    Ok("") | Error(Nil) -> None
    Ok(text) -> Some(text)
  }
}

/// Each brief needs a ticket from the status "proposed".
pub fn require_ticket(env: Settings) -> Bool {
  value(env, "REQUIRE_TICKET") == Ok("yes")
}

/// A close compares the contract changes of the brief with the code.
pub fn contract_compare(env: Settings) -> Bool {
  value(env, "CONTRACT_COMPARE") == Ok("yes")
}

/// A person merges pull requests, and emrys does not.
pub fn pull_requests(env: Settings) -> Bool {
  value(env, "PULL_REQUESTS") == Ok("yes")
}

/// emrys names a draft pull request when a planning and an implementation
/// start (feature draft-pull-requests). Only where a person merges pull
/// requests.
pub fn draft_pull_requests(env: Settings) -> Bool {
  pull_requests(env) && value(env, "DRAFT_PULL_REQUESTS") == Ok("yes")
}

/// emrys pushes the branches of a decision to the remote of main (engine
/// record 0036).
pub fn hand_off(env: Settings) -> Bool {
  value(env, "HAND_OFF") == Ok("yes")
}

/// A branch of a brief, in the folder of the branches of the root, if the
/// settings name one: `samples/demo` and `plan/x` give `samples/demo/plan/x`.
pub fn branch_in_folder(env: Settings, branch: String) -> String {
  in_folder(branch_prefix(env), branch)
}

/// A branch in a folder of branches, or the branch with no folder.
pub fn in_folder(prefix: Option(String), branch: String) -> String {
  case prefix {
    None -> branch
    Some(folder) -> folder <> "/" <> branch
  }
}

/// The folder of the branches of the briefs, with no "/" at its end, or
/// none. emrys does not check the name: git checks a branch.
pub fn branch_prefix(env: Settings) -> Option(String) {
  case value(env, "BRANCH_PREFIX") |> result.map(without_end_slashes) {
    Ok("") | Error(Nil) -> None
    Ok(prefix) -> Some(prefix)
  }
}

fn without_end_slashes(text: String) -> String {
  case string.ends_with(text, "/") {
    True -> text |> string.drop_end(1) |> without_end_slashes
    False -> text
  }
}

/// The words of the command of a setting with this name of
/// tools/settings.env, or none.
pub fn command(env: Settings, name: String) -> List(String) {
  value(env, name) |> result.unwrap("") |> words
}

/// The words of a text: its parts between spaces.
pub fn words(text: String) -> List(String) {
  string.split(text, " ") |> list.filter(fn(word) { word != "" })
}

fn number(env: Settings, name: String, other: Int) -> Int {
  value(env, name) |> result.try(int.parse) |> result.unwrap(other)
}

/// The last value with this name of tools/settings.env, with no quotes
/// around it. A setting of a table of emrys.toml is not found here.
pub fn value(env: Settings, name: String) -> Result(String, Nil) {
  list.filter_map(env.lines, fn(line) {
    case line {
      #(found, value) if found == name -> Ok(value)
      _ -> Error(Nil)
    }
  })
  |> list.last
}

fn without_quotes(value: String) -> String {
  let value = string.trim(value)
  case quoted(value, "'") || quoted(value, "\"") {
    True -> value |> string.drop_start(1) |> string.drop_end(1)
    False -> value
  }
}

fn quoted(value: String, quote: String) -> Bool {
  string.length(value) >= 2
  && string.starts_with(value, quote)
  && string.ends_with(value, quote)
}

// The migration of tools/settings.env to emrys.toml

/// Why a text of tools/settings.env cannot become emrys.toml.
pub type MigrationFault {
  /// A line whose name is not a setting of emrys, or of a stack or a tracker
  /// that the file lists.
  NotASetting(name: String)
  /// The old format reads this value as the default, with no word.
  EnvNotANumber(name: String, value: String)
  /// The old format reads this value as "no", with no word.
  EnvNotYesOrNo(name: String, value: String)
}

/// The words of a fault of the migration, as a person reads them.
pub fn describe_migration_fault(fault: MigrationFault) -> String {
  path
  <> ": "
  <> case fault {
    NotASetting(name) ->
      "emrys does not know \""
      <> name
      <> "\". Correct the name, or delete the line."
    EnvNotANumber(name, value) ->
      name <> " is \"" <> value <> "\". Write a number."
    EnvNotYesOrNo(name, value) ->
      name <> " is \"" <> value <> "\". Write yes or no."
  }
}

/// The text of emrys.toml that gives the settings of this text of
/// tools/settings.env, or each fault of the text. A note and a setting with
/// no value are left out, and a name keeps its last value.
pub fn to_toml(env_text: String) -> Result(String, List(MigrationFault)) {
  let lines = setting_lines(env_text)
  let value = fn(name) {
    case list.key_find(list.reverse(lines), name) {
      Ok("") | Error(Nil) -> Error(Nil)
      Ok(value) -> Ok(value)
    }
  }
  let listed = fn(name) { value(name) |> result.map(words) }
  let stack_values = fn(stack) {
    list.filter_map(stack_settings, fn(setting) {
      value(env_name(stack, ending(setting)))
      |> result.map(fn(value) { #(setting, value) })
    })
  }
  // With no list, the stacks are engine and client: a setting of one of the
  // two keeps the two.
  let default_stacks = ["engine", "client"]
  let stacks = case listed("STACKS") {
    Ok(names) -> names
    Error(Nil) ->
      case list.any(default_stacks, fn(stack) { stack_values(stack) != [] }) {
        True -> default_stacks
        False -> []
      }
  }
  let trackers = listed("TRACKERS") |> result.unwrap([])
  let known =
    list.flatten([
      ["STACKS", "TRACKERS"],
      list.map(plain, fn(setting) { setting.1 }),
      list.flat_map(
        case stacks {
          [] -> default_stacks
          _ -> stacks
        },
        fn(stack) {
          list.map(stack_settings, fn(setting) {
            env_name(stack, ending(setting))
          })
        },
      ),
      list.map(trackers, env_name(_, tracker_ending)),
    ])
  let unknown =
    list.map(lines, fn(line) { line.0 })
    |> list.unique
    |> list.filter(fn(name) { !list.contains(known, name) })
    |> list.map(NotASetting)
  let written =
    list.filter_map(plain, fn(setting) {
      let #(name, old, kind) = setting
      value(old)
      |> result.map(fn(value) {
        case kind {
          OneText -> Ok(name <> " = " <> toml_text(value))
          Number ->
            case int.parse(value) {
              Ok(number) -> Ok(name <> " = " <> int.to_string(number))
              Error(Nil) -> Error(EnvNotANumber(old, value))
            }
          YesOrNo ->
            case value {
              "yes" -> Ok(name <> " = true")
              "no" -> Ok(name <> " = false")
              _ -> Error(EnvNotYesOrNo(old, value))
            }
        }
      })
    })
  let #(plain_lines, wrong) = result.partition(written)
  case list.append(unknown, list.reverse(wrong)) {
    [] ->
      Ok(
        list.flatten([
          case plain_lines {
            [] -> []
            _ -> [string.join(list.reverse(plain_lines), "\n")]
          },
          list.map(stacks, fn(stack) { stack_table(stack, stack_values(stack)) }),
          list.map(trackers, fn(tracker) {
            list.flatten([
              ["[[" <> trackers_list <> "]]", "name = " <> toml_text(tracker)],
              case value(env_name(tracker, tracker_ending)) {
                Ok(command) -> [
                  tracker_command_name <> " = " <> toml_text(command),
                ]
                Error(Nil) -> []
              },
            ])
            |> string.join("\n")
          }),
        ])
        |> string.join("\n\n")
        |> fn(text) {
          case text {
            "" -> ""
            _ -> text <> "\n"
          }
        },
      )
    faults -> Error(faults)
  }
}

/// Each line of a text of tools/settings.env that is not a note: its name
/// and its value. A line with no "=" is a name with no value.
fn setting_lines(text: String) -> List(#(String, String)) {
  string.replace(text, "\r\n", "\n")
  |> string.replace("\u{FEFF}", "")
  |> string.split("\n")
  |> list.map(string.trim)
  |> list.filter(fn(line) { line != "" && !string.starts_with(line, "#") })
  |> list.map(fn(line) {
    case string.split_once(line, "=") {
      Ok(#(name, value)) -> #(string.trim(name), without_quotes(value))
      Error(Nil) -> #(line, "")
    }
  })
}
