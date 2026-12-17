//// The test adapter of each stack: a command in the settings, which emrys
//// starts with the words of a question (engine record 0009).

import emrys/files.{type Files}
import emrys/settings
import emrys/stacks
import gleam/list
import gleam/result
import gleam/string

pub type Adapter {
  /// The command, and the folder from the root where it starts (engine record
  /// 0040).
  Adapter(stack: String, command: List(String), folder: String)
  /// The settings have no command of the adapter. `lacks` says so in the
  /// words of the file of the settings: "<file> has no <setting>".
  NoAdapter(stack: String, lacks: String)
}

/// The adapters of the stacks, in the order of the settings (engine record
/// 0020).
pub fn all(files: Files) -> List(Adapter) {
  let env = settings.read(files)
  list.map(stacks.all(env), fn(stack) {
    case stack.adapter {
      [] -> NoAdapter(stack.name, lacks(env, stack.name))
      command -> Adapter(stack.name, command, stack.root)
    }
  })
}

/// The adapter of the stack that gives the page of the tests.
pub fn of_tests(files: Files) -> Adapter {
  let env = settings.read(files)
  let name = stacks.tests_stack(env)
  list.find(all(files), fn(one) { one.stack == name })
  |> result.unwrap(NoAdapter(name, lacks(env, name)))
}

/// The warning for a stack with no command, with no mark.
pub fn missing(stack: String, lacks: String) -> String {
  "No adapter for the " <> stack <> ": " <> lacks <> "."
}

fn lacks(env: settings.Settings, stack: String) -> String {
  settings.lacks(env, settings.OfStack(stack, settings.Adapter))
}

/// What the adapter prints for these words, or the command that did not run.
pub fn ask(
  files: Files,
  command: List(String),
  folder: String,
  words: List(String),
) -> Result(String, String) {
  let command = list.append(command, words)
  files.run(folder, command)
  |> result.map(string.replace(_, "\r\n", "\n"))
  |> result.replace_error(string.join(command, " ") <> " did not run.")
}
