//// The files that a person or an agent reads for a brief or for a feature.

import emrys/brief
import emrys/checks
import emrys/document
import emrys/feature_map.{type AreaId, type Feature}
import emrys/feature_work
import emrys/files.{type Files}
import emrys/git.{type Change, Deleted, Edited}
import emrys/kind
import emrys/new_records
import emrys/paths
import emrys/record
import emrys/settings
import emrys/specification
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// The lines, or the fault that a person corrects first.
pub fn lines(files: Files, name: String) -> Result(List(String), String) {
  use features <- result.try(feature_map.read(files))
  let places = paths.read(files)
  let path = checks.brief_path(files, name)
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
            feature_map.path(places),
          ],
          records(files, feature_work.stacks(text, settings.read(files))),
          area_records(files, brief.feature_of_text(text)),
          model(files, text, "this brief"),
          feature_lines(files, brief.feature_of_text(text), features),
          since_the_plan(files, brief.parse(path, text)),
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
            feature_map.path(places),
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
        <> "\" is not a brief in "
        <> paths.docs(places, "briefs")
        <> " and not a feature id in "
        <> feature_map.path(places)
        <> ".",
      )
  }
}

/// For a brief with the last status, the files that its plan names and that
/// changed since the last commit of the brief. None before that status, with
/// no git, and with no commit of the brief.
fn since_the_plan(files: Files, found: brief.Brief) -> List(String) {
  case brief.status(found) == kind.last(feature_work.shape()) {
    False -> []
    True ->
      case git.last_commit_of(files, brief.path(found)) {
        Error(Nil) -> []
        Ok(commit) ->
          plan_lines(
            brief.text(found),
            commit,
            git.changes_since(files, commit),
          )
      }
  }
}

/// The lines about the plan of a brief: each changed file that the text of
/// the brief names, with each row of "Verified facts" that names it.
pub fn plan_lines(
  text: String,
  commit: String,
  changes: List(Change),
) -> List(String) {
  let id = string.slice(commit, 0, 7)
  let facts = document.section(text, "Verified facts") |> document.rows
  case
    list.filter(changes, fn(change) { names(text, git.changed_path(change)) })
  {
    [] -> [
      "# No file that the plan of this brief names changed since the plan (commit "
      <> id
      <> ").",
    ]
    named -> {
      let #(count, one) = case named {
        [_] -> #("1 file that it names", "it")
        _ -> #(
          int.to_string(list.length(named)) <> " files that it names",
          "one",
        )
      }
      [
        "# Since the plan of this brief (commit "
          <> id
          <> "), "
          <> count
          <> " changed. Verify again each fact that names "
          <> one
          <> ", before you write code:",
        ..list.flat_map(named, fn(change) {
          let path = git.changed_path(change)
          let line = case change {
            Edited(_) -> path
            Deleted(_) -> "# " <> path <> " is deleted"
          }
          let rows =
            list.filter(facts, fn(row) { names(string.join(row, "|"), path) })
          [
            line,
            ..case rows {
              [] -> ["#   no row of \"Verified facts\" names it"]
              _ ->
                list.map(rows, fn(row) {
                  "#   the fact \"" <> document.cell_text(row, 1) <> "\""
                })
            }
          ]
        })
      ]
    }
  }
}

/// A text names a path when it has the whole path: no letter, digit, "/",
/// "_", "-" or "." is before it, and no letter, digit, "/", "_" or "-" is
/// after it. A "." after it ends a sentence, when no such character follows.
pub fn names(text: String, path: String) -> Bool {
  case path {
    "" -> False
    _ ->
      string.split(text, path)
      |> list.window_by_2
      |> list.any(fn(pair) {
        let before = string.last(pair.0) |> result.unwrap(" ")
        let after = case string.to_graphemes(string.slice(pair.1, 0, 2)) {
          [".", next] -> next
          [next, ..] -> next
          [] -> " "
        }
        !in_a_path(before) && before != "." && !in_a_path(after)
      })
  }
}

fn in_a_path(character: String) -> Bool {
  case character {
    "/" | "_" | "-" -> True
    _ ->
      string.lowercase(character) != string.uppercase(character)
      || result.is_ok(int.parse(character))
  }
}

fn has(features: List(Feature), id: String) -> Bool {
  list.any(features, fn(feature) { feature.id == id })
}

fn records(files: Files, stacks: List(String)) -> List(String) {
  list.flat_map(["product", ..stacks], fn(level) {
    in_force(files, record.folder(paths.read(files)) <> "/" <> level)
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
      case
        in_force(
          files,
          record.folder(paths.read(files)) <> "/areas/" <> area.text,
        )
      {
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
  in_force(files, record.folder(paths.read(files)) <> "/features/" <> id)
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
