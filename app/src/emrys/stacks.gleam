//// The stacks of a repository, from its settings (engine record 0020).

import emrys/files
import emrys/settings.{type Settings}
import gleam/list
import gleam/option
import gleam/result

/// The form of the feature id of a stack with no setting (engine record 0019).
pub const default_form = "feature(\"{id}\""

/// A stack: its name, the folder and the pattern of its specification files,
/// the form of its feature id, the command of its adapter and of its install,
/// or none, and the folder where they start (engine record 0040).
pub type Stack {
  Stack(
    name: String,
    folder: String,
    pattern: String,
    form: String,
    adapter: List(String),
    install: List(String),
    root: String,
  )
}

/// The names of the stacks: those of the settings, or engine and client.
pub fn names(env: Settings) -> List(String) {
  settings.stack_names(env) |> option.unwrap(["engine", "client"])
}

/// The settings list the stacks.
pub fn listed(env: Settings) -> Bool {
  option.is_some(settings.stack_names(env))
}

/// The stacks, in the order of the settings.
pub fn all(env: Settings) -> List(Stack) {
  list.map(names(env), fn(name) {
    let #(folder, pattern) = case name {
      "engine" -> #("specs/test/core", "*_test.gleam")
      "client" -> #("specs/test/command", "*_test.gleam")
      _ -> #(name, "*")
    }
    let value = fn(setting, other) {
      settings.of_stack(env, name, setting) |> result.unwrap(other)
    }
    Stack(
      name:,
      folder: value(settings.Folder, folder),
      pattern: value(settings.SpecFiles, pattern),
      form: value(settings.FeatureId, default_form),
      adapter: settings.words(value(settings.Adapter, "")),
      install: settings.words(value(settings.Install, "")),
      root: case value(settings.Root, "") {
        "" -> files.root
        folder -> folder
      },
    )
  })
}

/// The stack with this name, in the settings.
pub fn find(env: Settings, name: String) -> Result(Stack, Nil) {
  list.find(all(env), fn(stack) { stack.name == name })
}

/// The name of a setting of a stack in the file with lines "NAME=value": its name in
/// capitals, "_" for "-".
pub fn setting(name: String, suffix: String) -> String {
  settings.env_name(name, suffix)
}

/// The stack whose adapter gives the page of the tests: the one of the
/// settings, or the first stack.
pub fn tests_stack(env: Settings) -> String {
  case settings.tests_stack(env) {
    Ok(name) if name != "" -> name
    _ -> names(env) |> list.first |> result.unwrap("engine")
  }
}

/// The levels of a record: product, each stack, and feature.
pub fn levels(env: Settings) -> List(String) {
  list.flatten([["product"], names(env), ["area", "feature"]])
}
