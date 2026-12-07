//// The commands of emrys, as one table (engine record 0018): the words of
//// each command, its arguments and options, its description, and an example.
//// The list of `emrys help`, the help of one command or group, each "Use:"
//// refusal, the nearest command and the OpenCLI document come from it.

import emrys/feature_work
import emrys/kind
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// One command of the table. `cli.gleam` gives each one its handler.
pub type Id {
  BriefAdvance
  BriefCheck
  BriefClose
  BriefNew
  BriefNext
  BriefStatus
  Check
  Context
  FeatureCheck
  FeaturePending
  FeatureReport
  FeatureSpecs
  FindingList
  FindingNew
  Help
  Init
  Install
  MapCheck
  MapNext
  MapRender
  Ready
  RecordCheck
  RecordNew
  SpecCheck
  SpecSearch
  Uninstall
  Version
}

/// How many words an argument takes (engine record 0028).
pub type Arity {
  /// Exactly one: the argument is required.
  One
  /// None or one.
  MaybeOne
  /// None, one, or more.
  Any
}

/// A word that the person gives after the words of the command. `label` is
/// its text in a "Use:" refusal, when it has no accepted values.
pub type Argument {
  Argument(
    name: String,
    label: String,
    arity: Arity,
    accepted: List(String),
    description: String,
  )
}

/// A word that starts with "--". `value` names the word after it, if it
/// takes one.
pub type Flag {
  Flag(name: String, value: Option(String), required: Bool, description: String)
}

/// What a person sees when the words name the command, and the rest of its
/// form is wrong.
pub type WrongForm {
  ShowForm
  NotACommand
}

pub type Command {
  Command(
    id: Id,
    words: List(String),
    arguments: List(Argument),
    flags: List(Flag),
    summary: List(String),
    example: String,
    wrong_form: WrongForm,
  )
}

/// A first word that has commands below it.
pub type Group {
  Group(word: String, description: String)
}

pub const title =
  "emrys: commands for a process where agents type and people approve"

pub const summary = "Commands for a process where agents type and people approve"

/// The exit codes of each command, and their meaning.
pub const exit_codes = [
  #(0, "The answer."),
  #(1, "A report with faults."),
  #(2, "A refusal: the command or its form is wrong."),
]

pub const help_flags = ["--help", "-h"]

pub const groups = [
  Group("brief", "start and follow a brief"),
  Group("feature", "the specifications of a feature"),
  Group("finding", "the findings of the trial"),
  Group("map", "the Feature Map"),
  Group("record", "the records of reasons"),
  Group("spec", "the specification files"),
]

fn required(name: String, description: String) -> Argument {
  Argument(name, name, One, [], description)
}

fn optional(name: String, description: String) -> Argument {
  Argument(name, name, MaybeOne, [], description)
}

fn some(name: String, description: String) -> Argument {
  Argument(name, name, Any, [], description)
}

const brief_name = "The name of the brief: docs/briefs/<name>.md."

const feature_id = "The id of a feature in docs/feature-map.yml."

/// The statuses that `emrys brief status` can set: each status of a feature,
/// after the first.
pub fn statuses() -> List(String) {
  list.drop(kind.names(feature_work.shape()), 1)
}

pub const levels = ["product", "engine", "client", "area", "feature"]

/// The table, in the order of the list of `emrys help`.
pub fn all() -> List(Command) {
  [
    Command(
      BriefAdvance,
      ["brief", "advance"],
      [required("name", brief_name)],
      [
        Flag(
          "--by",
          Some("person"),
          True,
          "The person who made the decision. An agent does not decide a status.",
        ),
        Flag(
          "--fast-forward",
          None,
          False,
          "Take a draft through each status of the planning on one word of the Product Owner.",
        ),
      ],
      ["Do the bookkeeping of a decision: status, commit, branch."],
      "emrys brief advance help-for-agents --by \"Sir Approvesalot\"",
      ShowForm,
    ),
    Command(
      BriefCheck,
      ["brief", "check"],
      [some("name", "The names of the briefs. With none, all briefs.")],
      [],
      ["Check some briefs, or all briefs."],
      "emrys brief check help-for-agents",
      NotACommand,
    ),
    Command(
      BriefClose,
      ["brief", "close"],
      [required("name", brief_name)],
      [],
      ["Check the endings of a brief, and delete it."],
      "emrys brief close help-for-agents",
      ShowForm,
    ),
    Command(
      BriefNew,
      ["brief", "new"],
      [
        required(
          "name",
          "The name of the new brief: lower case words with hyphens.",
        ),
        optional("feature", feature_id),
      ],
      [],
      ["Create a brief from the template."],
      "emrys brief new help-for-agents usage",
      ShowForm,
    ),
    Command(
      BriefNext,
      ["brief", "next"],
      [required("name", brief_name)],
      [],
      ["Print the next step for a brief."],
      "emrys brief next help-for-agents",
      ShowForm,
    ),
    Command(
      BriefStatus,
      ["brief", "status"],
      [
        required("name", brief_name),
        Argument(
          "status",
          "status",
          One,
          statuses(),
          "The next status of the brief.",
        ),
      ],
      [],
      ["Change the status of a brief to the next one."],
      "emrys brief status help-for-agents proposed",
      ShowForm,
    ),
    Command(
      Check,
      ["check"],
      [],
      [
        Flag(
          "--changed",
          None,
          False,
          "A fault in a file that is not changed is a warning.",
        ),
      ],
      [
        "Run all checks. With --changed, a fault in a file",
        "that is not changed is a warning.",
      ],
      "emrys check --changed",
      NotACommand,
    ),
    Command(
      Context,
      ["context"],
      [
        Argument(
          "name",
          "brief name or feature id",
          One,
          [],
          "The name of a brief, or the id of a feature.",
        ),
      ],
      [],
      ["Print the files to read for a brief or a feature."],
      "emrys context help-for-agents",
      ShowForm,
    ),
    Command(
      FeatureCheck,
      ["feature", "check"],
      [required("feature", feature_id)],
      [],
      ["Compare the results of a feature with the map."],
      "emrys feature check usage",
      ShowForm,
    ),
    Command(
      FeaturePending,
      ["feature", "pending"],
      [required("feature", feature_id)],
      [],
      ["Print the specifications with no code."],
      "emrys feature pending usage",
      ShowForm,
    ),
    Command(
      FeatureReport,
      ["feature", "report"],
      [
        optional(
          "feature",
          "The id of a feature in docs/feature-map.yml. With none, the whole run.",
        ),
      ],
      [],
      [
        "Make the report of each test tool, and print where it is.",
        "With no feature, the report of the whole run.",
      ],
      "emrys feature report usage",
      ShowForm,
    ),
    Command(
      FeatureSpecs,
      ["feature", "specs"],
      [required("feature", feature_id)],
      [Flag("--all", None, False, "Also the tests and the recorded cases.")],
      [
        "Print all specifications of a feature. With --all,",
        "also its tests and recorded cases.",
      ],
      "emrys feature specs usage --all",
      ShowForm,
    ),
    Command(
      FindingList,
      ["finding", "list"],
      [],
      [],
      ["Print the findings and their status."],
      "emrys finding list",
      NotACommand,
    ),
    Command(
      FindingNew,
      ["finding", "new"],
      [
        required("slug", "What happened, in lower case words with hyphens."),
      ],
      [],
      ["Create a finding from the template."],
      "emrys finding new help-is-refused",
      ShowForm,
    ),
    Command(
      Help,
      ["help"],
      [some("command", "The words of a command or of a group.")],
      [Flag("--json", None, False, "The commands as an OpenCLI document.")],
      [
        "List the commands, or the help of one command.",
        "With --json, the commands as an OpenCLI document.",
      ],
      "emrys help brief advance",
      NotACommand,
    ),
    Command(
      Init,
      ["init"],
      [],
      [],
      [
        "Write the starting files of a root of emrys in the",
        "current folder: the map, the templates and the settings.",
      ],
      "emrys init",
      ShowForm,
    ),
    Command(
      Install,
      ["install"],
      [],
      [],
      [
        "Write the skills of emrys for your agent. It asks",
        "where, and which folder structure.",
      ],
      "emrys install",
      NotACommand,
    ),
    Command(
      MapCheck,
      ["map", "check"],
      [],
      [],
      ["Check the Feature Map."],
      "emrys map check",
      NotACommand,
    ),
    Command(
      MapNext,
      ["map", "next"],
      [optional("area", "The id of an area of the map. Only its work.")],
      [],
      ["Print which work can start now."],
      "emrys map next",
      NotACommand,
    ),
    Command(
      MapRender,
      ["map", "render"],
      [],
      [],
      ["Print the map as a table."],
      "emrys map render",
      NotACommand,
    ),
    Command(
      Ready,
      ["ready"],
      [],
      [],
      ["Check the conditions of the repository."],
      "emrys ready",
      ShowForm,
    ),
    Command(
      RecordCheck,
      ["record", "check"],
      [some("file", "The paths of the records. With none, all records.")],
      [],
      ["Check some records, or all records."],
      "emrys record check docs/records/engine/0018-the-commands-are-one-table.md",
      NotACommand,
    ),
    Command(
      RecordNew,
      ["record", "new"],
      [
        Argument("level", "level", One, levels, "The level of the record."),
        required("slug", "The reason, in lower case words with hyphens."),
        optional(
          "id",
          "The id of the feature or of the area. Only with the level feature or area.",
        ),
      ],
      [],
      ["Create a record from the template."],
      "emrys record new engine one-table-of-commands",
      ShowForm,
    ),
    Command(
      SpecCheck,
      ["spec", "check"],
      [],
      [],
      ["Check the feature id of each specification file."],
      "emrys spec check",
      NotACommand,
    ),
    Command(
      SpecSearch,
      ["spec", "search"],
      [required("word", "The word to find. Case is ignored.")],
      [],
      ["Search the specification files, case ignored."],
      "emrys spec search refusal",
      ShowForm,
    ),
    Command(
      Uninstall,
      ["uninstall"],
      [],
      [],
      [
        "Remove the skills of emrys. It asks where, and which",
        "folder structure. emrys itself stays installed.",
      ],
      "emrys uninstall",
      NotACommand,
    ),
    Command(
      Version,
      ["version"],
      [],
      [],
      ["Print the version."],
      "emrys version",
      NotACommand,
    ),
  ]
}

/// The command of these words.
pub fn find(id: Id) -> Command {
  let assert Ok(command) = list.find(all(), fn(command) { command.id == id })
  command
}

/// The form of a command in the help: `brief new <name> [feature]`.
pub fn form(command: Command) -> String {
  [
    command.words,
    list.map(command.arguments, fn(argument) {
      shown(argument, "<" <> argument.name <> ">")
    }),
    list.map(command.flags, flag_form),
  ]
  |> list.flatten
  |> string.join(" ")
}

/// The refusal of a command whose form is wrong, with the values that a
/// placeholder accepts: `Use: emrys record new <product|...> <slug> [feature]`.
pub fn use_form(id: Id) -> String {
  let command = find(id)
  [
    ["Use: emrys", ..command.words],
    list.map(command.arguments, fn(argument) {
      case argument.accepted {
        [] -> shown(argument, "<" <> argument.label <> ">")
        values -> shown(argument, "<" <> string.join(values, "|") <> ">")
      }
    }),
    list.map(command.flags, flag_form),
  ]
  |> list.flatten
  |> string.join(" ")
}

fn shown(argument: Argument, required: String) -> String {
  case argument.arity {
    One -> required
    MaybeOne -> "[" <> argument.label <> "]"
    Any -> "[" <> argument.label <> " ...]"
  }
}

fn flag_form(flag: Flag) -> String {
  let text = case flag.value {
    None -> flag.name
    Some(value) -> flag.name <> " <" <> value <> ">"
  }
  case flag.required {
    True -> text
    False -> "[" <> text <> "]"
  }
}

/// The lines of the list of commands: a form, and its description at the
/// column 35, or on the next line when the form is long.
pub fn list_lines(commands: List(Command)) -> List(String) {
  list.flat_map(commands, fn(command) {
    let form = "emrys " <> form(command)
    let indent = string.repeat(" ", 34)
    case command.summary {
      [] -> ["  " <> form]
      [first, ..rest] -> {
        let more = list.map(rest, fn(line) { indent <> line })
        case string.length(form) <= 30 {
          True -> ["  " <> string.pad_end(form, 32, " ") <> first, ..more]
          False -> ["  " <> form, indent <> first, ..more]
        }
      }
    }
  })
}

/// The answer of `emrys help`.
pub fn list_text() -> String {
  [
    [title, ""],
    list_lines(all()),
    ["", ..exit_code_lines()],
    ["", "Run \"emrys help <command>\" for the help of one command."],
  ]
  |> list.flatten
  |> string.join("\n")
}

fn exit_code_lines() -> List(String) {
  [
    "Exit codes:",
    ..list.map(exit_codes, fn(code) {
      "  " <> int.to_string(code.0) <> "  " <> code.1
    })
  ]
}

/// The commands below these words.
pub fn below(words: List(String)) -> List(Command) {
  list.filter(all(), fn(command) {
    list.length(command.words) > list.length(words)
    && list.take(command.words, list.length(words)) == words
  })
}

/// The group of these words, if they are the first word of commands.
pub fn group(words: List(String)) -> Result(Group, Nil) {
  case words {
    [word] -> list.find(groups, fn(group) { group.word == word })
    _ -> Error(Nil)
  }
}

/// The help of a group: its commands, in the form of the list.
pub fn group_text(group: Group) -> String {
  [
    ["emrys " <> group.word <> ": " <> group.description, ""],
    list_lines(below([group.word])),
    [
      "",
      "Run \"emrys help "
        <> group.word
        <> " <command>\" for the help of one command.",
    ],
  ]
  |> list.flatten
  |> string.join("\n")
}

/// The help of one command: its form, its description, each argument and
/// option, and an example.
pub fn command_text(command: Command) -> String {
  let arguments =
    list.map(command.arguments, fn(argument) {
      let values = case argument.accepted {
        [] -> ""
        values -> " One of: " <> string.join(values, ", ") <> "."
      }
      #(
        shown(argument, "<" <> argument.name <> ">"),
        argument.description <> values,
      )
    })
  let flags =
    list.map(command.flags, fn(flag) {
      let required = case flag.required {
        True -> " Required."
        False -> ""
      }
      let name = case flag.value {
        None -> flag.name
        Some(value) -> flag.name <> " <" <> value <> ">"
      }
      #(name, flag.description <> required)
    })
  let width =
    list.fold(list.append(arguments, flags), 0, fn(width, row) {
      int.max(width, string.length(row.0))
    })
  let rows = fn(heading, rows: List(#(String, String))) {
    case rows {
      [] -> []
      _ -> [
        "",
        heading,
        ..list.map(rows, fn(row) {
          "  " <> string.pad_end(row.0, width + 2, " ") <> row.1
        })
      ]
    }
  }
  [
    ["emrys " <> form(command), "", string.join(command.summary, " ")],
    rows("Arguments:", arguments),
    rows("Options:", flags),
    ["", "Example:", "  " <> command.example],
  ]
  |> list.flatten
  |> string.join("\n")
}

/// The command whose words come first in these words, the longest one.
pub fn named(words: List(String)) -> Result(#(Command, List(String)), Nil) {
  all()
  |> list.filter(fn(command) {
    list.take(words, list.length(command.words)) == command.words
  })
  |> list.sort(fn(a, b) {
    int.compare(list.length(b.words), list.length(a.words))
  })
  |> list.first
  |> result.map(fn(command) {
    #(command, list.drop(words, list.length(command.words)))
  })
}

/// The refusal of words that name no command, with the nearest command and
/// the help to read.
pub fn not_a_command(words: List(String)) -> String {
  let group = case words {
    [first, _, ..] -> group([first])
    _ -> Error(Nil)
  }
  let known = case group {
    Ok(group) -> [group.word]
    Error(Nil) -> []
  }
  let nearest = case list.drop(words, list.length(known)) {
    [word, ..] -> nearest(word, below(known))
    [] -> Error(Nil)
  }
  let did_you_mean = case nearest {
    Ok(command) ->
      " Did you mean \"emrys " <> string.join(command.words, " ") <> "\"?"
    Error(Nil) -> ""
  }
  let read = case group {
    Ok(group) ->
      " Run \"emrys help "
      <> group.word
      <> "\" to see the commands of "
      <> group.word
      <> "."
    Error(Nil) -> " Run \"emrys help\" to see the commands."
  }
  "\""
  <> string.join(words, " ")
  <> "\" is not a command of emrys."
  <> did_you_mean
  <> read
}

/// The refusal of words that name a command in a wrong form, for a command
/// that does not show its form.
pub fn not_a_command_form(words: List(String)) -> String {
  "\""
  <> string.join(words, " ")
  <> "\" is not a command of emrys. Run \"emrys help\" to see the commands."
}

/// The command with a word nearest to this one: at most 2 changes, and at
/// most one change for each 3 letters. No command for a word that starts
/// with "-".
fn nearest(word: String, commands: List(Command)) -> Result(Command, Nil) {
  let limit = int.min(2, string.length(word) / 3)
  case string.starts_with(word, "-") {
    True -> Error(Nil)
    False ->
      commands
      |> list.map(fn(command) {
        let distance =
          list.fold(command.words, 1000, fn(best, other) {
            int.min(best, distance(word, other))
          })
        #(distance, command)
      })
      |> list.filter(fn(pair) { pair.0 <= limit })
      |> list.sort(fn(a, b) { int.compare(rank(a), rank(b)) })
      |> list.first
      |> result.map(fn(pair) { pair.1 })
  }
}

/// The edit distance of two words: the fewest letters to add, remove or
/// change.
pub fn distance(a: String, b: String) -> Int {
  let b = string.to_graphemes(b)
  let first = list.index_map(["", ..b], fn(_, i) { i })
  let last =
    string.to_graphemes(a)
    |> list.index_fold(first, fn(above, letter, i) {
      let #(row, _) =
        list.fold(list.zip(b, above), #([i + 1], above), fn(state, pair) {
          let #(row, rest) = state
          let #(other, diagonal) = pair
          let assert [left, ..] = row
          let assert [_, up, ..] = rest
          let cost = case letter == other {
            True -> 0
            False -> 1
          }
          let value = int.min(int.min(left + 1, up + 1), diagonal + cost)
          #([value, ..row], list.drop(rest, 1))
        })
      list.reverse(row)
    })
  let assert Ok(value) = list.last(last)
  value
}

/// A nearer word first, and then a shorter command.
fn rank(pair: #(Int, Command)) -> Int {
  pair.0 * 100 + list.length({ pair.1 }.words)
}
