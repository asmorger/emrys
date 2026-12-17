//// A new record of a branch whose number a record of main has: at the join
//// with main, it gets the next number of its folder. The decision is a pure
//// function, and the acts are values that the advance does.

import emrys/record
import gleam/int
import gleam/list
import gleam/result
import gleam/string

/// A record that gets a new number: its old path and its new path.
pub type Renumber {
  Renumber(from: String, to: String, old: Int, new: Int)
}

/// The decision, from the new records of the branch and the records of a
/// folder. A new record gets a number when a record of its folder that is
/// not new has its number. The new numbers come in the order of the old
/// paths, each one higher than each number of the folder.
pub fn plan(
  added: List(String),
  in_folder: fn(String) -> List(String),
) -> List(Renumber) {
  let #(_, found) =
    list.sort(added, string.compare)
    |> list.fold(#([], []), fn(state, path) {
      let #(given, found) = state
      let folder = folder_of(path)
      let records = in_folder(folder)
      let of_main =
        list.filter(records, fn(other) { !list.contains(added, other) })
      case record.number(path) {
        Error(Nil) -> state
        Ok(old) ->
          case
            list.any(of_main, fn(other) { record.number(other) == Ok(old) })
          {
            False -> state
            True -> {
              let highest =
                list.filter_map(records, record.number)
                |> list.fold(0, int.max)
              let new =
                list.filter(given, fn(each: #(String, Int)) { each.0 == folder })
                |> list.map(fn(each) { each.1 })
                |> list.fold(highest, int.max)
                |> int.add(1)
              #([#(folder, new), ..given], [
                Renumber(path, with_number(path, new), old, new),
                ..found
              ])
            }
          }
      }
    })
  list.reverse(found)
}

/// The folder of a path: the text before its last "/".
pub fn folder_of(path: String) -> String {
  string.split(path, "/")
  |> list.reverse
  |> list.drop(1)
  |> list.reverse
  |> string.join("/")
}

/// The name of the file of a path, with no ".md".
pub fn name_of(path: String) -> String {
  let name = string.split(path, "/") |> list.last |> result.unwrap(path)
  case string.ends_with(name, ".md") {
    True -> string.drop_end(name, 3)
    False -> name
  }
}

fn with_number(path: String, number: Int) -> String {
  let name = string.split(path, "/") |> list.last |> result.unwrap(path)
  let rest =
    string.split_once(name, "-")
    |> result.map(fn(parts) { parts.1 })
    |> result.unwrap(name)
  folder_of(path) <> "/" <> record.four_digits(number) <> "-" <> rest
}

/// The text of a file of the branch with each old path as its new path. The
/// title of a record that got a number has the new number.
pub fn written(path: String, text: String, all: List(Renumber)) -> String {
  let text =
    list.fold(all, text, fn(text, each) {
      string.replace(text, each.from, each.to)
    })
  case list.find(all, fn(each) { each.from == path }) {
    Error(Nil) -> text
    Ok(each) -> {
      let old = "# " <> record.four_digits(each.old) <> "."
      case string.starts_with(text, old) {
        True ->
          "# "
          <> record.four_digits(each.new)
          <> "."
          <> string.drop_start(text, string.length(old))
        False -> text
      }
    }
  }
}

/// The words that name a record by its number: "<level> record <number>"
/// for the product and a stack, and "<id>/<number>" for a feature or an
/// area.
pub fn words(each: Renumber) -> String {
  let number = record.four_digits(each.old)
  case string.split(folder_of(each.from), "/") |> list.reverse {
    [id, "features", ..] | [id, "areas", ..] -> id <> "/" <> number
    [level, ..] -> level <> " record " <> number
    [] -> number
  }
}

/// The lines of a text that have the words of a record that got a number:
/// the number of the line, the words, and the new number.
pub fn in_words(
  text: String,
  all: List(Renumber),
) -> List(#(Int, String, Int)) {
  string.split(text, "\n")
  |> list.index_map(fn(line, index) { #(index + 1, line) })
  |> list.flat_map(fn(numbered) {
    list.filter_map(all, fn(each) {
      case string.contains(numbered.1, words(each)) {
        True -> Ok(#(numbered.0, words(each), each.new))
        False -> Error(Nil)
      }
    })
  })
}

/// The message of the commit of the new numbers.
pub fn message(all: List(Renumber)) -> String {
  "Give "
  <> list.map(all, fn(each) {
    "the record "
    <> name_of(each.from)
    <> " the number "
    <> record.four_digits(each.new)
  })
  |> string.join(", and ")
}
