//// The page of the pending specifications, kept in the brief for a Product
//// Owner (engine record 0035). A developer writes it from the adapters with
//// `emrys brief pending <name>`; a Product Owner reads it with no tool of a
//// stack. It is the last section of the brief, and each line of the page has
//// an indent of four spaces, so that a heading of the page is not a section
//// of the brief.

import emrys/brief.{type Brief}
import emrys/checks
import emrys/feature_pages
import emrys/files.{type Files}
import emrys/report.{type Said, Done, Failed}
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// The heading of the section.
pub const heading = "## Pending specifications"

const note =
  "<!-- Written by emrys brief pending, from the adapters, for a Product Owner. Do not edit it: run the command again. -->"

const indent = "    "

/// The page that the brief keeps, line by line as the adapters gave it, or
/// None. The section starts with the note and an empty line, and ends at the
/// end of the brief.
pub fn page(text: String) -> Option(List(String)) {
  let text = string.replace(text, "\r\n", "\n")
  case string.split_once(text, "\n" <> heading <> "\n" <> note <> "\n\n") {
    Error(Nil) -> None
    Ok(#(_, after)) ->
      case string.ends_with(after, "\n") {
        True -> string.drop_end(after, 1)
        False -> after
      }
      |> string.split("\n")
      |> list.map(fn(line) {
        case string.starts_with(line, indent) {
          True -> string.drop_start(line, 4)
          False -> line
        }
      })
      |> Some
  }
}

/// The text of the brief with this page in place of an older one: the last
/// section of the brief.
pub fn with_page(text: String, page: List(String)) -> String {
  let before = case string.split_once(text, "\n" <> heading <> "\n") {
    Ok(#(before, _)) -> before
    Error(Nil) -> text
  }
  let lines =
    list.map(flat(page), fn(line) {
      case line {
        "" -> ""
        line -> indent <> line
      }
    })
  string.trim_end(before)
  <> "\n\n"
  <> heading
  <> "\n"
  <> note
  <> "\n\n"
  <> string.join(lines, "\n")
  <> "\n"
}

/// The page of the pending specifications of this feature, from the brief in
/// work for it: the last brief of the feature that keeps a page.
pub fn of_feature(
  files: Files,
  feature: String,
) -> Result(List(String), String) {
  case brief.for_feature(checks.brief_texts(files), feature) {
    [] ->
      Error(
        "No brief of the feature \""
        <> feature
        <> "\" is in work, so there is no page of pending specifications.",
      )
    briefs ->
      case
        list.filter_map(briefs, fn(found) {
          option.to_result(page(brief.text(found)), Nil)
        })
        |> list.last
      {
        Ok(lines) -> Ok(lines)
        Error(Nil) ->
          case list.last(briefs) {
            Ok(last) -> Error(missing(last))
            Error(Nil) ->
              Error("No brief of the feature \"" <> feature <> "\" is in work.")
          }
      }
  }
}

/// The fault of a brief with no page.
pub fn missing(found: Brief) -> String {
  brief.path(found)
  <> " has no page of pending specifications. A developer runs: emrys brief pending "
  <> brief.name(found)
}

/// `emrys brief pending <name>`: ask the adapters for the page of the feature
/// of the brief, and write it into the brief.
pub fn run(files: Files, name: String) -> Result(List(Said), List(Said)) {
  let path = checks.brief_path(name)
  case brief.read(files, path) {
    Error(Nil) -> Error([Failed(path <> " does not exist.")])
    Ok(found) ->
      case brief.feature(found) {
        brief.OfFeature(id) ->
          case feature_pages.lines(files, feature_pages.Pending, id) {
            Error(lines) -> Error(list.map(lines, report.Text))
            Ok(lines) ->
              case files.write(path, with_page(brief.text(found), lines)) {
                Ok(Nil) ->
                  Ok([
                    Done(
                      "wrote the pending specifications of \""
                      <> id
                      <> "\" into "
                      <> path,
                    ),
                  ])
                Error(Nil) -> Error([Failed("could not write " <> path)])
              }
          }
        _ ->
          Error([
            Failed(
              path <> " names no feature, so it has no pending specifications.",
            ),
          ])
      }
  }
}

/// A warning for each brief whose page differs from what the adapters give
/// now: a stub changed after `emrys brief pending`. Only a developer has the
/// adapters to ask. With no names, each brief.
pub fn stale(files: Files, names: List(String)) -> List(Said) {
  let briefs = case names {
    [] -> checks.brief_texts(files)
    _ ->
      list.filter_map(names, fn(name) {
        brief.read(files, checks.brief_path(name))
      })
  }
  list.filter_map(briefs, fn(found) {
    case page(brief.text(found)), brief.feature(found) {
      Some(kept), brief.OfFeature(id) ->
        case
          feature_pages.lines(files, feature_pages.Pending, id)
          |> result.map(flat)
        {
          Ok(now) if now != kept ->
            Ok(report.Warned(
              brief.path(found)
              <> ": its page of pending specifications differs from what the adapters give now. Run: emrys brief pending "
              <> brief.name(found),
            ))
          _ -> Error(Nil)
        }
      _, _ -> Error(Nil)
    }
  })
}

/// The page has a pending specification: a line of a list.
pub fn has_specifications(page: List(String)) -> Bool {
  list.any(page, string.starts_with(_, "- "))
}

/// The page, one line for each element: an adapter gives a block of lines.
fn flat(page: List(String)) -> List(String) {
  string.join(page, "\n") |> string.split("\n")
}
