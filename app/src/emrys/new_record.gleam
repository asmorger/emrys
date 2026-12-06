//// A new record of a reason, from the template.

import emrys/commands
import emrys/document
import emrys/feature_map
import emrys/files.{type Files}
import emrys/record
import emrys/settings
import emrys/stacks
import gleam/int
import gleam/list
import gleam/result
import gleam/string

const template = "templates/record.md"

/// The path and the text of a new record, or the fault that stops it. The
/// feature is "" when there is none.
pub fn new(
  files: Files,
  level: String,
  slug: String,
  feature: String,
) -> Result(#(String, String), String) {
  use folder <- result.try(folder(files, level, feature))
  use Nil <- result.try(case feature_map.is_slug(slug) {
    True -> Ok(Nil)
    False -> Error("The slug must be lower case words with hyphens.")
  })
  use text <- result.map(
    files.read(template)
    |> result.replace_error(template <> " does not exist."),
  )
  let number =
    next_number(files, folder)
    |> int.to_string
    |> string.pad_start(to: 4, with: "0")
  #(
    folder <> "/" <> number <> "-" <> slug <> ".md",
    document.with_field(text, "Date", files.today())
      |> document.with_field("Level", level)
      |> document.with_title(number <> ". <title>")
      |> with_feature(level, feature),
  )
}

fn folder(
  files: Files,
  level: String,
  feature: String,
) -> Result(String, String) {
  let stack_levels =
    files.read(settings.path) |> result.unwrap("") |> stacks.names
  case level, feature {
    "product", _ -> Ok(record.folder <> "/" <> level)
    _, _ if level != "feature" ->
      case list.contains(stack_levels, level) {
        True -> Ok(record.folder <> "/" <> level)
        False -> Error(commands.use_form(commands.RecordNew))
      }
    "feature", "" ->
      Error(
        "A feature record needs the feature id: emrys record new feature <slug> <feature>",
      )
    "feature", id -> {
      use features <- result.try(feature_map.read(files))
      case list.any(features, fn(feature) { feature.id == id }) {
        True -> Ok(record.folder <> "/features/" <> id)
        False -> Error(feature_map.not_in_map(id))
      }
    }
    _, _ -> Error(commands.use_form(commands.RecordNew))
  }
}

/// The highest number of a record in the folder, and one.
fn next_number(files: Files, folder: String) -> Int {
  files.in_folder(files, folder)
  |> list.filter_map(fn(path) {
    string.drop_start(path, string.length(folder) + 1)
    |> string.split_once("-")
    |> result.try(fn(parts) { int.parse(parts.0) })
  })
  |> list.fold(0, int.max)
  |> int.add(1)
}

fn with_feature(text: String, level: String, feature: String) -> String {
  case level {
    "feature" -> document.with_field(text, "Feature", feature)
    _ -> document.without_field(text, "Feature")
  }
}

/// The refusal of a word that is not a level of a record, or none (engine
/// record 0020).
pub fn level_refusal(files: Files, level: String) -> Result(Nil, String) {
  let levels = files.read(settings.path) |> result.unwrap("") |> stacks.levels
  case list.contains(levels, level) {
    True -> Ok(Nil)
    False ->
      Error(
        "\""
        <> level
        <> "\" is not a level of a record here. The levels are "
        <> and_list(levels)
        <> ".",
      )
  }
}

/// "a, b and c".
fn and_list(words: List(String)) -> String {
  case list.reverse(words) {
    [] -> ""
    [one] -> one
    [last, ..before] ->
      string.join(list.reverse(before), ", ") <> " and " <> last
  }
}
