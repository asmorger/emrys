//// The stacks of a repository, from its settings (engine record 0020).

import emrys/settings
import gleam/list
import gleam/result
import gleam/string

/// The form of the feature id of a stack with no setting (engine record 0019).
pub const default_form = "feature(\"{id}\""

/// A stack: its name, the folder and the pattern of its specification files,
/// the form of its feature id, and the command of its adapter, or none.
pub type Stack {
  Stack(
    name: String,
    folder: String,
    pattern: String,
    form: String,
    adapter: List(String),
  )
}

/// The names of the stacks: STACKS, or engine and client.
pub fn names(text: String) -> List(String) {
  case listed(text) {
    True ->
      settings.value(text, "STACKS")
      |> result.unwrap("")
      |> string.split(" ")
      |> list.filter(fn(word) { word != "" })
    False -> ["engine", "client"]
  }
}

/// The settings list the stacks.
pub fn listed(text: String) -> Bool {
  case settings.value(text, "STACKS") {
    Ok(value) -> string.trim(value) != ""
    Error(Nil) -> False
  }
}

/// The stacks, in the order of the settings.
pub fn all(text: String) -> List(Stack) {
  list.map(names(text), fn(name) {
    let #(folder, pattern) = case name {
      "engine" -> #("specs/test/core", "*_test.gleam")
      "client" -> #("specs/test/command", "*_test.gleam")
      _ -> #(name, "*")
    }
    let value = fn(suffix, other) {
      settings.value(text, setting(name, suffix)) |> result.unwrap(other)
    }
    Stack(
      name:,
      folder: value("DIR", folder),
      pattern: value("SPEC_FILES", pattern),
      form: value("FEATURE_ID", default_form),
      adapter: settings.command(text, setting(name, "ADAPTER")),
    )
  })
}

/// The name of a setting of a stack: its name in capitals, "_" for "-".
pub fn setting(name: String, suffix: String) -> String {
  string.uppercase(string.replace(name, "-", "_")) <> "_" <> suffix
}

/// The stack whose adapter gives the page of the tests: TESTS_STACK, or the
/// first stack.
pub fn tests_stack(text: String) -> String {
  case settings.value(text, "TESTS_STACK") {
    Ok(name) if name != "" -> name
    _ -> names(text) |> list.first |> result.unwrap("engine")
  }
}

/// The levels of a record: product, each stack, and feature.
pub fn levels(text: String) -> List(String) {
  list.flatten([["product"], names(text), ["feature"]])
}
