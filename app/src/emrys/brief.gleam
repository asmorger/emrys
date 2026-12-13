//// A brief of the work, read once from its path and text (engine record
//// 0028). Its name, feature and status are fields, not lines that each
//// module finds again in the text.

import emrys/document
import emrys/files.{type Files}
import gleam/list
import gleam/result
import gleam/string

/// What the line "Feature" of a brief names (engine record 0028).
pub type FeatureRef {
  /// An id, which the map may or may not have.
  OfFeature(id: String)
  /// "none": a brief of maintenance, of no feature.
  Maintenance
  /// No line, an empty line, or the text of the template ("<...").
  NoFeature
}

/// The feature that a word names: "" is none, and "none" is maintenance.
pub fn feature_of_word(word: String) -> FeatureRef {
  case word {
    "" -> NoFeature
    "none" -> Maintenance
    id -> OfFeature(id)
  }
}

/// The word of the line "Feature", as a person writes it: the id, "none", or
/// "".
pub fn feature_word(feature: FeatureRef) -> String {
  case feature {
    OfFeature(id) -> id
    Maintenance -> "none"
    NoFeature -> ""
  }
}

/// The feature of the text of a brief. The text of the template is none.
pub fn feature_of_text(text: String) -> FeatureRef {
  case document.field(text, "Feature") {
    "<" <> _ -> NoFeature
    word -> feature_of_word(word)
  }
}

/// A brief: only `parse` makes one, so its fields always agree with its text.
pub opaque type Brief {
  Brief(
    path: String,
    name: String,
    feature: FeatureRef,
    status: String,
    text: String,
  )
}

/// The brief of this path and text.
pub fn parse(path: String, text: String) -> Brief {
  Brief(
    path:,
    name: name_of(path),
    feature: feature_of_text(text),
    status: document.field(text, "Status"),
    text:,
  )
}

/// The brief at this path, read once, or an error when there is no file.
pub fn read(files: Files, path: String) -> Result(Brief, Nil) {
  files.read(path) |> result.map(parse(path, _))
}

pub fn path(brief: Brief) -> String {
  brief.path
}

/// The name of a brief is the name of its file, with no ".md".
pub fn name(brief: Brief) -> String {
  brief.name
}

/// What the line "Feature" names.
pub fn feature(brief: Brief) -> FeatureRef {
  brief.feature
}

/// The text of the line "Status", or "" with no line.
pub fn status(brief: Brief) -> String {
  brief.status
}

pub fn text(brief: Brief) -> String {
  brief.text
}

/// The name of the brief of this path: the name of its file, with no ".md".
pub fn name_of(path: String) -> String {
  case string.split(path, "/") |> list.last {
    Ok(file) ->
      case string.ends_with(file, ".md") {
        True -> string.drop_end(file, 3)
        False -> file
      }
    Error(Nil) -> path
  }
}

/// The last brief of a feature, by name.
pub fn of_feature(briefs: List(Brief), id: String) -> Result(Brief, Nil) {
  for_feature(briefs, id) |> list.last
}

/// Each brief that names this feature.
pub fn for_feature(briefs: List(Brief), id: String) -> List(Brief) {
  list.filter(briefs, fn(brief) { brief.feature == OfFeature(id) })
}

/// Each brief of maintenance.
pub fn of_maintenance(briefs: List(Brief)) -> List(Brief) {
  list.filter(briefs, fn(brief) { brief.feature == Maintenance })
}
