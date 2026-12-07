//// What a command says, line by line, as values (engine record 0028). The
//// marks "ok", "FAIL", "warn", "stop" and "note" and the labels of a step
//// are written here, and only here.

import gleam/list
import gleam/string

/// One line that a command says.
pub type Said {
  /// A thing that is done: "ok    ...".
  Done(text: String)
  /// A fault that stops: "FAIL  ...".
  Failed(text: String)
  /// A fault that does not stop: "warn  ...".
  Warned(text: String)
  /// A stop for a decision of a person: "stop  ...".
  Stopped(text: String)
  /// A fact for the person, after the work: "note  ...".
  Noted(text: String)
  /// A thing that stays as it was: "kept  ...".
  Kept(text: String)
  /// A check that did not run: "skip  ...".
  Skipped(text: String)
  /// A thing that a person must still do: "todo  ...".
  ToDo(text: String)
  /// A label and its text, as a step says them: "next    ...".
  Field(label: String, text: String)
  /// A line as it is: an empty line, or a line below another.
  Text(text: String)
}

/// The text of a line.
pub fn render(said: Said) -> String {
  case said {
    Done(text) -> "ok    " <> text
    Failed(text) -> "FAIL  " <> text
    Warned(text) -> "warn  " <> text
    Stopped(text) -> "stop  " <> text
    Noted(text) -> "note  " <> text
    Kept(text) -> "kept  " <> text
    Skipped(text) -> "skip  " <> text
    ToDo(text) -> "todo  " <> text
    Field(label, text) -> string.pad_end(label, to: 8, with: " ") <> text
    Text(text) -> text
  }
}

/// The text of the lines, one below the other.
pub fn text(lines: List(Said)) -> String {
  list.map(lines, render) |> string.join("\n")
}

/// Lines of text, each as it is.
pub fn texts(lines: List(String)) -> List(Said) {
  list.map(lines, Text)
}
