//// The close of a brief: each goal, non-goal, example row, open question and
//// decision has an ending that is true, and then the brief is deleted.

import emrys/adapter.{Adapter, NoAdapter}
import emrys/checks
import emrys/document
import emrys/feature_map
import emrys/feature_work
import emrys/files.{type Files}
import emrys/kind
import emrys/new_records
import emrys/settings
import gleam/list
import gleam/result
import gleam/string

/// The end of an item: "(record: <path>)", "(spec: <name>)",
/// "(test: <name>)" or "(expires)".
pub type Ending {
  Record(path: String)
  Spec(name: String)
  Test(name: String)
  Expires(text: String)
  NoEnding
}

/// What a person reads when the brief is deleted, or the lines that stop the
/// close.
pub fn close(files: Files, name: String) -> Result(List(String), List(String)) {
  let path = checks.brief_path(name)
  use text <- result.try(
    files.read(path)
    |> result.replace_error([
      "FAIL  Use: emrys brief close <name>. " <> path <> " does not exist.",
    ]),
  )
  use _ <- result.try(is_last(text))
  let feature = document.field(text, "Feature")
  let kept = fn(section) {
    feature_work.kept_items(text)
    |> list.filter(fn(item) { item.0 == section })
    |> list.filter_map(fn(item) { ending_fault(files, item.0, item.1) })
  }
  // The page of the tests is asked one time, and only when a line ends
  // with a test.
  let tests_page = case
    list.any(
      list.append(
        goals(text),
        list.map(feature_work.example_rows(text), last_cell),
      ),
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
  let faults =
    list.flatten([
      list.filter_map(goals(text), fn(item) {
        behavior_fault(files, feature, tests_page, "Goals", item, item)
      }),
      kept("Non-goals"),
      list.filter_map(feature_work.example_rows(text), fn(row) {
        behavior_fault(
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
    ])
  case faults, compares_contracts(files) {
    [], True ->
      stays([
        "CONTRACT_COMPARE is yes, and emrys does not compare contracts yet (feature contract). Compare the table \"Contract changes\" with the code by hand, and set CONTRACT_COMPARE to no to close.",
      ])
    [], False -> delete(files, path)
    _, _ -> stays(faults)
  }
}

fn is_last(text: String) -> Result(Nil, List(String)) {
  let status = document.field(text, "Status")
  case list.last(kind.names(feature_work.kind([], ""))) {
    Ok(last) if last != status ->
      Error([
        "FAIL  Only a brief with the status \""
        <> last
        <> "\" can close. This brief is \""
        <> status
        <> "\".",
      ])
    _ -> Ok(Nil)
  }
}

fn stays(faults: List(String)) -> Result(a, List(String)) {
  Error(
    list.append(list.map(faults, fn(fault) { "FAIL  " <> fault }), [
      "The brief stays. Correct the lines above and run the command again.",
    ]),
  )
}

fn compares_contracts(files: Files) -> Bool {
  files.read(settings.path)
  |> result.unwrap("")
  |> settings.contract_compare
}

/// The ending of a non-goal, an open question or a decision: the same as for
/// a goal or a row, so that each line can name a specification whose
/// sentence has parentheses.
pub fn ending(item: String) -> Ending {
  paired_ending(item)
}

/// The ending of a line: the "( ... )" that closes at its end, with the
/// parentheses inside it in pairs, so that it can name a specification whose
/// sentence has parentheses. emrys takes the last "( ... )".
pub fn paired_ending(item: String) -> Ending {
  let item = string.trim_end(item)
  case string.ends_with(item, ")") {
    False -> NoEnding
    True ->
      item
      |> string.drop_end(1)
      |> string.to_graphemes
      |> list.reverse
      |> opening([], 0)
  }
}

/// Reads back from the end to the "(" that opens the ending.
fn opening(back: List(String), inner: List(String), depth: Int) -> Ending {
  case back {
    [] -> NoEnding
    ["(", ..] if depth == 0 -> of_words(string.concat(inner))
    ["(", ..rest] -> opening(rest, ["(", ..inner], depth - 1)
    [")", ..rest] -> opening(rest, [")", ..inner], depth + 1)
    [letter, ..rest] -> opening(rest, [letter, ..inner], depth)
  }
}

fn of_words(inner: String) -> Ending {
  let word = leading_letters(string.to_graphemes(inner), "")
  let rest = string.drop_start(inner, string.length(word))
  let value = case rest {
    ":" <> value -> string.trim(value)
    value -> string.trim(value)
  }
  case word, value {
    // The old form.
    "record", "expires" -> Expires("")
    "record", path -> Record(path)
    "spec", name -> Spec(name)
    "test", name -> Test(name)
    "expires", text -> Expires(text)
    _, _ -> NoEnding
  }
}

fn leading_letters(graphemes: List(String), found: String) -> String {
  case graphemes {
    [letter, ..rest] ->
      case string.contains("abcdefghijklmnopqrstuvwxyz", letter) {
        True -> leading_letters(rest, found <> letter)
        False -> found
      }
    [] -> found
  }
}

fn ending_fault(
  files: Files,
  section: String,
  item: String,
) -> Result(String, Nil) {
  fault_of(files, section, item, ending(item))
}

/// The fault of an item and its ending, if the ending is not true.
fn fault_of(
  files: Files,
  section: String,
  item: String,
  found: Ending,
) -> Result(String, Nil) {
  case found {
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
          <> item
          <> "\": write (expires) with no text. If a specification states this line, end it with (spec: <name>).",
      )
    Test(_) | NoEnding ->
      Ok(
        section
        <> ": \""
        <> item
        <> "\" has no ending. End the line with (record: <path>), (spec: <name of the specification that states it>), or (expires).",
      )
  }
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

/// A goal or a row states behavior: a specification or a test states it, or
/// it expires.
fn behavior_fault(
  files: Files,
  feature: String,
  tests_page: Result(List(String), String),
  section: String,
  shown: String,
  ending_text: String,
) -> Result(String, Nil) {
  let none =
    " has no ending. End it with (spec: <name of the specification that states it>), (test: <name of the test, as \"emrys feature specs <feature> --all\" shows it>), or (expires)."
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
            <> "\". Give the name as \"emrys feature specs "
            <> feature
            <> " --all\" shows it, or write that test.",
          )
      }
    Spec(_) as found | Expires(_) as found ->
      fault_of(files, section, ending_text, found)
    Record(_) | NoEnding ->
      Ok(section <> ": " <> quoted(shown, section) <> none)
  }
}

fn quoted(shown: String, section: String) -> String {
  case section {
    "Goals" -> "\"" <> shown <> "\""
    _ -> shown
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
    Adapter(command:, ..) ->
      adapter.ask(files, command, ["render", feature, "tests"])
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
    NoAdapter(setting:, ..) ->
      Error(
        settings.path
        <> " has no "
        <> setting
        <> ", and the full page of the feature comes from it",
      )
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
  case files.git(["rev-parse", "--verify", "-q", "main"]) {
    Error(_) -> []
    Ok(_) ->
      case new_records.added(files, "main"), feature_work.architecture(text) {
        [], _ | _, True -> []
        added, False -> [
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
  case files.git(["rev-parse", "--verify", "-q", "main"]) {
    Error(_) -> []
    Ok(_) ->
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

fn delete(files: Files, path: String) -> Result(List(String), List(String)) {
  let deleted = case files.git(["ls-files", "--error-unmatch", "--", path]) {
    // With -f: the endings were just written, so the brief has changes that
    // are not committed.
    Ok(_) ->
      files.git(["rm", "-q", "-f", "--", path])
      |> result.replace(Nil)
      |> result.map_error(fn(said) {
        "git could not delete "
        <> path
        <> ". The brief stays."
        <> files.said(said)
      })
    Error(_) ->
      files.remove(path)
      |> result.replace_error(
        "Could not delete " <> path <> ". The brief stays.",
      )
  }
  case deleted {
    Error(fault) -> Error(["FAIL  " <> fault])
    Ok(Nil) ->
      Ok([
        "ok    closed and deleted " <> path,
        "      Commit this deletion in the implementation pull request. The version history keeps the text.",
      ])
  }
}
