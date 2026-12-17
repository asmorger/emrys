//// `emrys stack new <name> <template>`: write the files of a template and
//// the settings of a new stack (engine record 0039). After that, the files
//// belong to the team: emrys does not read or update them.

import emrys/files.{type Files}
import emrys/paths.{type Paths}
import emrys/report.{type Said, Done, Failed, Text}
import emrys/settings
import emrys/stack_templates.{type Template}
import emrys/stacks
import gleam/list
import gleam/result
import gleam/string

/// What `stack new` does, from the settings and the files that exist.
pub type Plan {
  /// emrys has no template with this word.
  NoTemplate(word: String)
  /// The name cannot be the name of a stack.
  BadName(name: String)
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

/// The decision. `exists` says if a file is at a path; `settings` is the
/// text of the settings, "" with no file.
pub fn plan(
  settings_text: String,
  exists: fn(String) -> Bool,
  name: String,
  word: String,
  today: String,
) -> Plan {
  decide(
    settings.parse(settings_text),
    paths.at_root(),
    with_stack(settings_text, name, _),
    exists,
    name,
    word,
    today,
  )
}

/// The decision for a repository with emrys.toml, whose text this is.
pub fn plan_in_toml(
  toml_text: String,
  exists: fn(String) -> Bool,
  name: String,
  word: String,
  today: String,
) -> Plan {
  decide(
    settings.parse_toml(toml_text),
    paths.of(settings.parse_toml(toml_text)),
    with_stack_in_toml(toml_text, name, _),
    exists,
    name,
    word,
    today,
  )
}

fn decide(
  env: settings.Settings,
  places: Paths,
  new_settings: fn(Template) -> String,
  exists: fn(String) -> Bool,
  name: String,
  word: String,
  today: String,
) -> Plan {
  case stack_templates.parse(word) {
    Error(Nil) -> NoTemplate(word)
    Ok(template) ->
      case is_a_name(name), list.contains(stacks.names(env), name) {
        False, _ -> BadName(name)
        True, True -> StackExists(name)
        True, False -> {
          // A template names the folders at the root: each path and each text
          // gets the places of this repository (engine record 0046).
          let written =
            stack_templates.files(template, name, today)
            |> list.map(fn(file) {
              #(paths.in_text(places, file.0), paths.in_text(places, file.1))
            })
          case list.find(written, fn(file) { exists(file.0) }) {
            Ok(#(path, _)) -> FileExists(path)
            Error(Nil) ->
              Add(written, new_settings(template), next(places, template, name))
          }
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

/// The settings with the stack: its name in STACKS, and the block of its
/// template at the end. A line STACKS of the team gets the name in its
/// place; with none, the block names each stack.
pub fn with_stack(text: String, name: String, template: Template) -> String {
  let names = list.append(stacks.names(settings.parse(text)), [name])
  let line = "STACKS='" <> string.join(names, " ") <> "'"
  let lines = string.split(string.replace(text, "\r\n", "\n"), "\n")
  let last =
    list.index_fold(lines, Error(Nil), fn(found, one, index) {
      case string.starts_with(string.trim(one), "STACKS=") {
        True -> Ok(index)
        False -> found
      }
    })
  let block = string.split(stack_templates.settings(template, name), "\n")
  let #(comments, block) =
    list.split_while(block, fn(one) { string.starts_with(one, "#") })
  let #(lines, block) = case last {
    Ok(at) -> #(
      list.index_map(lines, fn(one, index) {
        case index == at {
          True -> line
          False -> one
        }
      }),
      list.flatten([comments, block]),
    )
    Error(Nil) -> #(lines, list.flatten([comments, [line], block]))
  }
  let before = case string.join(lines, "\n") {
    "" -> ""
    text ->
      case string.ends_with(text, "\n") {
        True -> text <> "\n"
        False -> text <> "\n\n"
      }
  }
  before <> string.join(block, "\n")
}

/// The text of emrys.toml with the stack: its table at the end, below the
/// notes of the template. A file that lists no stack gets a table for engine
/// and for client first, because the first table ends that default.
pub fn with_stack_in_toml(
  text: String,
  name: String,
  template: Template,
) -> String {
  let block =
    paths.in_text(
      paths.of(settings.parse_toml(text)),
      stack_templates.settings(template, name),
    )
  let of_template = settings.parse("STACKS=" <> name <> "\n" <> block)
  let values =
    list.filter_map(settings.stack_settings, fn(setting) {
      settings.of_stack(of_template, name, setting)
      |> result.map(fn(value) { #(setting, value) })
    })
  let notes =
    string.split(block, "\n")
    |> list.take_while(fn(one) { string.starts_with(one, "#") })
  let defaults = case stacks.listed(settings.parse_toml(text)) {
    True -> []
    False ->
      list.map(stacks.names(settings.parse_toml(text)), fn(known) {
        settings.stack_table(known, []) <> "\n"
      })
  }
  let before = case string.replace(text, "\r\n", "\n") {
    "" -> ""
    text ->
      case string.ends_with(text, "\n") {
        True -> text <> "\n"
        False -> text <> "\n\n"
      }
  }
  before
  <> string.join(
    list.flatten([
      defaults,
      [
        string.join(
          list.append(notes, [settings.stack_table(name, values)]),
          "\n",
        ),
      ],
    ]),
    "\n",
  )
  <> "\n"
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

pub fn run(files: Files, name: String, word: String) -> Ending {
  let exists = fn(path) { result.is_ok(files.read(path)) }
  let #(path, planned) = case files.read(settings.toml_path) {
    Ok(text) -> #(
      settings.toml_path,
      plan_in_toml(text, exists, name, word, files.today()),
    )
    Error(Nil) -> #(
      settings.path,
      plan(
        files.read(settings.path) |> result.unwrap(""),
        exists,
        name,
        word,
        files.today(),
      ),
    )
  }
  case planned {
    NoTemplate(word) -> Refused(no_template(word))
    BadName(name) ->
      Refused(
        "A stack name has small letters, digits and \"-\", starts with a letter, and is not product, area or feature: "
        <> name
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
            #(path, new, "added the stack " <> name <> " to " <> path),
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
