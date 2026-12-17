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

/// The names of the stacks of the settings. With no table, the repository has
/// no stack (engine record 0051).
pub fn names(env: Settings) -> List(String) {
  settings.stack_names(env) |> option.unwrap([])
}

/// A repository with no stack, with no mark and no "." at its end.
pub const none_named = settings.path <> " names no stack"

/// The same, and how to add the first stack.
pub const add_the_first =
  none_named <> ". Add one: emrys stack new <name> <template>"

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

/// The stack whose adapter gives the page of the tests: the one of the
/// settings, or the first stack, or none.
pub fn tests_stack(env: Settings) -> Result(String, Nil) {
  case settings.tests_stack(env) {
    Ok(name) if name != "" -> Ok(name)
    _ -> names(env) |> list.first
  }
}

/// The levels of a record: product, each stack, and feature.
pub fn levels(env: Settings) -> List(String) {
  list.flatten([["product"], names(env), ["area", "feature"]])
}
