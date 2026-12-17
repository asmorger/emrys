//// The findings: what in the process did not work.

import emrys/document
import emrys/feature_map
import emrys/files.{type Files}
import emrys/paths.{type Paths}
import gleam/list
import gleam/result
import gleam/string

/// The folder of the findings, in the folder of the documents.
pub fn folder(paths: Paths) -> String {
  paths.docs(paths, "findings")
}

/// One line for each finding: its status, what it is about, and its file.
pub fn lines(files: Files) -> List(String) {
  case files.in_folder(files, folder(paths.read(files))) {
    [] -> ["No findings yet. Record one with: emrys finding new <name>"]
    paths ->
      list.map(paths, fn(path) {
        line(path, files.read(path) |> result.unwrap(""))
      })
  }
}

fn line(path: String, text: String) -> String {
  string.pad_end(document.field(text, "Status"), to: 9, with: " ")
  <> " "
  <> string.pad_end(subject(text), to: 12, with: " ")
  <> " "
  <> path
}

fn subject(text: String) -> String {
  case document.field(text, "About") {
    "" | "<" <> _ -> "-"
    about -> string.slice(about, at_index: 0, length: 12)
  }
}

/// The path and the text of a new finding, or the fault that stops it.
pub fn new(files: Files, slug: String) -> Result(#(String, String), String) {
  use <- require(
    feature_map.is_slug(slug),
    "Use: emrys finding new <name>. The name is lower case words with hyphens, for example: status-message-unclear",
  )
  let today = files.today()
  let paths = paths.read(files)
  let template = paths.templates(paths, "finding.md")
  let path = folder(paths) <> "/" <> today <> "-" <> slug <> ".md"
  use <- require(
    result.is_error(files.read(path)),
    path <> " exists already. Add to it, or use a different name.",
  )
  use text <- result.map(
    files.read(template)
    |> result.replace_error(template <> " does not exist."),
  )
  #(path, document.with_field(text, "Date", today))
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
