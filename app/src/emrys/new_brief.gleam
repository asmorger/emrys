//// A new brief, from the template. The template gives its first status.

import emrys/brief
import emrys/brief_limit
import emrys/document
import emrys/feature_map
import emrys/files.{type Files}
import emrys/paths
import emrys/settings.{type Settings}
import emrys/stacks
import emrys/trackers
import gleam/list
import gleam/option.{type Option, None}
import gleam/result
import gleam/string

/// The path and the text of a new brief, or the fault that stops it. The
/// feature is "" when there is none.
pub fn new(
  files: Files,
  name: String,
  feature: String,
) -> Result(#(String, String), String) {
  let paths = paths.read(files)
  let template = paths.templates(paths, "brief.md")
  let path = paths.docs(paths, "briefs/" <> name <> ".md")
  case feature_map.is_slug(name), files.read(path) {
    False, _ ->
      Error(
        "The name must be lower case words with hyphens, for example: checklist-progress",
      )
    True, Ok(_) -> Error(path <> " exists already.")
    True, Error(Nil) -> {
      use Nil <- result.try(in_the_map(files, feature))
      use text <- result.map(
        files.read(template)
        |> result.replace_error(template <> " does not exist."),
      )
      #(
        path,
        document.with_field(text, "Opened", files.today())
          |> with_feature(feature)
          |> with_brief_title(name)
          |> with_stacks(settings.read(files))
          |> with_trackers(settings.read(files)),
      )
    }
  }
}

/// A feature of the brief is in the map: an id of docs/feature-map.yml, or
/// "none". With no feature, there is nothing to check.
fn in_the_map(files: Files, feature: String) -> Result(Nil, String) {
  case brief.feature_of_word(feature) {
    brief.NoFeature | brief.Maintenance -> Ok(Nil)
    brief.OfFeature(id) -> {
      use features <- result.try(feature_map.read(files))
      case list.any(features, fn(feature) { feature.id == id }) {
        True -> Ok(Nil)
        False -> Error(feature_map.not_in_map(paths.read(files), id))
      }
    }
  }
}

/// What a new brief says about the horizon of its feature: a line for a
/// feature of the map whose work does not start now, and nothing otherwise.
pub fn horizon_note(files: Files, feature: String) -> Option(String) {
  case brief.feature_of_word(feature) {
    brief.NoFeature | brief.Maintenance -> None
    brief.OfFeature(id) ->
      feature_map.read(files)
      |> result.unwrap([])
      |> list.find(fn(feature) { feature.id == id })
      |> option.from_result
      |> option.then(fn(feature) {
        brief_limit.horizon_note(id, feature.horizon)
      })
  }
}

/// The first line "# Brief: ..." gets the name of the brief.
fn with_brief_title(text: String, name: String) -> String {
  case string.split_once(text, "# Brief:") {
    Ok(#(before, after)) ->
      case string.split_once(after, "\n") {
        Ok(#(line, rest)) ->
          before
          <> "# Brief: "
          <> name
          <> case string.ends_with(line, "\r") {
            True -> "\r\n"
            False -> "\n"
          }
          <> rest
        Error(Nil) -> before <> "# Brief: " <> name
      }
    Error(Nil) -> text
  }
}

fn with_feature(text: String, feature: String) -> String {
  case feature {
    "" -> text
    _ -> document.with_field(text, "Feature", feature)
  }
}

/// One line "Tracker <name>: <link>" for each tracker of the settings, below
/// the line "Feature" (engine record 0029).
fn with_trackers(text: String, env: Settings) -> String {
  let wanted =
    list.map(trackers.all(env), fn(tracker) {
      trackers.empty_line(tracker.name)
    })
  let #(before, after) =
    string.split(text, "\n")
    |> list.split_while(fn(line) { !string.starts_with(line, "Feature:") })
  case wanted, after {
    [], _ | _, [] -> text
    _, [feature, ..rest] ->
      list.flatten([before, [feature, ..wanted], rest]) |> string.join("\n")
  }
}

/// When the settings list the stacks, the section "## Stacks" has one line
/// for each, and the Contract line only when contracts are compared (engine
/// record 0020). With no list, the template stays as it is.
fn with_stacks(text: String, env: Settings) -> String {
  case stacks.listed(env) {
    False -> text
    True -> {
      let contract = case settings.contract_compare(env) {
        True -> ["- Contract: <yes or no. Which endpoints or types change.>"]
        False -> []
      }
      let wanted =
        list.append(
          list.map(stacks.names(env), fn(name) {
            "- " <> name <> ": <yes or no. Which specifications change.>"
          }),
          contract,
        )
      let #(_, lines) =
        string.split(text, "\n")
        |> list.fold(#(False, []), fn(state, line) {
          let #(inside, kept) = state
          case line {
            "## Stacks" <> _ -> #(
              True,
              list.append(list.reverse(wanted), [line, ..kept]),
            )
            "## " <> _ -> #(False, [line, ..kept])
            "- " <> _ if inside -> #(inside, kept)
            _ -> #(inside, [line, ..kept])
          }
        })
      lines |> list.reverse |> string.join("\n")
    }
  }
}
