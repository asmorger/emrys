//// The specification files: which files they are, and the check of the
//// feature id that each one carries.

import emrys/document
import emrys/feature_map
import emrys/paths.{type Paths}
import emrys/settings.{type Settings}
import emrys/stacks
import gleam/int
import gleam/list
import gleam/result
import gleam/string

/// A folder, the pattern of the file names in it, and the form of the feature
/// id in those files, with the mark {id} (engine record 0019).
pub type Place {
  Place(folder: String, pattern: String, form: String)
}

/// The form of the feature id of a stack with no setting.
pub const default_form = stacks.default_form

const left_out = [
  "node_modules", "bin", "obj", "reports", "test-results", "dist",
]

/// The name in a path of a folder that emrys does not read, if it has one.
pub fn left_out_name(folder: String) -> Result(String, Nil) {
  string.split(folder, "/") |> list.find(list.contains(left_out, _))
}

/// The feature id of the example that a template of a stack writes.
const example_id = "example"

/// The places of the stacks of the settings, in their order (engine record
/// 0020).
pub fn places(env: Settings) -> List(Place) {
  stacks.all(env)
  |> list.map(fn(stack) { Place(stack.folder, stack.pattern, stack.form) })
}

/// The specification files of all places, in the order of their paths.
pub fn files(
  places: List(Place),
  list_folder: fn(String) -> List(String),
) -> List(String) {
  list.flat_map(places, fn(place) {
    list_folder(place.folder) |> list.filter(is_specification(_, place.pattern))
  })
  |> list.sort(string.compare)
}

/// The form of the feature id in this file: the form of the first place that
/// holds it.
pub fn form_of(places: List(Place), path: String) -> String {
  list.find(places, fn(place) {
    string.starts_with(path, place.folder <> "/")
    && is_specification(path, place.pattern)
  })
  |> result.map(fn(place) { place.form })
  |> result.unwrap(default_form)
}

fn is_specification(path: String, pattern: String) -> Bool {
  case string.split(path, "/") |> list.reverse {
    [] -> False
    [name, ..folders] ->
      matches(name, pattern) && !list.any(folders, list.contains(left_out, _))
  }
}

/// A pattern has text and the sign "*", which is any text.
pub fn matches(name: String, pattern: String) -> Bool {
  case string.split(pattern, "*") {
    [whole] -> name == whole
    [start, ..rest] ->
      string.starts_with(name, start)
      && matches_rest(string.drop_start(name, string.length(start)), rest)
    [] -> False
  }
}

fn matches_rest(name: String, parts: List(String)) -> Bool {
  case parts {
    [] -> name == ""
    [end] -> string.ends_with(name, end)
    ["", ..rest] -> matches_rest(name, rest)
    [part, ..rest] ->
      case string.split_once(name, part) {
        Ok(#(_, after)) -> matches_rest(after, rest)
        Error(Nil) -> False
      }
  }
}

/// Each line with this word, as file:line:text, with case ignored.
pub fn search(path: String, text: String, word: String) -> List(String) {
  let word = string.lowercase(word)
  document.lines(text)
  |> list.index_map(fn(line, index) { #(index + 1, line) })
  |> list.filter(fn(line) { string.contains(string.lowercase(line.1), word) })
  |> list.map(fn(line) { path <> ":" <> int.to_string(line.0) <> ":" <> line.1 })
}

/// The text carries this feature id, in this form. A form with no {id} is the
/// text before the id.
pub fn carries(text: String, form: String, id: String) -> Bool {
  let wanted = case string.split_once(form, "{id}") {
    Ok(#(before, after)) -> before <> id <> after
    Error(Nil) -> form <> id
  }
  string.contains(text, wanted)
}

/// The file is the example of a template: it carries the id "example".
pub fn is_example(text: String, form: String) -> Bool {
  carries(text, form, example_id)
}

/// What the check says of the example of a template, while the map has no
/// feature whose id the example can carry.
pub fn waiting_example(paths: Paths, path: String) -> String {
  path
  <> " is the example of a template. It waits for the first feature of "
  <> feature_map.path(paths)
  <> ": then give it the id of a feature, or delete it."
}

/// The fault of a file that carries no feature id of the map.
pub fn faults(
  paths: Paths,
  path: String,
  text: String,
  form: String,
  ids: List(String),
) -> List(String) {
  case list.any(ids, carries(text, form, _)) {
    True -> []
    False -> [
      path
      <> " carries no feature id of "
      <> feature_map.path(paths)
      <> ". Add the id of its feature, in the form that the stack records give.",
    ]
  }
}
