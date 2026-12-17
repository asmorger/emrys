//// The five checks of the files of the process. Each one gives its lines.

import emrys/brief.{type Brief}
import emrys/brief_limit
import emrys/discovery
import emrys/feature_map
import emrys/feature_work
import emrys/files.{type Files}
import emrys/issue
import emrys/kind
import emrys/long_sentences
import emrys/paths.{type Paths}
import emrys/record
import emrys/report.{type Said, Done, Failed, Text, Warned}
import emrys/settings
import emrys/specification
import emrys/ticket_words
import emrys/trackers
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import gleam/string

pub type Printed {
  Line(said: Said)
  Fault(text: String)
  /// A fault that is only a warning when its file is not changed.
  FileFault(path: String, text: String)
}

/// All five, in the order of the gate. The map says "ok" only when no check
/// before it has a fault, and no specification file gives no line.
pub fn all(files: Files) -> List(Printed) {
  combine(files, fn(printed) { printed })
}

/// All five. A fault of a file that is not changed is a warning. With no git,
/// each file counts as changed.
pub fn changed(files: Files) -> List(Printed) {
  case files.changed() {
    Error(Nil) -> all(files)
    Ok(paths) -> combine(files, list.map(_, warn_if_not_changed(_, paths)))
  }
}

fn combine(
  files: Files,
  soften: fn(List(Printed)) -> List(Printed),
) -> List(Printed) {
  // With a map that does not read, each other check would blame its file for
  // a feature that the map can have.
  use _ <- or_fault_of_map(files, of_settings(files))
  let before =
    list.flatten([
      of_settings(files),
      soften(list.append(briefs(files, []), records(files, []))),
    ])
  let map = case list.any(before, is_fault) {
    True -> list.filter(map(files), is_fault)
    False -> map(files)
  }
  let specifications = case specification_paths(files) {
    [] -> []
    _ -> soften(specifications(files))
  }
  list.flatten([before, map, specifications, soften(notes(files))])
}

/// The faults of the file of the settings: two files, and each fault of
/// emrys.toml (engine record 0045).
pub fn of_settings(files: Files) -> List(Printed) {
  list.append(
    case settings.two_files(files) {
      True -> [Fault(settings.two_files_fault)]
      False -> []
    },
    list.append(
      settings.read(files)
        |> settings.faults
        |> list.map(fn(fault) { Fault(settings.describe_fault(fault)) }),
      ticket_system(settings.read(files)),
    ),
  )
}

/// A decision needs settings with no fault, and a map that reads. A wrong
/// value reads as the default, and the default can merge into main. The
/// faults are the ones that `emrys check` gives.
pub fn can_decide(files: Files) -> Result(Nil, List(Said)) {
  use _ <- result.try(settings_for_a_decision(files))
  feature_map.read(files)
  |> result.replace(Nil)
  |> result.map_error(fn(fault) {
    [
      Failed(fault),
      Failed("Nothing changed. Correct the map, then run this command again."),
    ]
  })
}

fn settings_for_a_decision(files: Files) -> Result(Nil, List(Said)) {
  let faults =
    list.filter_map(of_settings(files), fn(printed) {
      case printed {
        Fault(text:) | FileFault(text:, ..) -> Ok(Failed(text))
        Line(_) -> Error(Nil)
      }
    })
  case faults {
    [] -> Ok(Nil)
    _ ->
      Error(
        list.append(faults, [
          Failed(
            "Nothing changed. Correct the settings, then run this command again.",
          ),
        ]),
      )
  }
}

/// The fault of a ticket system that emrys does not know (feature
/// ticket-forms).
fn ticket_system(env: settings.Settings) -> List(Printed) {
  case ticket_words.system(settings.ticket_system(env)) {
    ticket_words.UnknownSystem(text:) -> [
      Fault(
        settings.path
        <> ": ticket_system is \""
        <> text
        <> "\". Use "
        <> ticket_words.systems
        <> ".",
      ),
    ]
    ticket_words.AzureBoards | ticket_words.GitHubIssues -> []
  }
  |> list.append(
    case
      issue.create(
        ticket_words.system(settings.ticket_system(env)),
        settings.create_tickets(env),
      )
    {
      issue.NotPossible -> [Fault(issue.not_possible(settings.path))]
      issue.WithGh | issue.NoCreate -> []
    },
  )
  |> list.append(
    case settings.first_ticket_status(env), settings.create_tickets(env) {
      option.Some(_), False -> [
        Fault(issue.status_with_no_create(settings.path)),
      ]
      _, _ -> []
    },
  )
}

pub fn is_fault(printed: Printed) -> Bool {
  case printed {
    Line(_) -> False
    Fault(_) | FileFault(..) -> True
  }
}

fn warn_if_not_changed(printed: Printed, changed: List(String)) -> Printed {
  case printed {
    FileFault(path:, text:) ->
      case list.contains(changed, path) {
        True -> printed
        False -> Line(Warned(text))
      }
    Line(_) | Fault(_) -> printed
  }
}

// The map

pub fn map(files: Files) -> List(Printed) {
  case the_map(files) {
    Error(fault) -> [Fault(fault)]
    Ok(map) -> {
      let features = map.features
      let env = settings.read(files)
      let paths = paths.of(env)
      let limit = feature_map.NowLimit(settings.now_limit(env), settings.path)
      let tickets =
        feature_map.ticket_faults(
          map,
          files.read(feature_map.path(paths)) |> result.unwrap(""),
          ticket_words.system(settings.ticket_system(env)),
        )
        |> list.map(feature_map.describe_fault_at(paths, _))
      let faults =
        list.flatten([
          feature_map.faults_of(paths, map, limit),
          tickets,
          feature_work.against_map(brief_texts(files), features),
        ])
      case faults {
        [] -> [
          Line(Done(
            feature_map.path(paths)
            <> " ("
            <> int.to_string(list.length(features))
            <> " features, "
            <> int.to_string(feature_map.count_now(features))
            <> " now)",
          )),
        ]
        _ -> list.map(faults, Fault)
      }
    }
  }
}

/// The features of the map, or the fault that stops the reading.
pub fn features(files: Files) -> Result(List(feature_map.Feature), String) {
  the_map(files) |> result.map(fn(map) { map.features })
}

/// The areas and the features of the map, or the fault that stops the
/// reading.
pub fn the_map(files: Files) -> Result(feature_map.Map, String) {
  let paths = paths.read(files)
  let path = feature_map.path(paths)
  use text <- result.try(
    files.read(path) |> result.replace_error(path <> " does not exist."),
  )
  feature_map.parse_map_at(paths, text)
}

/// What a check says with the ids of the features of the map. With a map that
/// does not read, it says these lines and the fault of the map, and nothing
/// else. No map is a map with no feature.
fn or_fault_of_map(
  files: Files,
  before: List(Printed),
  check: fn(List(String)) -> List(Printed),
) -> List(Printed) {
  case feature_map.read(files) {
    Error(fault) -> list.append(before, [Fault(fault)])
    Ok(features) -> check(list.map(features, fn(feature) { feature.id }))
  }
}

// The records

/// The named records, or all records.
pub fn records(files: Files, paths: List(String)) -> List(Printed) {
  use ids <- or_fault_of_map(files, [])
  let places = paths.read(files)
  let paths = case paths {
    [] ->
      files.list(record.folder(places))
      |> list.filter(string.ends_with(_, ".md"))
      |> list.sort(string.compare)
    _ -> list.map(paths, with_slashes)
  }
  let area_ids =
    the_map(files)
    |> result.map(fn(map) { list.map(map.areas, fn(area) { area.id.text }) })
    |> result.unwrap([])
  let exists = fn(path) { result.is_ok(files.read(path)) }
  // Each folder of the checked records is listed one time.
  let folders =
    paths
    |> list.map(folder_of)
    |> list.unique
    |> list.map(fn(folder) { #(folder, files.in_folder(files, folder)) })
  let checks =
    list.map(paths, fn(path) {
      case files.read(path) {
        Ok(text) -> #(
          1,
          list.flatten([
            record.faults_at(places, path, text, exists, ids),
            record.area_folder_faults(places, path, area_ids),
            record.number_faults(
              path,
              list.key_find(folders, folder_of(path)) |> result.unwrap([]),
            ),
          ])
            |> list.map(FileFault(path, _)),
        )
        Error(Nil) -> #(0, [Fault(path <> " does not exist.")])
      }
    })
  let count = list.fold(checks, 0, fn(sum, check) { sum + check.0 })
  list.append(list.flat_map(checks, fn(check) { check.1 }), [
    Line(Done("checked " <> int.to_string(count) <> " records")),
  ])
}

/// The folder of a path: all before its last "/".
fn folder_of(path: String) -> String {
  case string.split(path, "/") |> list.reverse {
    [_, ..before] -> list.reverse(before) |> string.join("/")
    [] -> path
  }
}

/// The count of the records in the folder of a feature.
pub fn record_count(files: Files, feature: String) -> Int {
  files.in_folder(
    files,
    record.folder(paths.read(files)) <> "/features/" <> feature,
  )
  |> list.length
}

// The specification files

/// A file that carries no feature id of the map is a fault. While the map
/// has no feature, the example of a template is expected: no id can make it
/// correct.
pub fn specifications(files: Files) -> List(Printed) {
  use ids <- or_fault_of_map(files, [])
  let no_feature = case the_map(files) {
    Ok(map) -> map.features == []
    Error(_) -> False
  }
  let paths = specification_paths(files)
  let places = specification_places(files)
  let of_emrys = paths.read(files)
  list.append(
    list.flat_map(paths, fn(path) {
      let text = files.read(path) |> result.unwrap("")
      let form = specification.form_of(places, path)
      case no_feature && specification.is_example(text, form) {
        True -> [Line(Warned(specification.waiting_example(of_emrys, path)))]
        False ->
          specification.faults(of_emrys, path, text, form, ids)
          |> list.map(FileFault(path, _))
      }
    }),
    [
      Line(Done(
        "checked "
        <> int.to_string(list.length(paths))
        <> " specification files for a feature id",
      )),
    ],
  )
}

/// The folders that can hold specification files.
pub fn specification_folders(files: Files) -> List(String) {
  settings.read(files)
  |> specification.places
  |> list.map(fn(place) { place.folder })
}

/// The places of the specification files, from the settings.
pub fn specification_places(files: Files) -> List(specification.Place) {
  settings.read(files) |> specification.places
}

pub fn specification_paths(files: Files) -> List(String) {
  settings.read(files)
  |> specification.places
  |> specification.files(files.list)
}

// The discovery notes

/// The faults and the warnings of the notes, then their count. No note gives
/// no line.
pub fn notes(files: Files) -> List(Printed) {
  case discovery.notes(files) {
    [] -> []
    notes -> {
      use ids <- or_fault_of_map(files, [])
      let paths = paths.read(files)
      list.append(
        list.flat_map(notes, fn(note) {
          case discovery.faults(note, ids) {
            [] ->
              case discovery.state(note) {
                discovery.Expired -> [Line(Warned(discovery.expired(note)))]
                discovery.Inbox | discovery.Open -> []
              }
            faults ->
              list.map(faults, fn(fault) {
                FileFault(
                  discovery.path(note),
                  discovery.describe_fault(paths, fault),
                )
              })
          }
        }),
        [
          Line(Done(
            "checked "
            <> int.to_string(list.length(notes))
            <> " discovery notes",
          )),
        ],
      )
    }
  }
}

// The briefs

/// The folder of the briefs, in the folder of the documents, with "/" at its
/// end.
fn brief_folder(files: Files) -> String {
  paths.docs(paths.read(files), "briefs/")
}

/// The named briefs, or all briefs.
pub fn briefs(files: Files, names: List(String)) -> List(Printed) {
  use ids <- or_fault_of_map(files, [])
  let paths = case names {
    [] -> all_briefs(files)
    _ -> list.map(names, brief_path(files, _))
  }
  let work = feature_work.kind(ids, settings.read(files))
  let places = paths.read(files)
  let above_limit = case names {
    [] -> above_limit(files, paths)
    _ -> []
  }
  let of_each =
    list.flat_map(paths, fn(path) {
      case brief.read(files, path) {
        Error(Nil) -> [Fault(path <> " does not exist.")]
        Ok(found) ->
          case brief_faults(places, work, found) |> or_trackers(files, found) {
            [] -> [
              Line(Done(path <> " (" <> brief.status(found) <> ")")),
              ..list.append(
                list.map(kind.notes(work, found), fn(note) { Line(Text(note)) }),
                case
                  feature_work.part_two_at_draft(found, settings.read(files))
                {
                  True -> [
                    Line(Warned(
                      path
                      <> ": Part 2 has text at draft. The developer writes it after the Product Owner proposes the brief.",
                    )),
                  ]
                  False -> []
                }
                  |> list.append(
                    long_sentences.found(brief.text(found))
                    |> list.map(fn(long) {
                      Line(Warned(long_sentences.describe(path, long)))
                    }),
                  ),
              )
            ]
            faults ->
              list.map(faults, fn(fault) {
                FileFault(path, path <> ": " <> fault)
              })
          }
      }
    })
  list.append(of_each, above_limit)
}

/// Above the limit of the settings: a fault for each brief that is not
/// specified yet, or one warning when each brief is specified.
fn above_limit(files: Files, paths: List(String)) -> List(Printed) {
  let env = settings.read(files)
  let limit = settings.brief_limit(env)
  let briefs =
    list.filter_map(paths, fn(path) {
      brief.read(files, path)
      |> result.map(fn(found) { #(path, brief.status(found)) })
    })
  let words =
    brief_limit.above(
      list.length(briefs),
      option.unwrap(limit, 0),
      settings.path,
    )
  case brief_limit.verdict(briefs, limit) {
    brief_limit.Within -> []
    brief_limit.OnlyAbove -> [
      Line(Warned(string.drop_end(brief_folder(files), 1) <> ": " <> words)),
    ]
    brief_limit.CannotStart(paths) ->
      list.map(paths, fn(path) {
        FileFault(
          path,
          path <> ": " <> words <> " Close a brief before this one starts.",
        )
      })
  }
}

/// The words of the faults of a brief, for the status that it has.
fn brief_faults(
  paths: Paths,
  work: feature_work.Kind,
  found: Brief,
) -> List(String) {
  kind.faults(work, found) |> feature_work.describe_faults(paths, _)
}

/// With no fault of the kind, the answers of the trackers about the links of
/// the brief (engine record 0029).
fn or_trackers(
  faults: List(String),
  files: Files,
  found: Brief,
) -> List(String) {
  case faults, feature_work.has_links(found) {
    [], True -> trackers.ask(files, brief.text(found), trackers.Check)
    _, _ -> faults
  }
}

/// A name, a name with ".md", or a path.
pub fn brief_path(files: Files, name: String) -> String {
  let brief_folder = brief_folder(files)
  let name = with_slashes(name)
  case string.contains(name, "/"), string.ends_with(name, ".md") {
    True, _ -> name
    False, True -> brief_folder <> name
    False, False -> brief_folder <> name <> ".md"
  }
}

/// A path as a person types it on Windows, in the form of this module.
fn with_slashes(path: String) -> String {
  string.replace(path, "\\", "/")
}

fn all_briefs(files: Files) -> List(String) {
  let brief_folder = brief_folder(files)
  files.list(string.drop_end(brief_folder, 1))
  |> list.filter(fn(path) {
    string.ends_with(path, ".md")
    && !string.contains(
      string.drop_start(path, string.length(brief_folder)),
      "/",
    )
  })
  |> list.sort(string.compare)
}

/// Each brief, in the order of the paths.
pub fn brief_texts(files: Files) -> List(Brief) {
  all_briefs(files)
  |> list.filter_map(brief.read(files, _))
}
