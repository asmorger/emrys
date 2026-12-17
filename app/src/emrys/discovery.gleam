//// The discovery notes: a request before it is a feature of the map, and
//// its candidates (feature discovery, engine record 0032).

import emrys/document
import emrys/feature_map
import emrys/files.{type Files}
import emrys/paths.{type Paths}
import gleam/int
import gleam/list
import gleam/result
import gleam/string

/// The folder of the discovery notes, in the folder of the documents.
pub fn folder(paths: Paths) -> String {
  paths.docs(paths, "discovery")
}

/// The template of a discovery note.
pub fn template(paths: Paths) -> String {
  paths.templates(paths, "discovery.md")
}

const heading = "Candidates"

/// What a candidate became, from the last cell of its row.
pub type Ending {
  /// "feature <id>": it entered the map with this id.
  EnteredAs(id: String)
  /// "dropped: <reason>".
  Dropped(reason: String)
  /// An empty cell: the candidate waits.
  Waits
  /// A text that is not one of the two forms.
  NotAnEnding(text: String)
}

pub type Candidate {
  Candidate(name: String, ending: Ending)
}

/// The state of a note, from its candidates.
pub type State {
  /// No table "Candidates", or a table with no row: nobody worked it yet.
  Inbox
  /// A candidate has no ending.
  Open
  /// Each candidate has an ending.
  Expired
}

/// A note, read once.
pub opaque type Note {
  Note(path: String, candidates: List(Candidate))
}

pub fn parse(path: String, text: String) -> Note {
  let candidates =
    document.section(text, heading)
    |> document.rows
    |> list.filter_map(fn(row) {
      case document.cell_text(row, 1) {
        "" -> Error(Nil)
        "<" <> _ -> Error(Nil)
        name ->
          Ok(Candidate(name, ending(document.cell_text(row, last_cell(row)))))
      }
    })
  Note(path, candidates)
}

/// The number of the last cell of a row "| a | b |": the split gives an empty
/// text before the first "|" and after the last one.
fn last_cell(row: List(String)) -> Int {
  list.length(row) - 2
}

fn ending(text: String) -> Ending {
  case text {
    "" -> Waits
    "feature " <> id ->
      case string.trim(id) {
        "" -> NotAnEnding(text)
        id ->
          case string.contains(id, " ") {
            True -> NotAnEnding(text)
            False -> EnteredAs(id)
          }
      }
    "dropped:" <> reason ->
      case string.trim(reason) {
        "" -> NotAnEnding(text)
        reason -> Dropped(reason)
      }
    _ -> NotAnEnding(text)
  }
}

pub fn path(note: Note) -> String {
  note.path
}

pub fn candidates(note: Note) -> List(Candidate) {
  note.candidates
}

pub fn state(note: Note) -> State {
  case note.candidates, waiting(note) {
    [], _ -> Inbox
    _, 0 -> Expired
    _, _ -> Open
  }
}

/// The count of the candidates with no ending.
pub fn waiting(note: Note) -> Int {
  list.count(note.candidates, fn(candidate) { candidate.ending == Waits })
}

/// Each note of the folder, read.
pub fn notes(files: Files) -> List(Note) {
  files.in_folder(files, folder(paths.read(files)))
  |> list.map(fn(path) { parse(path, files.read(path) |> result.unwrap("")) })
}

// discovery list

/// One line for each note: its state, how many of its candidates have no
/// ending, and its file.
pub fn lines(files: Files) -> List(String) {
  case notes(files) {
    [] -> ["No discovery notes yet. Start one with: emrys discovery new <name>"]
    notes -> list.map(notes, line)
  }
}

fn line(note: Note) -> String {
  let count = case state(note) {
    Inbox -> "-"
    Open | Expired ->
      int.to_string(waiting(note))
      <> " of "
      <> int.to_string(list.length(note.candidates))
  }
  string.pad_end(state_word(state(note)), to: 9, with: " ")
  <> " "
  <> string.pad_end(count, to: 12, with: " ")
  <> " "
  <> note.path
}

fn state_word(state: State) -> String {
  case state {
    Inbox -> "inbox"
    Open -> "open"
    Expired -> "expired"
  }
}

// discovery new

/// The path and the text of a new note, or the fault that stops it.
pub fn new(files: Files, slug: String) -> Result(#(String, String), String) {
  use <- require(
    feature_map.is_slug(slug),
    "Use: emrys discovery new <name>. The name is lower case words with hyphens, for example: client-kickoff",
  )
  let paths = paths.read(files)
  let template = template(paths)
  let path = folder(paths) <> "/" <> slug <> ".md"
  use <- require(
    result.is_error(files.read(path)),
    path <> " exists already. Add to it, or use a different name.",
  )
  use text <- result.map(
    files.read(template)
    |> result.replace_error(
      template
      <> " does not exist. emrys init writes it in a new root: copy it from there.",
    ),
  )
  #(path, document.with_field(text, "Opened", files.today()))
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

// emrys check

/// What the check of the notes finds.
pub type Fault {
  /// The ending names a feature that the map does not have.
  NoSuchFeature(path: String, candidate: String, id: String)
  /// The ending is not one of the two forms.
  WrongEnding(path: String, candidate: String, text: String)
}

/// The faults of a note, with the ids of the features of the map.
pub fn faults(note: Note, ids: List(String)) -> List(Fault) {
  list.filter_map(note.candidates, fn(candidate) {
    case candidate.ending {
      EnteredAs(id) ->
        case list.contains(ids, id) {
          True -> Error(Nil)
          False -> Ok(NoSuchFeature(note.path, candidate.name, id))
        }
      NotAnEnding(text) -> Ok(WrongEnding(note.path, candidate.name, text))
      Dropped(_) | Waits -> Error(Nil)
    }
  })
}

pub fn describe_fault(paths: Paths, fault: Fault) -> String {
  case fault {
    NoSuchFeature(path:, candidate:, id:) ->
      path
      <> ": the candidate \""
      <> candidate
      <> "\" has the ending \"feature "
      <> id
      <> "\", and "
      <> feature_map.path(paths)
      <> " has no feature \""
      <> id
      <> "\"."
    WrongEnding(path:, candidate:, text:) ->
      path
      <> ": the candidate \""
      <> candidate
      <> "\" has the ending \""
      <> text
      <> "\". An ending is \"feature <id>\" or \"dropped: <reason>\"."
  }
}

/// The warning of a note whose candidates each have an ending.
pub fn expired(note: Note) -> String {
  note.path
  <> " has expired: each candidate has an ending. Delete it: the map and the history of git keep what it decided."
}
