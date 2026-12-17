//// `emrys stack new <name> <template>`: write the files of a template and
//// the settings of a new stack (engine record 0039). After that, the files
//// belong to the team: emrys does not read or update them.

import emrys/files.{type Files}
import emrys/paths.{type Paths}
import emrys/report.{type Said, Done, Failed, Text}
import emrys/settings
import emrys/specification
import emrys/stack_templates.{type New, type Template, New}
import emrys/stacks
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// What `stack new` does, from the settings and the files that exist.
pub type Plan {
  /// emrys has no template with this word.
  NoTemplate(word: String)
  /// The name cannot be the name of a stack.
  BadName(name: String)
  /// The folder of the project is not a folder of this repository.
  NotInTheRepository(folder: String)
  /// The folder has a quote, which ends a text of the settings or the
  /// adapter.
  QuoteInFolder(folder: String)
  /// emrys reads no specification below a folder with this name.
  NeverRead(folder: String, name: String)
  /// The settings already name the stack.
  StackExists(name: String)
  /// A file of the template is already at its place: it is the team's.
  FileExists(path: String)
  /// Write the files, then the new text of the settings.
  Add(files: List(#(String, String)), settings: String, next: String)
}

/// The levels of a record that are not a stack: a stack cannot have their
/// names (`stacks.levels`).
const other_levels = ["product", "area", "feature"]

/// The decision. `exists` says if a file is at a path; `text` is the text of
/// emrys.toml, "" with no file.
pub fn plan(
  text: String,
  exists: fn(String) -> Bool,
  name: String,
  word: String,
  folder: Option(String),
  today: String,
) -> Plan {
  let env = settings.parse(text)
  let places = paths.of(env)
  case stack_templates.parse(word) {
    Error(Nil) -> NoTemplate(word)
    Ok(template) ->
      case
        is_a_name(name),
        list.contains(stacks.names(env), name),
        project_folder(name, folder)
      {
        False, _, _ -> BadName(name)
        True, True, _ -> StackExists(name)
        True, False, Error(refused) -> refused
        True, False, Ok(folder) -> {
          let new = New(name, folder)
          let written = stack_templates.files(template, new, places, today)
          case list.find(written, fn(file) { exists(file.0) }) {
            Ok(#(path, _)) -> FileExists(path)
            Error(Nil) ->
              Add(
                written,
                with_stack(text, new, template),
                next(places, template, name),
              )
          }
        }
      }
  }
}

/// The folder of the project: the one that the person gives, or the default.
/// The refusal of a folder that cannot hold a project.
fn project_folder(name: String, given: Option(String)) -> Result(String, Plan) {
  case given {
    None -> Ok(stack_templates.default_folder(name))
    Some(text) -> {
      use folder <- result.try(
        settings.folder_of_the_repository(text)
        |> result.replace_error(NotInTheRepository(text)),
      )
      case
        list.any(["'", "\"", "`", "\n"], string.contains(folder, _)),
        specification.left_out_name(folder)
      {
        True, _ -> Error(QuoteInFolder(text))
        False, Ok(left_out) -> Error(NeverRead(text, left_out))
        False, Error(Nil) -> Ok(folder)
      }
    }
  }
}

/// Small letters, digits and "-", from a letter, and not another level of
/// a record.
fn is_a_name(name: String) -> Bool {
  case string.to_graphemes(name) {
    [first, ..rest] ->
      is_letter(first)
      && list.all(rest, fn(one) {
        is_letter(one) || is_digit(one) || one == "-"
      })
      && !list.contains(other_levels, name)
    [] -> False
  }
}

fn is_letter(one: String) -> Bool {
  string.contains("abcdefghijklmnopqrstuvwxyz", one)
}

fn is_digit(one: String) -> Bool {
  string.contains("0123456789", one)
}

/// The text of emrys.toml with the stack: the table of its template at the
/// end.
pub fn with_stack(text: String, new: New, template: Template) -> String {
  let env = settings.parse(text)
  let before = case string.replace(text, "\r\n", "\n") {
    "" -> ""
    text ->
      case string.ends_with(text, "\n") {
        True -> text <> "\n"
        False -> text <> "\n\n"
      }
  }
  let table = stack_templates.settings(template, new, paths.of(env))
  before <> table
}

fn next(places: Paths, template: Template, name: String) -> String {
  "Next: give "
  <> paths.in_text(places, stack_templates.prompt(name))
  <> " to an agent, which creates the "
  <> stack_templates.tool(template)
  <> " specification project. Then run: emrys ready"
}

/// How a run ends.
pub type Ending {
  Added(lines: List(Said))
  /// A fault: nothing is written, or the write stopped.
  NotAdded(lines: List(Said))
  /// The form of the words is wrong.
  Refused(text: String)
}

pub fn run(
  files: Files,
  name: String,
  word: String,
  folder: Option(String),
) -> Ending {
  let exists = fn(path) { result.is_ok(files.read(path)) }
  let text = files.read(settings.path) |> result.unwrap("")
  case plan(text, exists, name, word, folder, files.today()) {
    NoTemplate(word) -> Refused(no_template(word))
    BadName(name) ->
      Refused(
        "A stack name has small letters, digits and \"-\", starts with a letter, and is not product, area or feature: "
        <> name
        <> ".",
      )
    NotInTheRepository(folder) ->
      Refused(
        "The folder "
        <> folder
        <> " is not a folder of this repository. Give a path from the root.",
      )
    QuoteInFolder(folder) ->
      Refused("The folder of a stack cannot have a quote: " <> folder <> ".")
    NeverRead(folder:, name:) ->
      Refused(
        "emrys reads no specification in a folder with the name "
        <> name
        <> ". Choose another folder than "
        <> folder
        <> ".",
      )
    StackExists(name) ->
      NotAdded([Failed("The stack " <> name <> " exists. Choose another name.")])
    FileExists(path) ->
      NotAdded([Failed(path <> " exists. Move it, or choose another name.")])
    Add(files: written, settings: new, next:) -> {
      let writes =
        list.append(
          list.map(written, fn(file) { #(file.0, file.1, "wrote " <> file.0) }),
          [
            #(
              settings.path,
              new,
              "added the stack " <> name <> " to " <> settings.path,
            ),
          ],
        )
      case write_each(files, writes, []) {
        Ok(lines) -> Added(list.append(lines, [Text(next)]))
        Error(lines) -> NotAdded(lines)
      }
    }
  }
}

/// Write each file in order, and stop at the first that cannot be written.
fn write_each(
  files: Files,
  writes: List(#(String, String, String)),
  done: List(Said),
) -> Result(List(Said), List(Said)) {
  case writes {
    [] -> Ok(list.reverse(done))
    [#(path, text, said), ..rest] ->
      case files.write(path, text) {
        Ok(Nil) -> write_each(files, rest, [Done(said), ..done])
        Error(Nil) ->
          Error(list.reverse([Failed("could not write " <> path), ..done]))
      }
  }
}

/// The refusal of a template that emrys does not know.
pub fn no_template(word: String) -> String {
  "emrys has no template "
  <> word
  <> ". The templates are "
  <> names()
  <> ". A team can write the adapter of another tool: see the page Test adapters."
}

fn names() -> String {
  let words = list.map(stack_templates.all, stack_templates.word)
  case list.reverse(words) {
    [last, ..before] ->
      string.join(list.reverse(before), ", ") <> " and " <> last
    [] -> ""
  }
}
