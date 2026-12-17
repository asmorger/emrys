//// A new record of a reason, from the template.

import emrys/commands
import emrys/document
import emrys/feature_map
import emrys/files.{type Files}
import emrys/paths.{type Paths}
import emrys/record
import emrys/settings
import emrys/stacks
import gleam/int
import gleam/list
import gleam/result
import gleam/string

/// The path and the text of a new record, or the fault that stops it. The
/// feature is the id of the feature or of the area, or "" when there is none.
pub fn new(
  files: Files,
  level: String,
  slug: String,
  feature: String,
) -> Result(#(String, String), String) {
  let paths = paths.read(files)
  let template = paths.templates(paths, "record.md")
  use folder <- result.try(folder(files, paths, level, feature))
  use Nil <- result.try(case feature_map.is_slug(slug) {
    True -> Ok(Nil)
    False -> Error("The name must be lower case words with hyphens.")
  })
  use text <- result.map(
    files.read(template)
    |> result.replace_error(template <> " does not exist."),
  )
  let number = next_number(files, folder) |> record.four_digits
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
  paths: Paths,
  level: String,
  feature: String,
) -> Result(String, String) {
  let stack_levels = settings.read(files) |> stacks.names
  case level, feature {
    "product", _ -> Ok(record.folder(paths) <> "/" <> level)
    "area", "" ->
      Error(
        "An area record needs the area id: emrys record new area <area> <name>",
      )
    "area", id -> {
      use map <- result.try(feature_map.read_map(files))
      case list.any(map.areas, fn(area) { area.id.text == id }) {
        True -> Ok(record.folder(paths) <> "/areas/" <> id)
        False ->
          Error(
            feature_map.area_not_in_map(paths, id)
            <> " The id comes before the name: emrys record new area <area> <name>",
          )
      }
    }
    _, _ if level != "feature" ->
      case list.contains(stack_levels, level) {
        True -> Ok(record.folder(paths) <> "/" <> level)
        False -> Error(commands.use_form(commands.RecordNew))
      }
    "feature", "" ->
      Error(
        "A feature record needs the feature id: emrys record new feature <id> <name>",
      )
    "feature", id -> {
      use features <- result.try(feature_map.read(files))
      case list.any(features, fn(feature) { feature.id == id }) {
        True -> Ok(record.folder(paths) <> "/features/" <> id)
        False ->
          Error(
            feature_map.not_in_map(paths, id)
            <> " The id comes before the name: emrys record new feature <id> <name>",
          )
      }
    }
    _, _ -> Error(commands.use_form(commands.RecordNew))
  }
}

/// The highest number of a record in the folder, and one.
fn next_number(files: Files, folder: String) -> Int {
  files.in_folder(files, folder)
  |> list.filter_map(record.number)
  |> list.fold(0, int.max)
  |> int.add(1)
}

/// The line "Feature:" of a feature record, or "Area:" of an area record
/// (engine record 0027); neither for a record of another level.
fn with_feature(text: String, level: String, id: String) -> String {
  let with = fn(text, field, its_level) {
    case level == its_level {
      True -> document.with_field(text, field, id)
      False -> document.without_field(text, field)
    }
  }
  text |> with("Feature", "feature") |> with("Area", "area")
}

/// The refusal of a word that is not a level of a record, or none (engine
/// record 0020).
pub fn level_refusal(files: Files, level: String) -> Result(Nil, String) {
  let levels = settings.read(files) |> stacks.levels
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
