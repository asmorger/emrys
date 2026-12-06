//// The briefs of the work, as path and text, in the order of their paths.

import emrys/document
import gleam/list
import gleam/string

pub type Brief =
  #(String, String)

/// The last brief of a feature, by name.
pub fn of_feature(briefs: List(Brief), id: String) -> Result(Brief, Nil) {
  for_feature(briefs, id) |> list.last
}

/// Each brief that names this feature.
pub fn for_feature(briefs: List(Brief), id: String) -> List(Brief) {
  list.filter(briefs, fn(brief) { document.field(brief.1, "Feature") == id })
}

/// The name of a brief is the name of its file, with no ".md".
pub fn name(brief: Brief) -> String {
  case string.split(brief.0, "/") |> list.last {
    Ok(file) ->
      case string.ends_with(file, ".md") {
        True -> string.drop_end(file, 3)
        False -> file
      }
    Error(Nil) -> brief.0
  }
}

pub fn status(brief: Brief) -> String {
  document.field(brief.1, "Status")
}
