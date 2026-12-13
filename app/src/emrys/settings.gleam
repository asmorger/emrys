//// The settings of the process, in tools/settings.env: lines "NAME=value",
//// read once into a value (engine record 0028).

import emrys/files.{type Files}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

pub const path = "tools/settings.env"

/// The settings, as the names and values of the lines, in their order. Only
/// `parse` and `read` make one, so a text of a document cannot be passed
/// where the settings belong.
pub opaque type Settings {
  Settings(lines: List(#(String, String)))
}

/// The settings of this text.
pub fn parse(text: String) -> Settings {
  string.split(text, "\n")
  |> list.filter_map(fn(line) {
    case string.split_once(string.trim(line), "=") {
      Ok(#(name, value)) -> Ok(#(name, without_quotes(value)))
      Error(Nil) -> Error(Nil)
    }
  })
  |> Settings
}

/// The settings of the repository: none with no file.
pub fn read(files: Files) -> Settings {
  files.read(path) |> result.unwrap("") |> parse
}

/// The largest number of features with the horizon "now". 3 with no value.
pub fn now_limit(env: Settings) -> Int {
  number(env, "NOW_LIMIT", 3)
}

/// The largest load of a brief before a warning. 20 with no value.
pub fn po_load_limit(env: Settings) -> Int {
  number(env, "PO_LOAD_LIMIT", 20)
}

/// Each brief needs a ticket from the status "proposed".
pub fn require_ticket(env: Settings) -> Bool {
  value(env, "REQUIRE_TICKET") == Ok("yes")
}

/// A close compares the contract changes of the brief with the code.
pub fn contract_compare(env: Settings) -> Bool {
  value(env, "CONTRACT_COMPARE") == Ok("yes")
}

/// A person merges pull requests, and emrys does not.
pub fn pull_requests(env: Settings) -> Bool {
  value(env, "PULL_REQUESTS") == Ok("yes")
}

/// emrys pushes the branches of a decision to the remote of main (engine
/// record 0036).
pub fn hand_off(env: Settings) -> Bool {
  value(env, "HAND_OFF") == Ok("yes")
}

/// A branch of a brief, in the folder of the branches of the root, if the
/// settings name one: `samples/demo` and `plan/x` give `samples/demo/plan/x`.
pub fn branch_in_folder(env: Settings, branch: String) -> String {
  in_folder(branch_prefix(env), branch)
}

/// A branch in a folder of branches, or the branch with no folder.
pub fn in_folder(prefix: Option(String), branch: String) -> String {
  case prefix {
    None -> branch
    Some(folder) -> folder <> "/" <> branch
  }
}

/// The folder of the branches of the briefs, with no "/" at its end, or
/// none. emrys does not check the name: git checks a branch.
pub fn branch_prefix(env: Settings) -> Option(String) {
  case value(env, "BRANCH_PREFIX") |> result.map(without_end_slashes) {
    Ok("") | Error(Nil) -> None
    Ok(prefix) -> Some(prefix)
  }
}

fn without_end_slashes(text: String) -> String {
  case string.ends_with(text, "/") {
    True -> text |> string.drop_end(1) |> without_end_slashes
    False -> text
  }
}

/// The words of a command, or none.
pub fn command(env: Settings, name: String) -> List(String) {
  value(env, name)
  |> result.unwrap("")
  |> string.split(" ")
  |> list.filter(fn(word) { word != "" })
}

fn number(env: Settings, name: String, other: Int) -> Int {
  value(env, name) |> result.try(int.parse) |> result.unwrap(other)
}

/// The last value with this name, with no quotes around it.
pub fn value(env: Settings, name: String) -> Result(String, Nil) {
  list.filter_map(env.lines, fn(line) {
    case line {
      #(found, value) if found == name -> Ok(value)
      _ -> Error(Nil)
    }
  })
  |> list.last
}

fn without_quotes(value: String) -> String {
  let value = string.trim(value)
  case quoted(value, "'") || quoted(value, "\"") {
    True -> value |> string.drop_start(1) |> string.drop_end(1)
    False -> value
  }
}

fn quoted(value: String, quote: String) -> Bool {
  string.length(value) >= 2
  && string.starts_with(value, quote)
  && string.ends_with(value, quote)
}
