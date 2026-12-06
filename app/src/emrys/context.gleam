//// The files that a person or an agent reads for a brief or for a feature.

import emrys/checks
import emrys/document
import emrys/feature_map.{type Feature}
import emrys/feature_work
import emrys/files.{type Files}
import emrys/new_records
import emrys/record
import emrys/specification
import gleam/list
import gleam/result
import gleam/string

/// The lines, or the fault that a person corrects first.
pub fn lines(files: Files, name: String) -> Result(List(String), String) {
  use features <- result.try(feature_map.read(files))
  let path = checks.brief_path(name)
  case files.read(path), has(features, name) {
    Ok(text), _ ->
      Ok(
        list.flatten([
          [
            "# Read these files for "
              <> path
              <> ". Do not read other records or deleted briefs.",
            "AGENTS.md",
            path,
            feature_map.path,
          ],
          records(files, feature_work.stacks(text, checks.settings_text(files))),
          model(files, text, "this brief"),
          feature_lines(files, document.field(text, "Feature"), features),
        ]),
      )
    Error(Nil), True ->
      Ok(
        list.flatten([
          [
            "# Read these files for the feature \""
              <> name
              <> "\". It has no brief by the name \""
              <> name
              <> "\".",
            "AGENTS.md",
            feature_map.path,
          ],
          records(files, feature_work.stacks("", checks.settings_text(files))),
          model(files, "", "a change of this feature"),
          feature_lines(files, name, features),
        ]),
      )
    Error(Nil), False ->
      Error(
        "\""
        <> name
        <> "\" is not a brief in docs/briefs and not a feature id in "
        <> feature_map.path
        <> ".",
      )
  }
}

fn has(features: List(Feature), id: String) -> Bool {
  list.any(features, fn(feature) { feature.id == id })
}

fn records(files: Files, stacks: List(String)) -> List(String) {
  list.flat_map(["product", ..stacks], fn(level) {
    in_force(files, record.folder <> "/" <> level)
  })
}

/// The records of a folder that are true now: a superseded record is left
/// out, and the record that replaces it is in the list.
fn in_force(files: Files, folder: String) -> List(String) {
  files.in_folder(files, folder)
  |> list.filter(fn(path) {
    case files.read(path) {
      Ok(text) -> document.field(text, "Status") != "superseded"
      Error(Nil) -> True
    }
  })
}

/// The files of the architecture model, while the brief may change it: its
/// line "Architecture" says yes, or does not say yet.
fn model(files: Files, text: String, who: String) -> List(String) {
  let may_change = case document.answer(text, "Architecture") {
    "yes" | "" | "<yes" -> True
    _ -> False
  }
  case may_change, files.list(new_records.model_folder(files)) {
    False, _ | True, [] -> []
    True, paths -> [
      "# The architecture model: " <> who <> " may change the architecture.",
      ..list.sort(paths, string.compare)
    ]
  }
}

fn feature_lines(
  files: Files,
  id: String,
  features: List(Feature),
) -> List(String) {
  case id, string.starts_with(id, "<") {
    "", _ | "none", _ | _, True -> []
    _, False -> {
      let after =
        list.find(features, fn(feature) { feature.id == id })
        |> result.map(fn(feature) { feature.after })
        |> result.unwrap([])
      list.flatten([
        feature_records(files, id),
        ["# Specifications that carry the feature id \"" <> id <> "\":"],
        specifications(files, id),
        list.flat_map(after, fn(other) {
          list.flatten([
            [
              "# \""
              <> id
              <> "\" comes after \""
              <> other
              <> "\" in the map. A change here can make a sentence of \""
              <> other
              <> "\" wrong: read its records and specifications.",
            ],
            feature_records(files, other),
            specifications(files, other),
          ])
        }),
      ])
    }
  }
}

fn feature_records(files: Files, id: String) -> List(String) {
  in_force(files, record.folder <> "/features/" <> id)
}

fn specifications(files: Files, id: String) -> List(String) {
  let places = checks.specification_places(files)
  checks.specification_paths(files)
  |> list.filter(fn(path) {
    files.read(path)
    |> result.unwrap("")
    |> specification.carries(specification.form_of(places, path), id)
  })
}
