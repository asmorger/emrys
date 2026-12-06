//// What can start now. Each feature with the horizon "now" has one line. The
//// lines come from the features and the briefs alone, so that a second kind
//// of work can add its own (product record 0001).

import emrys/brief.{type Brief}
import emrys/feature_map.{type Feature}
import gleam/list
import gleam/string

/// One line for each feature that is now, in the order of the map.
pub fn lines(features: List(Feature), briefs: List(Brief)) -> List(String) {
  case list.filter(features, fn(feature) { feature.horizon == "now" }) {
    [] -> [
      "No feature has the horizon \"now\". The Product Owner sets the order in "
      <> feature_map.path
      <> ".",
    ]
    now -> list.map(now, line(_, features, briefs))
  }
}

fn line(
  feature: Feature,
  features: List(Feature),
  briefs: List(Brief),
) -> String {
  let title = feature.id <> " (" <> feature.name <> "): "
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
      <> found.0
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

/// The features that it comes after and that are not shipped. One that is not
/// in the map is not shipped.
fn not_shipped(feature: Feature, features: List(Feature)) -> List(String) {
  list.filter(feature.after, fn(id) {
    !list.any(features, fn(other) {
      other.id == id && other.horizon == "shipped"
    })
  })
}
