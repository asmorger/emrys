//// The form of a document of the process: fields, and sections with a
//// heading. It knows no status and no section by name.

import gleam/list
import gleam/result
import gleam/string

/// The value of the first line "Key: value", or an empty text.
pub fn field(text: String, key: String) -> String {
  lines(text)
  |> list.find(string.starts_with(_, key <> ":"))
  |> result.map(string.drop_start(_, string.length(key) + 1))
  |> result.unwrap("")
  |> string.trim
}

/// The lines below "## Heading", up to the next heading. No comment lines.
/// A heading that is there two times gives the lines of both.
pub fn section(text: String, heading: String) -> List(String) {
  let #(_, found) =
    list.fold(lines(text), #(False, []), fn(state, line) {
      let #(inside, found) = state
      case string.starts_with(line, "## "), string.starts_with(line, "<!--") {
        True, _ -> #(line == "## " <> heading, found)
        False, True -> state
        False, False if inside -> #(inside, [line, ..found])
        False, False -> state
      }
    })
  list.reverse(found)
}

/// The lines that a person wrote: no empty line, no table line, and no text
/// of the template, which starts with "<".
pub fn written(lines: List(String)) -> List(String) {
  list.filter(lines, fn(line) {
    string.trim(line) != ""
    && !string.starts_with(line, "|")
    && !string.starts_with(without_marks(line), "<")
  })
}

/// The items "- text" that a person wrote. An item continues on the indented
/// lines below it.
pub fn items(lines: List(String)) -> List(String) {
  let #(open, found) =
    list.fold(lines, #("", []), fn(state, line) {
      let #(open, found) = state
      let indented = string.trim_start(line) != line
      case line {
        "- " <> _ -> #(line, close(open, found))
        _ if indented && open != "" ->
          case string.trim_start(line) {
            "" -> #("", close(open, found))
            rest -> #(open <> " " <> rest, found)
          }
        _ -> #("", close(open, found))
      }
    })
  close(open, found)
  |> list.reverse
  |> list.filter(fn(item) {
    let text = item |> string.drop_start(1) |> string.trim_start
    !string.starts_with(text, "<")
  })
}

fn close(open: String, found: List(String)) -> List(String) {
  case open {
    "" -> found
    _ -> [open, ..found]
  }
}

/// The rows of the table in these lines, with no heading. A row is its cells.
/// A bar after a backslash, "\\|", is a bar of the text of a cell, as
/// Markdown reads it, and does not end the cell.
pub fn rows(lines: List(String)) -> List(List(String)) {
  lines
  |> list.filter(string.starts_with(_, "|"))
  |> list.drop(2)
  |> list.map(cells)
}

/// A character that no line of a file has: it holds the place of a bar of
/// the text while the line is split.
const bar_of_text = "\u{0}"

fn cells(line: String) -> List(String) {
  line
  |> string.replace("\\|", bar_of_text)
  |> string.split("|")
  |> list.map(string.replace(_, bar_of_text, "|"))
}

/// The text of a cell, with no spaces in it. The first cell is 1.
pub fn cell(row: List(String), number: Int) -> String {
  case list.drop(row, number) {
    [text, ..] -> text |> string.replace(" ", "") |> string.replace("\t", "")
    [] -> ""
  }
}

/// The text of a cell, with no spaces around it. The first cell is 1.
pub fn cell_text(row: List(String), number: Int) -> String {
  case list.drop(row, number) {
    [text, ..] -> string.trim(text)
    [] -> ""
  }
}

/// The first word of the first line "- Name: word", in lower case, with no
/// punctuation.
pub fn answer(text: String, name: String) -> String {
  let first =
    lines(text)
    |> list.find(string.starts_with(_, "- " <> name <> ":"))
    |> result.map(string.drop_start(_, string.length(name) + 3))
    |> result.unwrap("")
    |> string.replace("\t", " ")
    |> string.trim
    |> string.split(" ")
    |> list.first
    |> result.unwrap("")
    |> string.lowercase
  list.fold([".", ",", ":", ";"], first, fn(word, sign) {
    string.replace(word, sign, "")
  })
}

fn without_marks(line: String) -> String {
  case line {
    "-" <> rest | " " <> rest | "\t" <> rest -> without_marks(rest)
    _ -> line
  }
}

/// The text with this value for each line "Key: value". Each line keeps its
/// line ending.
pub fn with_field(text: String, key: String, value: String) -> String {
  with_line(text, key <> ":", key <> ": " <> value)
}

/// The text with this value for the first line "Key: value" only.
pub fn with_first_field(text: String, key: String, value: String) -> String {
  let #(before, after) =
    string.split(text, "\n")
    |> list.split_while(fn(line) { !string.starts_with(line, key <> ":") })
  case after {
    [] -> text
    [line, ..rest] ->
      list.append(before, [with_field(line, key, value), ..rest])
      |> string.join("\n")
  }
}

/// The text with this title for each line "# Title".
pub fn with_title(text: String, title: String) -> String {
  with_line(text, "# ", "# " <> title)
}

/// The text with no line "Key: value".
pub fn without_field(text: String, key: String) -> String {
  string.split(text, "\n")
  |> list.filter(fn(line) { !string.starts_with(line, key <> ":") })
  |> string.join("\n")
}

fn with_line(text: String, start: String, replacement: String) -> String {
  string.split(text, "\n")
  |> list.map(fn(line) {
    case string.starts_with(line, start), string.ends_with(line, "\r") {
      True, True -> replacement <> "\r"
      True, False -> replacement
      False, _ -> line
    }
  })
  |> string.join("\n")
}

/// The lines of a text, with the line endings of any system.
pub fn lines(text: String) -> List(String) {
  string.replace(text, "\r\n", "\n") |> string.split("\n")
}
