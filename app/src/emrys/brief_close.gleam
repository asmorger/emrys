//// The close of a brief: each goal, non-goal, example row, open question and
//// decision has an ending that is true, and then the brief is deleted.

import emrys/adapter.{Adapter, NoAdapter, NoStack}
import emrys/brief.{type Brief}
import emrys/checks
import emrys/document
import emrys/ending.{type Ending, Expires, NoEnding, Record, Spec, Test}
import emrys/feature_map
import emrys/feature_work
import emrys/files.{type Files}
import emrys/git
import emrys/kind
import emrys/new_records
import emrys/report.{type Said, Done, Failed, Text}
import emrys/settings
import emrys/stacks
import emrys/trackers
import gleam/list
import gleam/result
import gleam/string

/// What a person reads when the brief is deleted, or the lines that stop the
/// close.
pub fn close(files: Files, name: String) -> Result(List(Said), List(Said)) {
  use _ <- result.try(checks.can_decide(files))
  let path = checks.brief_path(files, name)
  use found <- result.try(
    brief.read(files, path)
    |> result.replace_error([
      Failed("Use: emrys brief close <name>. " <> path <> " does not exist."),
    ]),
  )
  use _ <- result.try(is_last(found))
  let text = brief.text(found)
  let feature = brief.feature_word(brief.feature(found))
  // The page of the tests is asked one time, and only when a line ends
  // with a test.
  let tests_page = case
    list.any(
      list.flatten([
        goals(text),
        list.map(feature_work.example_rows(text), last_cell),
        list.map(feature_work.kept_items(text), fn(item) { item.1 }),
      ]),
      fn(line) {
        case paired_ending(line) {
          Test(_) -> True
          _ -> False
        }
      },
    )
  {
    True -> test_names(files, feature)
    False -> Ok([])
  }
  let kept = fn(section) {
    feature_work.kept_items(text)
    |> list.filter(fn(item) { item.0 == section })
    |> list.filter_map(fn(item) {
      line_fault(files, feature, tests_page, section, item.1, item.1)
    })
  }
  let faults =
    list.flatten([
      list.filter_map(goals(text), fn(item) {
        line_fault(files, feature, tests_page, "Goals", item, item)
      }),
      kept("Non-goals"),
      list.filter_map(feature_work.example_rows(text), fn(row) {
        line_fault(
          files,
          feature,
          tests_page,
          "Examples",
          "the row \"" <> string.trim(string.join(row, "|")) <> "\"",
          last_cell(row),
        )
      }),
      kept("Open questions"),
      kept("Decisions"),
      new_records_fault(files, text),
      model_fault(files, text),
      trackers.ask(files, text, trackers.Done),
    ])
  case faults, compares_contracts(files) {
    [], True ->
      stays([
        "contract_compare is true, and emrys does not compare contracts yet (feature contract). Compare the table \"Contract changes\" with the code by hand, and set contract_compare to false to close.",
      ])
    [], False -> delete(files, path)
    _, _ -> stays(faults)
  }
}

fn is_last(found: Brief) -> Result(Nil, List(Said)) {
  let status = brief.status(found)
  case kind.last(feature_work.shape()) {
    last if last != status ->
      Error([
        Failed(
          "Only a brief with the status \""
          <> last
          <> "\" can close. This brief is \""
          <> status
          <> "\".",
        ),
      ])
    _ -> Ok(Nil)
  }
}

fn stays(faults: List(String)) -> Result(a, List(Said)) {
  Error(
    list.append(list.map(faults, Failed), [
      Text(
        "The brief stays. Correct the lines above and run the command again.",
      ),
    ]),
  )
}

fn compares_contracts(files: Files) -> Bool {
  settings.read(files)
  |> settings.contract_compare
}

/// The ending of a non-goal, an open question or a decision: the same as for
/// a goal or a row, so that each line can name a specification whose
/// sentence has parentheses.
pub fn ending(item: String) -> Ending {
  paired_ending(item)
}

/// The ending of a line (the module ending).
pub fn paired_ending(item: String) -> Ending {
  ending.of(item)
}

fn goals(text: String) -> List(String) {
  document.section(text, "Goals") |> document.items
}

/// The last cell of a row that has text: the expected result.
fn last_cell(row: List(String)) -> String {
  row
  |> list.map(string.trim)
  |> list.filter(fn(cell) { cell != "" })
  |> list.last
  |> result.unwrap("")
}

/// The fault of a line of any section and its ending, if the ending is not
/// true. Each line takes the same four endings.
fn line_fault(
  files: Files,
  feature: String,
  tests_page: Result(List(String), String),
  section: String,
  shown: String,
  ending_text: String,
) -> Result(String, Nil) {
  let none =
    " has no ending. End it with (spec: <name of the specification that states it>), (test: <name of the test, as \"emrys spec list <feature> --all\" shows it>), (record: <path>), or (expires)."
  case paired_ending(ending_text) {
    Test(name) ->
      case find_test(files, feature, tests_page, name) {
        Carries -> Error(Nil)
        Elsewhere ->
          Ok(
            section
            <> ": the test \""
            <> name
            <> "\" is not on the full page of the feature \""
            <> feature
            <> "\". Add the id of its feature to it, in the form that the stack records give.",
          )
        Unknown(why) ->
          Ok(
            section
            <> ": the test \""
            <> name
            <> "\" cannot be checked: "
            <> why
            <> ".",
          )
        Nowhere ->
          Ok(
            section
            <> ": no test has the name \""
            <> name
            <> "\". Give the name as \"emrys spec list "
            <> feature
            <> " --all\" shows it, or write that test.",
          )
      }
    Record(path) ->
      when(
        result.is_error(files.read(path)),
        section
          <> ": the record \""
          <> path
          <> "\" does not exist. Create it with \"emrys record new\".",
      )
    Spec(name) ->
      when(
        !is_specified(files, name),
        section
          <> ": no specification file has the name \""
          <> name
          <> "\". Give the exact name of the specification that states this line, or write that specification.",
      )
    Expires(text) ->
      when(
        text != "",
        section
          <> ": \""
          <> ending_text
          <> "\": write (expires) with no text. If a specification states this line, end it with (spec: <name>).",
      )
    NoEnding -> Ok(section <> ": " <> quoted(shown, section) <> none)
  }
}

/// A row is shown as "the row ...", and each other line in quotes.
fn quoted(shown: String, section: String) -> String {
  case section {
    "Examples" -> shown
    _ -> "\"" <> shown <> "\""
  }
}

type Found {
  Carries
  Elsewhere
  Nowhere
  /// The page cannot be read, for this reason.
  Unknown(String)
}

/// A test is on the full page of the feature, which the engine adapter gives
/// (engine records 0014 and 0019). A name that is not there is looked for on
/// the pages of the other features of the map, one at a time.
fn find_test(
  files: Files,
  feature: String,
  tests_page: Result(List(String), String),
  name: String,
) -> Found {
  case tests_page {
    Error(why) -> Unknown(why)
    Ok(names) ->
      case list.contains(names, name) {
        True -> Carries
        False -> {
          let others =
            feature_map.read(files)
            |> result.unwrap([])
            |> list.map(fn(other) { other.id })
            |> list.filter(fn(id) { id != feature })
          case
            list.any(others, fn(id) {
              test_names(files, id)
              |> result.map(list.contains(_, name))
              |> result.unwrap(False)
            })
          {
            True -> Elsewhere
            False -> Nowhere
          }
        }
      }
  }
}

/// The names of the full page of the tests of a feature: its lines "- <name>".
fn test_names(files: Files, feature: String) -> Result(List(String), String) {
  case adapter.of_tests(files) {
    Adapter(command:, folder:, ..) ->
      adapter.ask(files, command, folder, ["render", feature, "tests"])
      |> result.map_error(fn(why) {
        case string.ends_with(why, ".") {
          True -> string.drop_end(why, 1)
          False -> why
        }
      })
      |> result.map(fn(text) {
        document.lines(text)
        |> list.filter_map(fn(line) {
          case line {
            "- " <> name -> Ok(name)
            _ -> Error(Nil)
          }
        })
      })
    NoStack ->
      Error(
        stacks.none_named
        <> ", and the full page of the feature comes from a stack",
      )
    NoAdapter(lacks:, ..) ->
      Error(lacks <> ", and the full page of the feature comes from it")
  }
}

fn when(wrong: Bool, fault: String) -> Result(String, Nil) {
  case wrong {
    True -> Ok(fault)
    False -> Error(Nil)
  }
}

/// A specification file has the name as text, with "_" for each space, or
/// with a quote as code writes it: \".
fn is_specified(files: Files, name: String) -> Bool {
  let under = string.replace(name, " ", "_")
  let quoted = string.replace(name, "\"", "\\\"")
  name != ""
  && list.any(checks.specification_paths(files), fn(path) {
    let text = files.read(path) |> result.unwrap("")
    string.contains(text, name)
    || string.contains(text, under)
    || string.contains(text, quoted)
  })
}

/// A new record of a stack means that an architect must review. The records
/// are new when the branch main does not have them.
fn new_records_fault(files: Files, text: String) -> List(String) {
  case git.branch_exists(files, "main") {
    False -> []
    True ->
      case new_records.added(files, "main"), feature_work.architecture(text) {
        Error(said), _ -> [new_records.not_given(said, "")]
        Ok([]), _ | Ok(_), True -> []
        Ok(added), False -> [
          "This change adds a stack-level record ("
          <> string.join(added, " ")
          <> "), but the line \"- Architecture:\" in \"## Review triggers\" does not say yes. Change the line. An architect must review this change.",
        ]
      }
  }
}

/// A change of the architecture model means that an architect must review:
/// each file under its folder that differs from the branch main.
fn model_fault(files: Files, text: String) -> List(String) {
  case git.branch_exists(files, "main") {
    False -> []
    True ->
      case
        new_records.model_changes(files, "main"),
        feature_work.architecture(text)
      {
        [], _ | _, True -> []
        changed, False -> [
          "This change modifies the architecture model ("
          <> string.join(changed, " ")
          <> "), but the line \"- Architecture:\" in \"## Review triggers\" does not say yes. Change the line. An architect must review this change.",
        ]
      }
  }
}

fn delete(files: Files, path: String) -> Result(List(Said), List(Said)) {
  let deleted = case git.is_tracked(files, path) {
    // Also with changes: the endings were just written, so the brief has
    // changes that are not committed.
    True ->
      git.remove(files, path)
      |> result.map_error(fn(said) {
        "git could not delete "
        <> path
        <> ". The brief stays."
        <> files.said(said)
      })
    False ->
      files.remove(path)
      |> result.replace_error(
        "Could not delete " <> path <> ". The brief stays.",
      )
  }
  case deleted {
    Error(fault) -> Error([Failed(fault)])
    Ok(Nil) ->
      Ok([
        Done("closed and deleted " <> path),
        Text(
          "      Commit this deletion in the implementation pull request. The version history keeps the text.",
        ),
      ])
  }
}
