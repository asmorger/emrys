//// The Feature Map: its text is read as YAML, and checked. This is the one
//// module that calls yamleam (engine record 0004).

import emrys/files.{type Files}
import gleam/int
import gleam/list
import gleam/string
import yamleam
import yamleam/error
import yamleam/exact
import yamleam/node.{
  type ExactNode, ExactBool, ExactList, ExactMap, ExactNull, ExactNumber,
  ExactString,
}

pub const path = "docs/feature-map.yml"

const horizons = ["now", "next", "later", "shipped", "dropped"]

pub type Feature {
  Feature(id: String, name: String, horizon: String, after: List(String))
}

/// The features of the files: none with no map. A map that cannot be read is
/// a fault.
pub fn read(files: Files) -> Result(List(Feature), String) {
  case files.read(path) {
    Error(Nil) -> Ok([])
    Ok(text) -> parse(text)
  }
}

/// The features in the order of the map, or the fault that stops the reading.
pub fn parse(text: String) -> Result(List(Feature), String) {
  case exact.parse(text) {
    Ok(tree) -> Ok(features(tree))
    Error(reason) -> Error(path <> ": " <> describe(reason))
  }
}

fn describe(reason: yamleam.YamlError) -> String {
  error.to_string(reason)
}

fn features(tree: ExactNode) -> List(Feature) {
  case value(tree, "features") {
    ExactList(items) ->
      items
      |> list.map(to_feature)
      |> list.filter(fn(feature) { feature.id != "" })
    _ -> []
  }
}

fn to_feature(item: ExactNode) -> Feature {
  Feature(
    id: scalar(value(item, "id")),
    name: scalar(value(item, "name")),
    horizon: scalar(value(item, "horizon")),
    after: ids(value(item, "after")),
  )
}

fn value(tree: ExactNode, key: String) -> ExactNode {
  case tree {
    ExactMap(pairs) ->
      case list.key_find(pairs, key) {
        Ok(found) -> found
        Error(Nil) -> ExactNull
      }
    _ -> ExactNull
  }
}

fn scalar(found: ExactNode) -> String {
  case found {
    ExactString(text) | ExactNumber(text) -> text
    ExactBool(True) -> "true"
    ExactBool(False) -> "false"
    ExactNull | ExactList(_) | ExactMap(_) -> ""
  }
}

/// A list, or ids with commas between them.
fn ids(found: ExactNode) -> List(String) {
  case found {
    ExactList(items) -> list.map(items, scalar)
    other -> string.split(scalar(other), ",") |> list.map(string.trim)
  }
  |> list.filter(fn(id) { id != "" })
}

/// How many features have the horizon "now".
pub fn count_now(features: List(Feature)) -> Int {
  list.count(features, fn(feature) { feature.horizon == "now" })
}

/// Each fault of the map, in the order that a person corrects them.
pub fn faults(features: List(Feature), now_limit: Int) -> List(String) {
  let known = list.map(features, fn(feature) { feature.id })
  list.flatten([
    duplicates(known),
    list.flat_map(features, feature_faults(_, known)),
    limit_faults(count_now(features), now_limit),
    circles(features, known),
  ])
  |> list.map(fn(text) { path <> ": " <> text })
}

fn duplicates(known: List(String)) -> List(String) {
  let repeated =
    list.unique(known)
    |> list.filter(fn(id) { list.count(known, fn(k) { k == id }) > 1 })
    |> list.sort(string.compare)
  case repeated {
    [] -> []
    _ -> [
      "the id \""
      <> string.join(repeated, " ")
      <> "\" is used two times. Each feature has one id.",
    ]
  }
}

fn feature_faults(feature: Feature, known: List(String)) -> List(String) {
  let id = feature.id
  let named = "feature \"" <> id <> "\" "
  list.flatten([
    when(
      !is_slug(id),
      "the id \"" <> id <> "\" must be lower case words with hyphens.",
    ),
    when(
      !list.contains(horizons, feature.horizon),
      named
        <> "has the horizon \""
        <> feature.horizon
        <> "\". Use now, next, later, shipped, or dropped.",
    ),
    when(feature.name == "", named <> "has no name."),
    list.flat_map(feature.after, fn(dependency) {
      list.append(
        when(
          !list.contains(known, dependency),
          named
            <> "comes after \""
            <> dependency
            <> "\", which is not in the map.",
        ),
        when(dependency == id, named <> "comes after itself."),
      )
    }),
  ])
}

fn limit_faults(now: Int, limit: Int) -> List(String) {
  when(
    now > limit,
    int.to_string(now)
      <> " features have the horizon \"now\". The limit is "
      <> int.to_string(limit)
      <> " (tools/settings.env). Move a feature to \"next\".",
  )
}

fn circles(features: List(Feature), known: List(String)) -> List(String) {
  let free = resolve(features, known, [])
  known
  |> list.filter(fn(id) { !list.contains(free, id) })
  |> list.map(fn(id) { "the dependencies of \"" <> id <> "\" make a circle." })
}

/// The ids whose dependencies all resolve. A dependency on itself, or on an
/// id that is not in the map, has its own fault and is no circle.
fn resolve(
  features: List(Feature),
  known: List(String),
  free: List(String),
) -> List(String) {
  let next =
    list.filter(features, fn(feature) {
      list.contains(free, feature.id)
      || list.all(feature.after, fn(dependency) {
        dependency == feature.id
        || !list.contains(known, dependency)
        || list.contains(free, dependency)
      })
    })
    |> list.map(fn(feature) { feature.id })
    |> list.unique
  case list.length(next) == list.length(free) {
    True -> next
    False -> resolve(features, known, next)
  }
}

fn when(wrong: Bool, text: String) -> List(String) {
  case wrong {
    True -> [text]
    False -> []
  }
}

/// Lower case words with hyphens: "checklist-progress".
pub fn is_slug(id: String) -> Bool {
  string.split(id, "-")
  |> list.all(fn(word) {
    word != ""
    && list.all(string.to_graphemes(word), string.contains(
      "abcdefghijklmnopqrstuvwxyz0123456789",
      _,
    ))
  })
}

/// The fault of a feature that the map does not have.
pub fn not_in_map(id: String) -> String {
  "Feature \"" <> id <> "\" is not in " <> path <> "."
}
