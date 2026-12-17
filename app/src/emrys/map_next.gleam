//// What can start now. Each feature with the horizon "now" has one line. The
//// lines come from the features and the briefs alone, so that a second kind
//// of work can add its own (product record 0001).

import emrys/brief.{type Brief}
import emrys/feature_map.{type Area, type Feature, Now}
import emrys/paths.{type Paths}
import emrys/report.{Noted}
import emrys/worktree_work.{type Held}
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string

/// One line for each feature that is now, in the order of the map. A feature
/// of an area names it (engine record 0026).
pub fn lines(
  paths: Paths,
  map: feature_map.Map,
  briefs: List(Brief),
  held: List(Held),
  feature_of: fn(Held) -> brief.FeatureRef,
) -> List(String) {
  let feature_map.Map(areas:, features:) = map
  case list.filter(features, fn(feature) { feature.horizon == Now }) {
    [] -> [
      "No feature has the horizon \"now\". The Product Owner sets the order in "
      <> feature_map.path(paths)
      <> ".",
    ]
    now -> list.map(now, line(_, features, areas, briefs, held))
  }
  |> list.append(notes(briefs, held, feature_of, fn(_) { True }))
}

/// One note for each worktree that is on the branch of a brief that this
/// folder does not have. The feature of the brief is read from the commits
/// of that branch, and only for such a worktree.
fn notes(
  briefs: List(Brief),
  held: List(Held),
  feature_of: fn(Held) -> brief.FeatureRef,
  is_shown: fn(brief.FeatureRef) -> Bool,
) -> List(String) {
  list.filter(held, fn(each) {
    !list.any(briefs, fn(found) { brief.name(found) == each.name })
  })
  |> list.filter_map(fn(each) {
    let feature = feature_of(each)
    case is_shown(feature) {
      False -> Error(Nil)
      True ->
        Ok(
          report.render(Noted(
            "The worktree "
            <> each.folder
            <> " is on "
            <> each.branch
            <> ", with the brief "
            <> each.name
            <> case feature {
              brief.OfFeature(id) -> " of the feature \"" <> id <> "\""
              brief.Maintenance | brief.NoFeature -> ""
            }
            <> ". This folder does not have that brief.",
          )),
        )
    }
  })
}

/// The lines of the features of one area, or the fault of an area that the
/// map does not declare.
pub fn lines_of_area(
  paths: Paths,
  map: feature_map.Map,
  briefs: List(Brief),
  held: List(Held),
  feature_of: fn(Held) -> brief.FeatureRef,
  word: String,
) -> Result(List(String), String) {
  let feature_map.Map(areas:, features:) = map
  let area = feature_map.AreaId(word)
  case list.any(areas, fn(each) { each.id == area }) {
    False -> Error(feature_map.area_not_in_map(paths, word))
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
        now -> Ok(list.map(now, line(_, features, areas, briefs, held)))
      }
      |> result.map(list.append(
        _,
        notes(briefs, held, feature_of, fn(feature) {
          case feature {
            brief.OfFeature(id) ->
              list.any(features, fn(each) {
                each.id == id && feature_map.in_area(each, area)
              })
            brief.Maintenance | brief.NoFeature -> False
          }
        }),
      ))
  }
}

fn line(
  feature: Feature,
  features: List(Feature),
  areas: List(Area),
  briefs: List(Brief),
  held: List(Held),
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
  case not_shipped(feature, features), in_order(feature, briefs) {
    [_, ..] as waiting, _ ->
      "wait   "
      <> title
      <> "comes after "
      <> string.join(waiting, " ")
      <> ", which is not shipped"
    [], First(found, then, not_queued) ->
      "work   "
      <> title
      <> brief.path(found)
      <> " is \""
      <> brief.status(found)
      <> "\". Run: emrys brief next "
      <> brief.name(found)
      <> names_after(". Then: ", then)
      <> names_after(". Not in the queue: ", not_queued)
      <> case worktree_work.of(held, brief.name(found)) {
        Ok(place) -> ". In the folder " <> worktree_work.place(place)
        Error(Nil) -> ""
      }
    [], NoOrder(names) ->
      "wait   "
      <> title
      <> "the briefs "
      <> and_list(names)
      <> " have no order. The Product Owner decides it. Then: emrys map queue "
      <> feature.id
      <> " <names in order>"
    [], NoBrief ->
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

/// The briefs of a feature, as its queue orders them.
pub type InOrder {
  /// The feature has no brief.
  NoBrief
  /// The brief that is first, the names after it in the queue, and the
  /// names of the briefs that the queue does not have.
  First(brief: Brief, then: List(String), not_queued: List(String))
  /// More than one brief, and the queue names none of them.
  NoOrder(names: List(String))
}

/// The order of the briefs of a feature. One brief needs no queue. A name
/// of the queue with no brief is passed over: that brief is closed, or not
/// here yet.
pub fn in_order(feature: Feature, briefs: List(Brief)) -> InOrder {
  let open = brief.for_feature(briefs, feature.id)
  let queued =
    list.filter_map(feature.queue, fn(name) {
      list.find(open, fn(each) { brief.name(each) == name })
    })
  let not_queued =
    list.filter(open, fn(each) { !list.contains(queued, each) })
    |> list.map(brief.name)
  case open, queued {
    [], _ -> NoBrief
    [only], _ -> First(only, [], [])
    _, [] -> NoOrder(not_queued)
    _, [first, ..rest] -> First(first, list.map(rest, brief.name), not_queued)
  }
}

fn names_after(words: String, names: List(String)) -> String {
  case names {
    [] -> ""
    _ -> words <> string.join(names, ", ")
  }
}

/// "y and z", or "x, y and z".
fn and_list(names: List(String)) -> String {
  case list.reverse(names) {
    [last, before, ..more] ->
      string.join(list.reverse([before, ..more]), ", ") <> " and " <> last
    _ -> string.join(names, "")
  }
}
