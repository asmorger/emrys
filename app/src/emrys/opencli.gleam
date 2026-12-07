//// The commands of emrys as an OpenCLI document: the draft of
//// spectreconsole/open-cli, version 0.1 (engine record 0018). It comes from
//// the table of `emrys/commands`.

import emrys/commands.{type Argument, type Command, type Flag}
import gleam/json.{type Json}
import gleam/list
import gleam/option.{None, Some}
import gleam/string

/// The version of the draft of OpenCLI that the document follows.
pub const opencli_version = "0.1"

/// What the document says of its specification: OpenCLI is a draft.
pub const draft_sentence =
  "This document follows OpenCLI 0.1, a draft: the specification of spectreconsole/open-cli at commit 2118553. It can change before version 1."

/// The document, as JSON text.
pub fn document(version: String) -> String {
  json.object([
    #("opencli", json.string(opencli_version)),
    #(
      "info",
      json.object([
        #("title", json.string("emrys")),
        #("summary", json.string(commands.summary)),
        #("description", json.string(draft_sentence)),
        #("version", json.string(version)),
      ]),
    ),
    #(
      "command",
      json.object([
        #("name", json.string("emrys")),
        #("description", json.string(commands.summary)),
        #(
          "options",
          json.preprocessed_array([
            json.object([
              #("name", json.string("--help")),
              #("aliases", json.array(["-h"], json.string)),
              #(
                "description",
                json.string(
                  "The help of the command that the words before it name.",
                ),
              ),
              #("recursive", json.bool(True)),
            ]),
            json.object([
              #("name", json.string("--version")),
              #("description", json.string("The version of emrys.")),
            ]),
          ]),
        ),
        #("commands", json.preprocessed_array(children([]))),
        #(
          "metadata",
          json.preprocessed_array([
            json.object([
              #("name", json.string("opencliDraft")),
              #("value", json.bool(True)),
            ]),
          ]),
        ),
        #(
          "exitCodes",
          json.array(commands.exit_codes, fn(code) {
            json.object([
              #("code", json.int(code.0)),
              #("description", json.string(code.1)),
            ])
          }),
        ),
      ]),
    ),
  ])
  |> json.to_string
}

/// The commands and groups just below these words, in the order of the table.
fn children(words: List(String)) -> List(Json) {
  let depth = list.length(words) + 1
  commands.below(words)
  |> list.map(fn(command) { list.take(command.words, depth) })
  |> list.unique
  |> list.map(fn(child) {
    case list.find(commands.all(), fn(command) { command.words == child }) {
      Ok(command) -> leaf(command)
      Error(Nil) -> group(child)
    }
  })
}

fn group(words: List(String)) -> Json {
  let assert Ok(word) = list.last(words)
  let description = case commands.group(words) {
    Ok(group) -> [#("description", json.string(capital(group.description)))]
    Error(Nil) -> []
  }
  json.object(
    list.flatten([
      [#("name", json.string(word))],
      description,
      [#("commands", json.preprocessed_array(children(words)))],
    ]),
  )
}

fn leaf(command: Command) -> Json {
  let assert Ok(word) = list.last(command.words)
  json.object(
    list.flatten([
      [
        #("name", json.string(word)),
        #("description", json.string(string.join(command.summary, " "))),
      ],
      case command.arguments {
        [] -> []
        arguments -> [#("arguments", json.array(arguments, argument))]
      },
      case command.flags {
        [] -> []
        flags -> [#("options", json.array(flags, option))]
      },
      [#("examples", json.array([command.example], json.string))],
    ]),
  )
}

fn argument(argument: Argument) -> Json {
  let maximum = case argument.arity {
    commands.Any -> []
    commands.One | commands.MaybeOne -> [#("maximum", json.int(1))]
  }
  json.object(
    list.flatten([
      [
        #("name", json.string(argument.name)),
        #("required", json.bool(argument.arity == commands.One)),
        #("arity", json.object([#("minimum", json.int(1)), ..maximum])),
      ],
      case argument.accepted {
        [] -> []
        values -> [#("acceptedValues", json.array(values, json.string))]
      },
      [#("description", json.string(argument.description))],
    ]),
  )
}

fn option(flag: Flag) -> Json {
  let arguments = case flag.value {
    None -> []
    Some(value) -> [
      #(
        "arguments",
        json.preprocessed_array([
          json.object([
            #("name", json.string(value)),
            #("required", json.bool(True)),
            #(
              "arity",
              json.object([
                #("minimum", json.int(1)),
                #("maximum", json.int(1)),
              ]),
            ),
          ]),
        ]),
      ),
    ]
  }
  json.object(
    list.flatten([
      [
        #("name", json.string(flag.name)),
        #("required", json.bool(flag.required)),
      ],
      arguments,
      [#("description", json.string(flag.description))],
    ]),
  )
}

fn capital(text: String) -> String {
  string.capitalise(text) <> "."
}
