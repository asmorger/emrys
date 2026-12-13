//// The files that a person or an agent reads for a brief or for a feature.

import emrys/brief
import emrys/checks
import emrys/feature_map.{type AreaId, type Feature}
import emrys/feature_work
import emrys/files.{type Files}
import emrys/new_records
import emrys/record
import emrys/settings
import emrys/specification
import gleam/list
import gleam/option.{type Option, None, Some}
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
          records(files, feature_work.stacks(text, settings.read(files))),
          area_records(files, brief.feature_of_text(text)),
          model(files, text, "this brief"),
          feature_lines(files, brief.feature_of_text(text), features),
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
          records(files, feature_work.stacks("", settings.read(files))),
          area_records(files, brief.OfFeature(name)),
          model(files, "", "a change of this feature"),
          feature_lines(files, brief.OfFeature(name), features),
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

/// The owner of the area of the feature, when it has one, and the records in
/// force of the area, under the name of the area, or none (engine record
/// 0027).
fn area_records(files: Files, feature: brief.FeatureRef) -> List(String) {
  let map =
    feature_map.read_map(files) |> result.unwrap(feature_map.Map([], []))
  let area = case feature {
    brief.OfFeature(id) -> area_of(map.features, id)
    brief.Maintenance | brief.NoFeature -> None
  }
  let owner = case area {
    None -> []
    Some(id) ->
      case feature_map.area_owner(map.areas, id) {
        None -> []
        Some(owner) -> [
          "# The owner of the area \""
          <> feature_map.area_name(map.areas, id)
          <> "\" is "
          <> owner
          <> ": ask them about a decision of the area.",
        ]
      }
  }
  list.append(owner, area_section(files, map, area))
}

/// The records in force of an area, under the heading of its name, or none.
fn area_section(
  files: Files,
  map: feature_map.Map,
  area: Option(AreaId),
) -> List(String) {
  case area {
    None -> []
    Some(area) ->
      case in_force(files, record.folder <> "/areas/" <> area.text) {
        [] -> []
        paths -> [
          "# The records of the area \""
            <> feature_map.area_name(map.areas, area)
            <> "\":",
          ..paths
        ]
      }
  }
}

/// The area of a feature, or none.
fn area_of(features: List(Feature), id: String) -> Option(AreaId) {
  list.find(features, fn(each) { each.id == id })
  |> result.map(fn(each) { each.area })
  |> result.unwrap(None)
}

/// The records of a folder that are true now: a superseded record is left
/// out, and the record that replaces it is in the list.
fn in_force(files: Files, folder: String) -> List(String) {
  files.in_folder(files, folder)
  |> list.filter(fn(path) {
    case files.read(path) {
      Ok(text) -> record.in_force(text)
      Error(Nil) -> True
    }
  })
}

/// The files of the architecture model, while the brief may change it: its
/// line "Architecture" says yes, or does not say yet.
fn model(files: Files, text: String, who: String) -> List(String) {
  let may_change = feature_work.may_change_architecture(text)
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
  feature: brief.FeatureRef,
  features: List(Feature),
) -> List(String) {
  case feature {
    brief.NoFeature | brief.Maintenance -> []
    brief.OfFeature(id) -> {
      let after =
        list.find(features, fn(feature) { feature.id == id })
        |> result.map(fn(feature) { feature.after })
        |> result.unwrap([])
      let map =
        feature_map.read_map(files) |> result.unwrap(feature_map.Map([], []))
      // Each area is listed once: the area of the feature has its section
      // already, and a second feature of the same area adds nothing.
      let #(_, sections) =
        list.fold(after, #([area_of(features, id)], []), fn(acc, other) {
          let #(seen, sections) = acc
          let area = area_of(features, other)
          let records = case list.contains(seen, area) {
            True -> []
            False -> area_section(files, map, area)
          }
          let section =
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
              records,
              feature_records(files, other),
              specifications(files, other),
            ])
          #([area, ..seen], [section, ..sections])
        })
      list.flatten([
        feature_records(files, id),
        ["# Specifications that carry the feature id \"" <> id <> "\":"],
        specifications(files, id),
        list.flatten(list.reverse(sections)),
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
