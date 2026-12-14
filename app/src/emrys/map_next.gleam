//// What can start now. Each feature with the horizon "now" has one line. The
//// lines come from the features and the briefs alone, so that a second kind
//// of work can add its own (product record 0001).

import emrys/brief.{type Brief}
import emrys/feature_map.{type Area, type Feature, Now}
import gleam/list
import gleam/option.{None, Some}
import gleam/string

/// One line for each feature that is now, in the order of the map. A feature
/// of an area names it (engine record 0026).
pub fn lines(map: feature_map.Map, briefs: List(Brief)) -> List(String) {
  let feature_map.Map(areas:, features:) = map
  case list.filter(features, fn(feature) { feature.horizon == Now }) {
    [] -> [
      "No feature has the horizon \"now\". The Product Owner sets the order in "
      <> feature_map.path
      <> ".",
    ]
    now -> list.map(now, line(_, features, areas, briefs))
  }
}

/// The lines of the features of one area, or the fault of an area that the
/// map does not declare.
pub fn lines_of_area(
  map: feature_map.Map,
  briefs: List(Brief),
  word: String,
) -> Result(List(String), String) {
  let feature_map.Map(areas:, features:) = map
  let area = feature_map.AreaId(word)
  case list.any(areas, fn(each) { each.id == area }) {
    False -> Error(feature_map.area_not_in_map(word))
    True ->
      case
        list.filter(features, fn(feature) {
          feature.horizon == Now && feature_map.in_area(feature, area)
        })
      {
        [] ->
          Ok([
            "No feature of the area \""
            <> feature_map.area_name(areas, area)
            <> "\" has the horizon \"now\".",
          ])
        now -> Ok(list.map(now, line(_, features, areas, briefs)))
      }
  }
}

fn line(
  feature: Feature,
  features: List(Feature),
  areas: List(Area),
  briefs: List(Brief),
) -> String {
  let area = case feature.area {
    None -> ""
    Some(id) ->
      ", in \""
      <> feature_map.area_name(areas, id)
      <> "\""
      <> case feature_map.area_owner(areas, id) {
        None -> ""
        Some(owner) -> " (owner: " <> owner <> ")"
      }
  }
  let title = feature.id <> " (" <> feature.name <> ")" <> area <> ": "
  case not_shipped(feature, features), brief.of_feature(briefs, feature.id) {
    [_, ..] as waiting, _ ->
      "wait   "
      <> title
      <> "comes after "
      <> string.join(waiting, " ")
      <> ", which is not shipped"
    [], Ok(found) ->
      "work   "
      <> title
      <> brief.path(found)
      <> " is \""
      <> brief.status(found)
      <> "\". Run: emrys brief next "
      <> brief.name(found)
    [], Error(Nil) ->
      "ready  "
      <> title
      <> "no brief. The Product Owner can start one: emrys brief new <name> "
      <> feature.id
  }
}

/// The features that it comes after and whose code does not work yet: not
/// shipped and not built. One that is not in the map does not work.
fn not_shipped(feature: Feature, features: List(Feature)) -> List(String) {
  list.filter(feature_map.after_all(feature, features), fn(id) {
    !list.any(features, fn(other) {
      other.id == id && feature_map.works(other.horizon)
    })
  })
}
