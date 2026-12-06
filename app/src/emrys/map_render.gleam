//// The Feature Map as a table that a person reads.

import emrys/brief.{type Brief}
import emrys/feature_map.{type Feature}
import gleam/int
import gleam/list
import gleam/string

/// "records" gives the count of the records of a feature.
pub fn lines(
  features: List(Feature),
  briefs: List(Brief),
  records: fn(String) -> Int,
) -> List(String) {
  list.flatten([
    [
      "| Feature | Id | Horizon | After | Brief | Records |",
      "| --- | --- | --- | --- | --- | --- |",
    ],
    list.map(features, row(_, briefs, records)),
    maintenance(briefs),
  ])
}

fn row(
  feature: Feature,
  briefs: List(Brief),
  records: fn(String) -> Int,
) -> String {
  let cells = [
    feature.name,
    feature.id,
    feature.horizon,
    or_none(string.join(feature.after, ",")),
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
  case brief.for_feature(briefs, "none") {
    [] -> []
    found -> [
      "",
      "Maintenance briefs (Feature: none): "
        <> string.join(list.map(found, brief.name), " "),
    ]
  }
}
