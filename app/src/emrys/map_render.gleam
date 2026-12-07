//// The Feature Map as a table that a person reads.

import emrys/brief.{type Brief}
import emrys/feature_map.{type Feature}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

/// "records" gives the count of the records of a feature. A map with areas
/// gives one table for each area that has a feature, under its name, in the
/// order of the areas, and a last table "No area" for a feature with none
/// (engine record 0026). The owner of an area is a line between its heading
/// and its table, so that the heading is the name alone.
pub fn lines(
  map: feature_map.Map,
  briefs: List(Brief),
  records: fn(String) -> Int,
) -> List(String) {
  let feature_map.Map(areas:, features:) = map
  let tables = case areas {
    [] -> table(features, briefs, records)
    _ -> {
      let ids = list.map(areas, fn(area) { area.id })
      let sections =
        list.map(areas, fn(area) {
          #(
            area.name,
            area.owner,
            list.filter(features, feature_map.in_area(_, area.id)),
          )
        })
      let none =
        list.filter(features, fn(f) {
          case f.area {
            Some(area) -> !list.contains(ids, area)
            None -> True
          }
        })
      let no_owner: Option(String) = None
      list.append(sections, [#("No area", no_owner, none)])
      |> list.filter(fn(section) { section.2 != [] })
      |> list.map(fn(section) {
        let owner = case section.1 {
          None -> []
          Some(name) -> ["Owner: " <> name, ""]
        }
        list.flatten([
          ["## " <> section.0, ""],
          owner,
          table(section.2, briefs, records),
        ])
      })
      |> list.intersperse([""])
      |> list.flatten
    }
  }
  list.flatten([tables, maintenance(briefs)])
}

fn table(
  features: List(Feature),
  briefs: List(Brief),
  records: fn(String) -> Int,
) -> List(String) {
  [
    "| Feature | Id | Horizon | After | Brief | Records |",
    "| --- | --- | --- | --- | --- | --- |",
    ..list.map(features, row(_, briefs, records))
  ]
}

fn row(
  feature: Feature,
  briefs: List(Brief),
  records: fn(String) -> Int,
) -> String {
  let cells = [
    feature.name,
    feature.id,
    feature_map.horizon_text(feature.horizon),
    or_none(
      list.append(
        feature.after,
        list.map(feature.after_areas, fn(area) { "area:" <> area.text }),
      )
      |> string.join(","),
    ),
    case brief.of_feature(briefs, feature.id) {
      Ok(found) -> brief.name(found) <> " (" <> brief.status(found) <> ")"
      Error(Nil) -> "none"
    },
    int.to_string(records(feature.id)),
  ]
  "| " <> string.join(cells, " | ") <> " |"
}

fn or_none(text: String) -> String {
  case text {
    "" -> "none"
    _ -> text
  }
}

fn maintenance(briefs: List(Brief)) -> List(String) {
  case brief.of_maintenance(briefs) {
    [] -> []
    found -> [
      "",
      "Maintenance briefs (Feature: none): "
        <> string.join(list.map(found, brief.name), " "),
    ]
  }
}
