//// The settings of the process, in tools/settings.env: lines "NAME=value".

import gleam/int
import gleam/list
import gleam/result
import gleam/string

pub const path = "tools/settings.env"

/// The largest number of features with the horizon "now". 3 with no value.
pub fn now_limit(text: String) -> Int {
  number(text, "NOW_LIMIT", 3)
}

/// The largest load of a brief before a warning. 20 with no value.
pub fn po_load_limit(text: String) -> Int {
  number(text, "PO_LOAD_LIMIT", 20)
}

/// Each brief needs a ticket from the status "proposed".
pub fn require_ticket(text: String) -> Bool {
  value(text, "REQUIRE_TICKET") == Ok("yes")
}

/// A close compares the contract changes of the brief with the code.
pub fn contract_compare(text: String) -> Bool {
  value(text, "CONTRACT_COMPARE") == Ok("yes")
}

/// A person merges pull requests, and emrys does not.
pub fn pull_requests(text: String) -> Bool {
  value(text, "PULL_REQUESTS") == Ok("yes")
}

/// The words of a command, or none.
pub fn command(text: String, name: String) -> List(String) {
  value(text, name)
  |> result.unwrap("")
  |> string.split(" ")
  |> list.filter(fn(word) { word != "" })
}

fn number(text: String, name: String, other: Int) -> Int {
  value(text, name) |> result.try(int.parse) |> result.unwrap(other)
}

/// The last value with this name, with no quotes around it.
pub fn value(text: String, name: String) -> Result(String, Nil) {
  string.split(text, "\n")
  |> list.filter_map(fn(line) {
    case string.split_once(string.trim(line), "=") {
      Ok(#(found, value)) if found == name -> Ok(without_quotes(value))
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
