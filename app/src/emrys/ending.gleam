//// The ending of a line of a brief, which the skill emrys-close writes:
//// "(record: <path>)", "(spec: <name>)", "(test: <name>)" or "(expires)".

import gleam/list
import gleam/string

/// The end of an item: "(record: <path>)", "(spec: <name>)",
/// "(test: <name>)" or "(expires)".
pub type Ending {
  Record(path: String)
  Spec(name: String)
  Test(name: String)
  Expires(text: String)
  NoEnding
}

/// The ending of a line: the "( ... )" that closes at its end, with the
/// parentheses inside it in pairs, so that it can name a specification whose
/// sentence has parentheses. emrys takes the last "( ... )".
pub fn of(item: String) -> Ending {
  split(item).1
}

/// The text of a line before its ending, with no space at its end. A line
/// with no ending is the whole line.
pub fn without(item: String) -> String {
  split(item).0
}

fn split(item: String) -> #(String, Ending) {
  let item = string.trim_end(item)
  case string.ends_with(item, ")") {
    False -> #(item, NoEnding)
    True ->
      item
      |> string.drop_end(1)
      |> string.to_graphemes
      |> list.reverse
      |> opening([], 0, item)
  }
}

/// Reads back from the end to the "(" that opens the ending.
fn opening(
  back: List(String),
  inner: List(String),
  depth: Int,
  item: String,
) -> #(String, Ending) {
  case back {
    [] -> #(item, NoEnding)
    ["(", ..rest] if depth == 0 ->
      case of_words(string.concat(inner)) {
        NoEnding -> #(item, NoEnding)
        found -> #(
          rest |> list.reverse |> string.concat |> string.trim_end,
          found,
        )
      }
    ["(", ..rest] -> opening(rest, ["(", ..inner], depth - 1, item)
    [")", ..rest] -> opening(rest, [")", ..inner], depth + 1, item)
    [letter, ..rest] -> opening(rest, [letter, ..inner], depth, item)
  }
}

fn of_words(inner: String) -> Ending {
  let word = leading_letters(string.to_graphemes(inner), "")
  let rest = string.drop_start(inner, string.length(word))
  let value = case rest {
    ":" <> value -> string.trim(value)
    value -> string.trim(value)
  }
  case word, value {
    // The old form.
    "record", "expires" -> Expires("")
    "record", path -> Record(path)
    "spec", name -> Spec(name)
    "test", name -> Test(name)
    "expires", text -> Expires(text)
    _, _ -> NoEnding
  }
}

fn leading_letters(graphemes: List(String), found: String) -> String {
  case graphemes {
    [letter, ..rest] ->
      case string.contains("abcdefghijklmnopqrstuvwxyz", letter) {
        True -> leading_letters(rest, found <> letter)
        False -> found
      }
    [] -> found
  }
}
