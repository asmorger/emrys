//// The sentences of Part 1 of a brief that are longer than ASD-STE100
//// allows in a description. emrys warns about them, and stops nothing.

import emrys/document
import emrys/ending
import emrys/feature_work
import gleam/int
import gleam/list
import gleam/string

/// The most words in a sentence of a description, in ASD-STE100 Issue 9.
pub const limit = 25

/// Where a sentence is in Part 1.
pub type Place {
  /// A section with text or items: "Why", "Goals", ...
  InSection(heading: String)
  /// A row of "Examples from the domain", from 1, as the rows with a source
  /// are counted.
  InRow(number: Int)
}

/// A sentence above the limit: where it is, its number of words, and its
/// first words.
pub type LongSentence {
  LongSentence(place: Place, words: Int, start: List(String))
}

/// The sentences of Part 1 above the limit, in the order of the brief.
pub fn found(text: String) -> List(LongSentence) {
  list.flatten([
    paragraphs(text, "Why"),
    paragraphs(text, "Done when"),
    items(text, "Goals"),
    items(text, "Non-goals"),
    items(text, "Open questions"),
    rows(text),
  ])
}

/// The words that a person reads for one long sentence of a brief.
pub fn describe(path: String, found: LongSentence) -> String {
  let place = case found.place {
    InSection(heading) -> "\"" <> heading <> "\""
    InRow(number) ->
      "\"Examples from the domain\", row " <> int.to_string(number) <> ","
  }
  path
  <> ": "
  <> place
  <> " has a sentence of "
  <> int.to_string(found.words)
  <> " words, above the "
  <> int.to_string(limit)
  <> " of ASD-STE100: \""
  <> string.join(found.start, " ")
  <> " ...\""
}

/// The paragraphs of a section of text: the lines between empty lines, with
/// no table line and no text of the template.
fn paragraphs(text: String, heading: String) -> List(LongSentence) {
  document.section(text, heading)
  |> list.chunk(fn(line) { string.trim(line) == "" })
  |> list.map(document.written)
  |> list.filter(fn(lines) { lines != [] })
  |> list.flat_map(fn(lines) {
    long(InSection(heading), string.join(lines, " "))
  })
}

fn items(text: String, heading: String) -> List(LongSentence) {
  document.section(text, heading)
  |> document.items
  |> list.flat_map(fn(item) {
    long(InSection(heading), item |> string.drop_start(2) |> ending.without)
  })
}

/// The input and the expected result of each row. The source is not
/// counted.
fn rows(text: String) -> List(LongSentence) {
  feature_work.example_rows(text)
  |> list.index_map(fn(row, index) {
    [document.cell_text(row, 2), ending.without(document.cell_text(row, 3))]
    |> list.flat_map(long(InRow(index + 1), _))
  })
  |> list.flatten
}

fn long(place: Place, text: String) -> List(LongSentence) {
  sentences(words(text), [], [])
  |> list.filter(fn(sentence) { list.length(sentence) > limit })
  |> list.map(fn(sentence) {
    LongSentence(place, list.length(sentence), list.take(sentence, 5))
  })
}

/// The words of a text. A text in backticks is one word, with its spaces.
fn words(text: String) -> List(String) {
  let parts = string.split(text, "`")
  let closed = list.length(parts) % 2 == 1
  let count = list.length(parts)
  parts
  |> list.index_map(fn(part, index) {
    case index % 2 == 1 && { closed || index < count - 1 } {
      True -> "`" <> string.replace(part, " ", non_breaking) <> "`"
      False ->
        case index % 2 == 1 {
          True -> "`" <> part
          False -> part
        }
    }
  })
  |> string.concat
  |> string.replace("\t", " ")
  |> string.replace("\n", " ")
  |> string.split(" ")
  |> list.filter(fn(word) { word != "" })
  |> list.map(string.replace(_, non_breaking, " "))
}

const non_breaking = "\u{00A0}"

/// The sentences of a list of words, each a list of words. A sentence ends
/// at a word that ends with ".", "?" or "!", before closing marks. A text in
/// backticks ends with "`", so a "." in it ends no sentence.
fn sentences(
  words: List(String),
  open: List(String),
  found: List(List(String)),
) -> List(List(String)) {
  case words {
    [] ->
      case open {
        [] -> list.reverse(found)
        _ -> list.reverse([list.reverse(open), ..found])
      }
    [word, ..rest] ->
      case ends_a_sentence(word) {
        True -> sentences(rest, [], [list.reverse([word, ..open]), ..found])
        False -> sentences(rest, [word, ..open], found)
      }
  }
}

fn ends_a_sentence(word: String) -> Bool {
  let bare = without_closing(word)
  string.ends_with(bare, ".")
  || string.ends_with(bare, "?")
  || string.ends_with(bare, "!")
}

fn without_closing(word: String) -> String {
  case string.last(word) {
    Ok("\"") | Ok("'") | Ok(")") | Ok("]") | Ok("*") | Ok("_") ->
      without_closing(string.drop_end(word, 1))
    _ -> word
  }
}
