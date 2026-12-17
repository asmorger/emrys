//// The foundation checklist: the tasks of the foundation of a repository, at
//// two levels, the standards of each stack and the layers of the project
//// (feature foundation, engine record 0033). emrys reads the ending of each
//// item, and checks no claim of an item (engine record 0011).

import emrys/document
import emrys/feature_work
import emrys/files.{type Files}
import emrys/paths.{type Paths}
import emrys/record
import emrys/report.{type Said, Text, ToDo, Warned}
import emrys/settings
import emrys/stacks
import gleam/int
import gleam/list
import gleam/result
import gleam/string

/// The folder of the checklists, in the folder of the documents.
pub fn folder(paths: Paths) -> String {
  paths.docs(paths, "foundation")
}

pub const project = "project"

const project_template = "foundation-project.md"

const stack_template = "foundation-stack.md"

const heading = "Items"

/// The ending of an item, from the last cell of its row.
pub type Ending {
  /// "record <level> <number>": a record holds the decision.
  InRecord(level: String, number: Int)
  /// "done: <where>".
  Done(where: String)
  /// "not needed: <reason>".
  NotNeeded(reason: String)
  /// "later: <reason>".
  Later(reason: String)
  /// An empty cell: still to do.
  NoEnding
  /// A text that is none of the forms.
  NotAnEnding(text: String)
}

pub type Item {
  Item(name: String, ending: Ending)
}

/// A level of the checklists: the project, or a stack of the settings.
pub type Level {
  Project
  Stack(name: String)
}

/// A checklist, read once.
pub opaque type Checklist {
  Checklist(path: String, items: List(Item))
}

pub fn parse(path: String, text: String) -> Checklist {
  let items =
    document.section(text, heading)
    |> document.rows
    |> list.filter_map(fn(row) {
      case document.cell_text(row, 1) {
        "" -> Error(Nil)
        "<" <> _ -> Error(Nil)
        name ->
          Ok(Item(name, ending(document.cell_text(row, list.length(row) - 2))))
      }
    })
  Checklist(path, items)
}

pub fn items(checklist: Checklist) -> List(Item) {
  checklist.items
}

pub fn path(checklist: Checklist) -> String {
  checklist.path
}

fn ending(text: String) -> Ending {
  let reason = fn(rest, make) {
    case string.trim(rest) {
      "" -> NotAnEnding(text)
      reason -> make(reason)
    }
  }
  case text {
    "" -> NoEnding
    "record " <> rest ->
      case
        string.split(string.trim(rest), " ") |> list.filter(fn(w) { w != "" })
      {
        [level, number] ->
          case int.parse(number) {
            Ok(n) if n > 0 -> InRecord(level, n)
            _ -> NotAnEnding(text)
          }
        _ -> NotAnEnding(text)
      }
    "done:" <> rest -> reason(rest, Done)
    "not needed:" <> rest -> reason(rest, NotNeeded)
    "later:" <> rest -> reason(rest, Later)
    _ -> NotAnEnding(text)
  }
}

/// The text of an ending, as the checklist writes it.
pub fn ending_text(ending: Ending) -> String {
  case ending {
    InRecord(level, number) ->
      "record " <> level <> " " <> record.four_digits(number)
    Done(where) -> "done: " <> where
    NotNeeded(reason) -> "not needed: " <> reason
    Later(reason) -> "later: " <> reason
    NoEnding -> ""
    NotAnEnding(text) -> text
  }
}

// The levels

/// The levels of this repository: each stack of the settings, then the
/// project.
pub fn levels(files: Files) -> List(Level) {
  list.append(list.map(feature_work.stack_levels(settings.read(files)), Stack), [
    Project,
  ])
}

fn level_name(level: Level) -> String {
  case level {
    Project -> project
    Stack(name) -> name
  }
}

fn level_of(files: Files, word: String) -> Result(Level, Nil) {
  list.find(levels(files), fn(level) { level_name(level) == word })
}

fn path_of(paths: Paths, level: Level) -> String {
  folder(paths) <> "/" <> level_name(level) <> ".md"
}

fn title(level: Level) -> String {
  case level {
    Project -> "The layers of the project"
    Stack(name) -> "The standards of the stack " <> name
  }
}

/// The refusal of a word that is not a level, with the levels of this
/// repository.
pub fn not_a_level(files: Files, word: String) -> String {
  let stacks = case feature_work.stack_levels(settings.read(files)) {
    [] -> ". " <> stacks.none_named <> "."
    names -> ", or a stack: " <> or_list(names) <> "."
  }
  "\"" <> word <> "\" is not a stack here. Use " <> project <> stacks
}

/// The levels as a person reads them: the project first, then the stacks.
fn level_words(files: Files) -> String {
  and_list([project, ..feature_work.stack_levels(settings.read(files))])
}

fn and_list(words: List(String)) -> String {
  case list.reverse(words) {
    [] -> ""
    [one] -> one
    [last, ..before] ->
      string.join(list.reverse(before), ", ") <> " and " <> last
  }
}

fn or_list(words: List(String)) -> String {
  case list.reverse(words) {
    [] -> ""
    [one] -> one
    [last, ..before] ->
      string.join(list.reverse(before), ", ") <> " or " <> last
  }
}

// foundation new

/// What `emrys foundation new` does with a word.
pub type New {
  /// The word is not a level: a refusal.
  NotALevel(text: String)
  /// The file to write, or the fault that stops it.
  New(Result(#(String, String), String))
}

pub fn new(files: Files, word: String) -> New {
  case level_of(files, word) {
    Error(Nil) -> NotALevel(not_a_level(files, word))
    Ok(level) -> New(new_of_level(files, level))
  }
}

fn new_of_level(
  files: Files,
  level: Level,
) -> Result(#(String, String), String) {
  let paths = paths.read(files)
  let path = path_of(paths, level)
  let template =
    paths.templates(paths, case level {
      Project -> project_template
      Stack(_) -> stack_template
    })
  use <- require(result.is_error(files.read(path)), path <> " exists already.")
  use text <- result.map(
    files.read(template)
    |> result.replace_error(
      template
      <> " does not exist. emrys init writes it in a new root: copy it from there.",
    ),
  )
  case level {
    Project -> #(path, text)
    Stack(name) -> #(
      path,
      document.with_title(
        text,
        "Foundation: the standards of the stack " <> name,
      ),
    )
  }
}

fn require(
  right: Bool,
  fault: String,
  then: fn() -> Result(a, String),
) -> Result(a, String) {
  case right {
    True -> then()
    False -> Error(fault)
  }
}

// Reading the folder

/// A file of the folder: a checklist of a level, or a file that is not one.
type Found {
  OfLevel(level: Level, checklist: Checklist)
  NotOfALevel(path: String)
}

/// The checklists, in the order of the levels, then each other file.
fn found(files: Files) -> List(Found) {
  let places = paths.read(files)
  let paths = files.in_folder(files, folder(places))
  let of_levels =
    list.filter_map(levels(files), fn(level) {
      let path = path_of(places, level)
      case list.contains(paths, path) {
        True ->
          Ok(OfLevel(level, parse(path, files.read(path) |> result.unwrap(""))))
        False -> Error(Nil)
      }
    })
  let known = list.map(levels(files), path_of(places, _))
  let others =
    list.filter(paths, fn(path) { !list.contains(known, path) })
    |> list.map(NotOfALevel)
  list.append(of_levels, others)
}

/// The folder has a checklist, or another file.
pub fn exists(files: Files) -> Bool {
  files.in_folder(files, folder(paths.read(files))) != []
}

// foundation list

/// Each item of each level, with its ending, under the title of its level.
pub fn list_lines(files: Files) -> List(Said) {
  case found(files) {
    [] -> [
      Text(
        "No foundation checklist yet. Start one with: emrys foundation new <stack>",
      ),
    ]
    found ->
      list.flat_map(found, fn(found) {
        case found {
          OfLevel(level:, checklist:) -> [
            Text(title(level)),
            ..list.map(checklist.items, item_line)
          ]
          NotOfALevel(path) -> [ToDo(not_of_a_level(files, path))]
        }
      })
  }
}

fn item_line(item: Item) -> Said {
  case item.ending {
    NoEnding -> ToDo(item.name)
    Later(_) -> Warned(item.name <> ": " <> ending_text(item.ending))
    NotAnEnding(_) -> ToDo(item.name <> ": " <> ending_text(item.ending))
    InRecord(..) | Done(_) | NotNeeded(_) ->
      report.Done(item.name <> ": " <> ending_text(item.ending))
  }
}

fn not_of_a_level(files: Files, path: String) -> String {
  path
  <> " is not the checklist of a level here. The levels are "
  <> level_words(files)
  <> "."
}

// emrys ready

/// What `emrys ready` says of the checklists.
pub type Condition {
  Complete(text: String)
  Open(text: String)
  Warning(text: String)
}

/// The conditions of the checklists, for `emrys ready`. No file gives none.
pub fn conditions(files: Files) -> List(Condition) {
  list.flat_map(found(files), fn(found) {
    case found {
      NotOfALevel(path) -> [Open(not_of_a_level(files, path))]
      OfLevel(checklist:, ..) -> checklist_conditions(files, checklist)
    }
  })
}

fn checklist_conditions(files: Files, checklist: Checklist) -> List(Condition) {
  let path = checklist.path
  let total = int.to_string(list.length(checklist.items))
  let of_items =
    list.filter_map(checklist.items, fn(item) {
      item_condition(files, path, item)
    })
  let open = list.count(checklist.items, fn(item) { item.ending == NoEnding })
  let later =
    list.count(checklist.items, fn(item) {
      case item.ending {
        Later(_) -> True
        _ -> False
      }
    })
  let summary =
    list.flatten([
      case open {
        0 -> []
        _ -> [
          Open(
            path
            <> ": "
            <> int.to_string(open)
            <> " of "
            <> total
            <> " item(s) have no ending. See them with: emrys foundation list",
          ),
        ]
      },
      case later {
        0 -> []
        _ -> [
          Warning(
            path
            <> ": "
            <> int.to_string(later)
            <> " of "
            <> total
            <> " item(s) wait for later.",
          ),
        ]
      },
    ])
  let has_open_item =
    list.any(of_items, fn(condition) {
      case condition {
        Open(_) -> True
        Complete(_) | Warning(_) -> False
      }
    })
  case summary, has_open_item {
    [], False ->
      list.append(of_items, [
        Complete(path <> ": " <> total <> " item(s), each with an ending"),
      ])
    _, _ -> list.append(of_items, summary)
  }
}

/// The condition of one item, when it has one: a wrong form, or a record
/// that does not exist or is not accepted.
fn item_condition(
  files: Files,
  path: String,
  item: Item,
) -> Result(Condition, Nil) {
  let named = fn(level, number) {
    path
    <> ": \""
    <> item.name
    <> "\" names the "
    <> level
    <> " record "
    <> record.four_digits(number)
  }
  case item.ending {
    NotAnEnding(text) ->
      Ok(Open(
        path
        <> ": \""
        <> item.name
        <> "\" has the ending \""
        <> text
        <> "\". An ending is \"record <level> <number>\", \"done: <where>\", \"not needed: <reason>\" or \"later: <reason>\".",
      ))
    InRecord(level, number) ->
      case record_text(files, level, number) {
        Error(Nil) ->
          Ok(Open(named(level, number) <> ", which does not exist."))
        Ok(text) ->
          case record.status(text) {
            Ok(record.Accepted) -> Error(Nil)
            Ok(record.Proposed) ->
              Ok(Warning(
                named(level, number)
                <> ", which is proposed. "
                <> who_accepts(level)
                <> " accepts it.",
              ))
            Ok(record.Superseded(by)) ->
              Ok(Open(
                named(level, number)
                <> ", which is superseded by "
                <> by
                <> ". Name the record that holds the decision now.",
              ))
            Error(_) ->
              Ok(Open(
                named(level, number)
                <> ", which has no status. Run: emrys record check",
              ))
          }
      }
    Done(_) | NotNeeded(_) | Later(_) | NoEnding -> Error(Nil)
  }
}

fn who_accepts(level: String) -> String {
  case level {
    "product" -> "The Product Owner"
    _ -> "The architect"
  }
}

/// The text of the record of a level with this number.
fn record_text(
  files: Files,
  level: String,
  number: Int,
) -> Result(String, Nil) {
  files.in_folder(files, record.folder(paths.read(files)) <> "/" <> level)
  |> list.find(fn(path) { record.number(path) == Ok(number) })
  |> result.try(files.read)
}
