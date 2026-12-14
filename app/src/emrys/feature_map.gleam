//// The Feature Map: its text is read as YAML, and checked. This is the one
//// module that calls yamleam (engine record 0004).

import emrys/files.{type Files}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import yamleam
import yamleam/error
import yamleam/exact
import yamleam/node.{
  type ExactNode, ExactBool, ExactList, ExactMap, ExactNull, ExactNumber,
  ExactString,
}

pub const path = "docs/feature-map.yml"

/// The horizon of a feature (engine record 0028). Built is a feature that
/// works and has no specification yet: code that existed before emrys.
/// Other is a text that the map does not allow: the map still reads, and the
/// check reports it.
pub type Horizon {
  Now
  Next
  Later
  Shipped
  Built
  Dropped
  Other(text: String)
}

/// The text of a horizon, as the map writes it.
pub fn horizon_text(horizon: Horizon) -> String {
  case horizon {
    Now -> "now"
    Next -> "next"
    Later -> "later"
    Shipped -> "shipped"
    Built -> "built"
    Dropped -> "dropped"
    Other(text) -> text
  }
}

/// The code of the feature works: it is shipped, or it is built. A feature
/// that comes after it can start.
pub fn works(horizon: Horizon) -> Bool {
  case horizon {
    Shipped | Built -> True
    Now | Next | Later | Dropped | Other(_) -> False
  }
}

fn to_horizon(text: String) -> Horizon {
  case text {
    "now" -> Now
    "next" -> Next
    "later" -> Later
    "shipped" -> Shipped
    "built" -> Built
    "dropped" -> Dropped
    _ -> Other(text)
  }
}

/// The id of an area (engine record 0028). It is a type of its own, so that
/// an id of an area is never taken for the id of a feature.
pub type AreaId {
  AreaId(text: String)
}

/// A feature names the id of its area, or none. It comes after the features
/// of "after", and after each feature of the areas of "after_areas".
pub type Feature {
  Feature(
    id: String,
    name: String,
    horizon: Horizon,
    after: List(String),
    area: Option(AreaId),
    after_areas: List(AreaId),
    /// The outcome, as the map writes it, or none.
    outcome: Option(String),
  )
}

/// The limit of "now" of an area: none, a whole number above 0, or a text
/// that is not one, which the check reports.
pub type AreaLimit {
  NoLimit
  Limit(Int)
  BadLimit(text: String)
}

fn to_limit(text: String) -> AreaLimit {
  case text, int.parse(text) {
    "", _ -> NoLimit
    _, Ok(limit) if limit > 0 -> Limit(limit)
    _, _ -> BadLimit(text)
  }
}

/// An area of features (engine record 0026), and its owner, if the map names
/// one.
pub type Area {
  Area(id: AreaId, name: String, limit: AreaLimit, owner: Option(String))
}

/// A feature of this area.
pub fn in_area(feature: Feature, area: AreaId) -> Bool {
  feature.area == Some(area)
}

/// The areas and the features of the map, in its order.
pub type Map {
  Map(areas: List(Area), features: List(Feature))
}

/// The features of the files: none with no map. A map that cannot be read is
/// a fault.
pub fn read(files: Files) -> Result(List(Feature), String) {
  case files.read(path) {
    Error(Nil) -> Ok([])
    Ok(text) -> parse(text)
  }
}

/// The areas and the features of the map, or the fault that stops the
/// reading. No map is a map with no areas and no features.
pub fn read_map(files: Files) -> Result(Map, String) {
  case files.read(path) {
    Error(Nil) -> Ok(Map([], []))
    Ok(text) -> parse_map(text)
  }
}

/// The features in the order of the map, or the fault that stops the reading.
pub fn parse(text: String) -> Result(List(Feature), String) {
  parse_map(text) |> result.map(fn(map) { map.features })
}

/// The areas and the features of the map, or the fault that stops the
/// reading.
pub fn parse_map(text: String) -> Result(Map, String) {
  case exact.parse(text) {
    Ok(tree) -> Ok(Map(areas(tree), features(tree)))
    Error(reason) -> Error(path <> ": " <> describe(reason))
  }
}

fn areas(tree: ExactNode) -> List(Area) {
  case value(tree, "areas") {
    ExactList(items) ->
      items
      |> list.map(fn(item) {
        Area(
          id: AreaId(scalar(value(item, "id"))),
          name: scalar(value(item, "name")),
          limit: to_limit(scalar(value(item, "limit"))),
          owner: optional(scalar(value(item, "owner"))),
        )
      })
      |> list.filter(fn(area) { area.id != AreaId("") })
    _ -> []
  }
}

/// The owner of an area, or none when it has none or the map does not
/// declare it.
pub fn area_owner(areas: List(Area), id: AreaId) -> Option(String) {
  case list.find(areas, fn(area) { area.id == id }) {
    Ok(area) -> area.owner
    Error(Nil) -> None
  }
}

/// The name of an area, or its id when the map has no area with that id.
pub fn area_name(areas: List(Area), id: AreaId) -> String {
  case list.find(areas, fn(area) { area.id == id }) {
    Ok(area) -> area.name
    Error(Nil) -> id.text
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
    horizon: to_horizon(scalar(value(item, "horizon"))),
    after: ids(value(item, "after")),
    area: optional(scalar(value(item, "area"))) |> option.map(AreaId),
    after_areas: ids(value(item, "after_areas")) |> list.map(AreaId),
    outcome: optional(scalar(value(item, "outcome"))),
  )
}

/// Each feature that this one comes after: the features of "after", then
/// the features of the areas of "after_areas", in the order of the map.
pub fn after_all(feature: Feature, features: List(Feature)) -> List(String) {
  let of_areas =
    features
    |> list.filter(fn(other) {
      other.id != feature.id
      && case other.area {
        Some(area) -> list.contains(feature.after_areas, area)
        None -> False
      }
    })
    |> list.map(fn(other) { other.id })
  list.unique(list.append(feature.after, of_areas))
}

fn optional(text: String) -> Option(String) {
  case text {
    "" -> None
    _ -> Some(text)
  }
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
  list.count(features, fn(feature) { feature.horizon == Now })
}

/// A fault of the map (engine record 0028). `describe_fault` gives its words.
pub type MapFault {
  /// Feature ids that more than one feature has, in order.
  FeatureIdTwice(ids: List(String))
  FeatureIdNotSlug(id: String)
  HorizonNotAllowed(feature: String, text: String)
  FeatureHasNoName(feature: String)
  AfterUnknownFeature(feature: String, after: String)
  AfterItself(feature: String)
  AfterUnknownArea(feature: String, area: String)
  AfterOwnArea(feature: String, area: String)
  /// The map has areas, and this feature names none.
  FeatureHasNoArea(feature: String)
  FeatureInUnknownArea(feature: String, area: String)
  /// Area ids that more than one area has, in order.
  AreaIdTwice(ids: List(String))
  AreaIdNotSlug(id: String)
  AreaHasNoName(area: String)
  AreaLimitNotAllowed(area: String, text: String)
  AreaOverLimit(name: String, now: Int, limit: Int)
  OverNowLimit(now: Int, limit: Int)
  InCircle(feature: String)
}

/// Each fault of the map, in the order that a person corrects them.
pub fn map_faults(map: Map, now_limit: Int) -> List(MapFault) {
  let Map(areas:, features:) = map
  let known = list.map(features, fn(feature) { feature.id })
  let area_ids = list.map(areas, fn(area) { area.id })
  list.flatten([
    repeated(known) |> when_any(FeatureIdTwice),
    list.flat_map(features, feature_faults(_, known, area_ids)),
    repeated(list.map(area_ids, fn(id) { id.text }))
      |> when_any(AreaIdTwice),
    list.flat_map(areas, area_faults(_, features)),
    when(
      count_now(features) > now_limit,
      OverNowLimit(count_now(features), now_limit),
    ),
    circles(features, known),
  ])
}

/// The words of each fault of the map, with its path.
pub fn faults(map: Map, now_limit: Int) -> List(String) {
  map_faults(map, now_limit) |> list.map(describe_fault)
}

/// The words of a fault of the map, with its path.
pub fn describe_fault(fault: MapFault) -> String {
  let feature = fn(id) { "feature \"" <> id <> "\" " }
  let area = fn(id) { "area \"" <> id <> "\" " }
  let twice = fn(what, ids, each) {
    what
    <> " \""
    <> string.join(ids, " ")
    <> "\" is used two times. Each "
    <> each
    <> " has one id."
  }
  let text = case fault {
    FeatureIdTwice(ids) -> twice("the id", ids, "feature")
    FeatureIdNotSlug(id) ->
      "the id \"" <> id <> "\" must be lower case words with hyphens."
    HorizonNotAllowed(id, text) ->
      feature(id)
      <> "has the horizon \""
      <> text
      <> "\". Use now, next, later, shipped, built, or dropped."
    FeatureHasNoName(id) -> feature(id) <> "has no name."
    AfterUnknownFeature(id, after) ->
      feature(id) <> "comes after \"" <> after <> "\", which is not in the map."
    AfterItself(id) -> feature(id) <> "comes after itself."
    AfterUnknownArea(id, name) ->
      feature(id)
      <> "comes after the area \""
      <> name
      <> "\", which is not in the map."
    AfterOwnArea(id, name) ->
      feature(id) <> "comes after its own area \"" <> name <> "\"."
    FeatureHasNoArea(id) ->
      feature(id)
      <> "has no area. The map has areas, so each feature names one."
    FeatureInUnknownArea(id, name) ->
      feature(id)
      <> "names the area \""
      <> name
      <> "\", which is not in the map."
    AreaIdTwice(ids) -> twice("the area id", ids, "area")
    AreaIdNotSlug(id) ->
      "the area id \"" <> id <> "\" must be lower case words with hyphens."
    AreaHasNoName(id) -> area(id) <> "has no name."
    AreaLimitNotAllowed(id, text) ->
      area(id)
      <> "has the limit \""
      <> text
      <> "\". Use a whole number above 0."
    AreaOverLimit(name, now, limit) ->
      int.to_string(now)
      <> " features of the area \""
      <> name
      <> "\" have the horizon \"now\". The limit of the area is "
      <> int.to_string(limit)
      <> ". Move a feature to \"next\"."
    OverNowLimit(now, limit) ->
      int.to_string(now)
      <> " features have the horizon \"now\". The limit is "
      <> int.to_string(limit)
      <> " (tools/settings.env). Move a feature to \"next\"."
    InCircle(id) -> "the dependencies of \"" <> id <> "\" make a circle."
  }
  path <> ": " <> text
}

/// The ids that are there more than one time, sorted.
fn repeated(known: List(String)) -> List(String) {
  list.unique(known)
  |> list.filter(fn(id) { list.count(known, fn(k) { k == id }) > 1 })
  |> list.sort(string.compare)
}

fn when_any(ids: List(String), fault: fn(List(String)) -> MapFault) {
  case ids {
    [] -> []
    _ -> [fault(ids)]
  }
}

/// The area of a feature: none is a fault only when the map has areas
/// (engine record 0026).
fn area_of_feature(feature: Feature, area_ids: List(AreaId)) -> List(MapFault) {
  case area_ids, feature.area {
    [], _ -> []
    _, None -> [FeatureHasNoArea(feature.id)]
    _, Some(area) ->
      when(
        !list.contains(area_ids, area),
        FeatureInUnknownArea(feature.id, area.text),
      )
  }
}

fn area_faults(area: Area, features: List(Feature)) -> List(MapFault) {
  let limit = case area.limit {
    NoLimit -> []
    Limit(limit) -> {
      let now =
        list.count(features, fn(feature) {
          in_area(feature, area.id) && feature.horizon == Now
        })
      when(now > limit, AreaOverLimit(area.name, now, limit))
    }
    BadLimit(text) -> [AreaLimitNotAllowed(area.id.text, text)]
  }
  list.flatten([
    when(!is_slug(area.id.text), AreaIdNotSlug(area.id.text)),
    when(area.name == "", AreaHasNoName(area.id.text)),
    limit,
  ])
}

fn feature_faults(
  feature: Feature,
  known: List(String),
  area_ids: List(AreaId),
) -> List(MapFault) {
  let id = feature.id
  list.flatten([
    when(!is_slug(id), FeatureIdNotSlug(id)),
    case feature.horizon {
      Other(text) -> [HorizonNotAllowed(id, text)]
      Now | Next | Later | Shipped | Built | Dropped -> []
    },
    when(feature.name == "", FeatureHasNoName(id)),
    list.flat_map(feature.after, fn(dependency) {
      list.append(
        when(
          !list.contains(known, dependency),
          AfterUnknownFeature(id, dependency),
        ),
        when(dependency == id, AfterItself(id)),
      )
    }),
    list.flat_map(feature.after_areas, fn(area) {
      list.append(
        when(!list.contains(area_ids, area), AfterUnknownArea(id, area.text)),
        when(feature.area == Some(area), AfterOwnArea(id, area.text)),
      )
    }),
    area_of_feature(feature, area_ids),
  ])
}

fn circles(features: List(Feature), known: List(String)) -> List(MapFault) {
  let free = resolve(features, known, [])
  known
  |> list.filter(fn(id) { !list.contains(free, id) })
  |> list.map(InCircle)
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
      || list.all(after_all(feature, features), fn(dependency) {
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

fn when(wrong: Bool, fault: a) -> List(a) {
  case wrong {
    True -> [fault]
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

pub fn area_not_in_map(id: String) -> String {
  "Area \"" <> id <> "\" is not in " <> path <> "."
}
