//// The commands of emrys, as one table (engine record 0018): the words of
//// each command, its arguments and options, its description, and an example.
//// The list of `emrys help`, the help of one command or group, each "Use:"
//// refusal, the nearest command and the OpenCLI document come from it.

import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// One command of the table. `cli.gleam` gives each one its handler.
pub type Id {
  AgentsSync
  BranchPrune
  BriefAdvance
  BriefCheck
  BriefClose
  BriefDrop
  BriefNew
  BriefNext
  BriefSync
  Check
  Context
  DiscoveryList
  DiscoveryNew
  FeatureVerify
  FindingList
  FindingNew
  FoundationList
  FoundationNew
  Help
  Init
  MapCheck
  MapList
  MapNext
  MapQueue
  Ready
  RecordCheck
  RecordNew
  ReportCycle
  ReportTests
  Role
  SettingsMigrate
  SkillsInstall
  SkillsRemove
  SkillsSync
  SpecCheck
  SpecList
  SpecSearch
  StackInstall
  StackNew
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

/// Which words an argument takes.
pub type Takes {
  /// A name, an id or a path: never a word that starts with "--".
  AName
  /// Free text, such as the word of a search: any word.
  AnyText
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
    takes: Takes,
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
  Group(word: String, description: String, alone: Alone)
}

/// What the first word of a group gives with no other word.
pub type Alone {
  /// The help of the group, as an answer.
  HelpOfGroup
  /// A refusal with the form of each command of the group: the word alone
  /// changes the repository in no way that a person can choose.
  FormsOfGroup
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
  Group("agents", "the instructions for an agent, in AGENTS.md", HelpOfGroup),
  Group("branch", "the branches of the briefs", HelpOfGroup),
  Group("brief", "start and follow a brief", HelpOfGroup),
  Group("discovery", "the requests before they are features", HelpOfGroup),
  Group("feature", "a feature and the map", HelpOfGroup),
  Group("finding", "the findings of the trial", HelpOfGroup),
  Group("foundation", "the checklists of the foundation", HelpOfGroup),
  Group("map", "the Feature Map", HelpOfGroup),
  Group("record", "the records of reasons", HelpOfGroup),
  Group("report", "the reports for a person, by kind", HelpOfGroup),
  Group("settings", "the settings of emrys", HelpOfGroup),
  Group("skills", "the skills of emrys for your agent", HelpOfGroup),
  Group("spec", "the specifications", HelpOfGroup),
  Group("stack", "the stacks of the specifications", FormsOfGroup),
]

fn required(name: String, description: String) -> Argument {
  Argument(name, name, One, [], description, AName)
}

fn optional(name: String, description: String) -> Argument {
  Argument(name, name, MaybeOne, [], description, AName)
}

fn some(name: String, description: String) -> Argument {
  Argument(name, name, Any, [], description, AName)
}

fn free_text(name: String, description: String) -> Argument {
  Argument(name, name, One, [], description, AnyText)
}

const brief_name = "The name of the brief: docs/briefs/<name>.md."

const feature_id = "The id of a feature in docs/feature-map.yml."

pub const levels = ["product", "engine", "client", "area", "feature"]

/// The table, in the order of the list of `emrys help`.
pub fn all() -> List(Command) {
  [
    Command(
      AgentsSync,
      ["agents", "sync"],
      [],
      [],
      [
        "Write again the section of AGENTS.md that emrys owns,",
        "between its two marks. No other line of the file changes.",
      ],
      "emrys agents sync",
      ShowForm,
    ),
    Command(
      BranchPrune,
      ["branch", "prune"],
      [],
      [],
      [
        "Delete the branches of closed briefs that the main",
        "branch has in full.",
      ],
      "emrys branch prune",
      NotACommand,
    ),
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
      BriefDrop,
      ["brief", "drop"],
      [required("name", brief_name)],
      [
        Flag(
          "--by",
          Some("person"),
          True,
          "The person who made the decision. An agent does not drop a brief.",
        ),
        Flag(
          "--reason",
          Some("text"),
          True,
          "Why the change does not continue, in the words of the person.",
        ),
      ],
      [
        "Delete a brief in its planning: the decision that",
        "the change does not continue.",
      ],
      "emrys brief drop help-for-agents --by \"Sir Approvesalot\" --reason \"Too costly\"",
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
      BriefSync,
      ["brief", "sync"],
      [required("name", brief_name)],
      [],
      [
        "Write the pending specifications of the feature into",
        "the brief, for a Product Owner. A developer runs it.",
      ],
      "emrys brief sync help-for-agents",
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
          AName,
        ),
      ],
      [],
      ["Print the files to read for a brief or a feature."],
      "emrys context help-for-agents",
      ShowForm,
    ),
    Command(
      DiscoveryList,
      ["discovery", "list"],
      [],
      [],
      ["Print the discovery notes and their state."],
      "emrys discovery list",
      NotACommand,
    ),
    Command(
      DiscoveryNew,
      ["discovery", "new"],
      [
        required("name", "The request, in lower case words with hyphens."),
      ],
      [],
      ["Create a discovery note from the template."],
      "emrys discovery new client-kickoff",
      ShowForm,
    ),
    Command(
      FeatureVerify,
      ["feature", "verify"],
      [required("feature", feature_id)],
      [],
      ["Compare the results of a feature with the map."],
      "emrys feature verify usage",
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
        required("name", "What happened, in lower case words with hyphens."),
      ],
      [],
      ["Create a finding from the template."],
      "emrys finding new help-is-refused",
      ShowForm,
    ),
    Command(
      FoundationList,
      ["foundation", "list"],
      [],
      [],
      ["Print each item of the foundation checklists, with its ending."],
      "emrys foundation list",
      NotACommand,
    ),
    Command(
      FoundationNew,
      ["foundation", "new"],
      [required("stack", "A stack of the settings, or project.")],
      [],
      [
        "Create the foundation checklist of the project, or of",
        "a stack, from its template.",
      ],
      "emrys foundation new project",
      ShowForm,
    ),
    Command(
      Help,
      ["help"],
      [some("command", "The words of a command or of a group.")],
      [
        Flag("--json", None, False, "The commands as an OpenCLI document."),
        Flag("--agent", None, False, "The instructions for an agent."),
      ],
      [
        "List the commands, or the help of one command.",
        "With --json, the commands as an OpenCLI document.",
        "With --agent, the instructions for an agent.",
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
        "current folder: the map, the templates, the settings",
        "and AGENTS.md.",
      ],
      "emrys init",
      ShowForm,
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
      MapList,
      ["map", "list"],
      [],
      [],
      ["Print the map as a table."],
      "emrys map list",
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
      MapQueue,
      ["map", "queue"],
      [
        required("feature", "The id of a feature of the map."),
        some("name", "The names of its briefs, in the order of their work."),
      ],
      [],
      [
        "Write the order of the briefs of a feature in",
        "the map: its line \"queue\".",
      ],
      "emrys map queue invoices late-fees card-form",
      ShowForm,
    ),
    Command(
      Ready,
      ["ready"],
      [],
      [],
      [
        "Check that the foundation is in place: the",
        "specifications, the adapters, the stack records, and",
        "the gate.",
      ],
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
        Argument(
          "level",
          "level",
          One,
          levels,
          "The level of the record.",
          AName,
        ),
        optional(
          "id",
          "The id of the feature or of the area. Only with the level feature or area.",
        ),
        required("name", "The reason, in lower case words with hyphens."),
      ],
      [],
      ["Create a record from the template."],
      "emrys record new engine one-table-of-commands",
      ShowForm,
    ),
    Command(
      ReportCycle,
      ["report", "cycle"],
      [],
      [],
      ["Write the report of the cycle since the last report."],
      "emrys report cycle",
      NotACommand,
    ),
    Command(
      ReportTests,
      ["report", "tests"],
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
      "emrys report tests usage",
      ShowForm,
    ),
    Command(
      Role,
      ["role"],
      [
        Argument(
          "role",
          "product-owner|developer",
          MaybeOne,
          ["product-owner", "developer"],
          "Your role on this computer. With none, print it. With no role set, you are a developer.",
          AName,
        ),
      ],
      [],
      [
        "Print or set your role on this computer: developer,",
        "or product-owner, which needs no tool of a stack.",
      ],
      "emrys role product-owner",
      ShowForm,
    ),
    Command(
      SettingsMigrate,
      ["settings", "migrate"],
      [],
      [],
      [
        "Write emrys.toml from tools/settings.env, the old",
        "settings file, and delete that file.",
      ],
      "emrys settings migrate",
      ShowForm,
    ),
    Command(
      SkillsInstall,
      ["skills", "install"],
      [],
      [],
      [
        "Write the skills of emrys for your agent. It asks",
        "where, and which folder structure.",
      ],
      "emrys skills install",
      NotACommand,
    ),
    Command(
      SkillsRemove,
      ["skills", "remove"],
      [],
      [],
      [
        "Remove the skills of emrys. It asks where, and which",
        "folder structure. emrys itself stays installed.",
      ],
      "emrys skills remove",
      NotACommand,
    ),
    Command(
      SkillsSync,
      ["skills", "sync"],
      [],
      [
        Flag(
          "--place",
          Some("place"),
          False,
          "Where the folder of the skills is: profile, your home folder, or project, the current folder. Give it with --structure.",
        ),
        Flag(
          "--structure",
          Some("structure"),
          False,
          "The folder structure: agents, for .agents/skills, or claude, for .claude/skills. Give it with --place.",
        ),
      ],
      [
        "Write the skills of emrys again, with no question, in",
        "each folder that has them. It replaces a skill that",
        "differs, and removes a skill that emrys no longer has.",
        "With --place and --structure, in that one folder.",
      ],
      "emrys skills sync",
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
      SpecList,
      ["spec", "list"],
      [required("feature", feature_id)],
      [
        Flag("--all", None, False, "Also the tests and the recorded cases."),
        Flag("--pending", None, False, "Only the specifications with no code."),
      ],
      [
        "Print all specifications of a feature. With --all,",
        "also its tests and recorded cases. With --pending,",
        "only the specifications with no code.",
      ],
      "emrys spec list usage --all",
      ShowForm,
    ),
    Command(
      SpecSearch,
      ["spec", "search"],
      [free_text("word", "The word to find. Case is ignored.")],
      [],
      ["Search the specification files, case ignored."],
      "emrys spec search refusal",
      ShowForm,
    ),
    Command(
      StackInstall,
      ["stack", "install"],
      [required("name", "The name of a stack in the settings.")],
      [],
      ["Install the tools of a stack, with its install command."],
      "emrys stack install api",
      ShowForm,
    ),
    Command(
      StackNew,
      ["stack", "new"],
      [
        required(
          "name",
          "The name of the new stack: small letters, digits and \"-\".",
        ),
        required(
          "template",
          "The template of its test tool: bobcat, serenity-js or dream_test.",
        ),
      ],
      [
        Flag(
          "--folder",
          Some("folder"),
          False,
          "The folder of the new specification project, from the root. With no folder, it is specs/<name>.",
        ),
      ],
      ["Add a stack from the template of its test tool."],
      "emrys stack new api bobcat",
      ShowForm,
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

/// A name that a command had before (engine record 0042). It is not a
/// command: its words refuse, and the refusal names what replaced it.
pub type Former {
  Former(words: List(String), fate: Fate)
}

/// What came of a former name. `shown` is the new form, after "emrys ".
pub type Fate {
  /// The command has these new words.
  RenamedTo(id: Id, shown: String)
  /// The command is removed, and another one does its work.
  RemovedFor(id: Id, shown: String)
}

/// The former names, in the order of the list of `emrys help`.
pub fn formers() -> List(Former) {
  [
    renamed(["brief", "pending"], BriefSync),
    Former(
      ["brief", "status"],
      RemovedFor(BriefAdvance, "brief advance <name> --by <person>"),
    ),
    renamed(["cycle", "report"], ReportCycle),
    renamed(["feature", "check"], FeatureVerify),
    Former(
      ["feature", "pending"],
      RenamedTo(SpecList, "spec list <feature> --pending"),
    ),
    renamed(["feature", "report"], ReportTests),
    renamed(["feature", "specs"], SpecList),
    renamed(["install"], SkillsInstall),
    renamed(["map", "render"], MapList),
    renamed(["stack", "add"], StackNew),
    renamed(["uninstall"], SkillsRemove),
  ]
}

/// A former name whose new form is the words of its command.
fn renamed(words: List(String), id: Id) -> Former {
  Former(words, RenamedTo(id, string.join(find(id).words, " ")))
}

/// The former name that these words start with.
pub fn former(words: List(String)) -> Result(Former, Nil) {
  list.find(formers(), fn(former) {
    list.take(words, list.length(former.words)) == former.words
  })
}

/// The refusal of a former name: the new form, and where its help is.
pub fn former_text(former: Former) -> String {
  let old = "\"emrys " <> string.join(former.words, " ") <> "\""
  let #(said, id) = case former.fate {
    RenamedTo(id:, shown:) -> #(
      old <> " has a new name: \"emrys " <> shown <> "\".",
      id,
    )
    RemovedFor(id:, shown:) -> #(
      old <> " is removed. Use \"emrys " <> shown <> "\".",
      id,
    )
  }
  said
  <> " Run \"emrys help "
  <> string.join(find(id).words, " ")
  <> "\" to see its form."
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
/// placeholder accepts: `Use: emrys record new <product|...> [id] <name>`.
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

/// An option with the word that it takes: `--by <person>`.
fn flag_text(flag: Flag) -> String {
  case flag.value {
    None -> flag.name
    Some(value) -> flag.name <> " <" <> value <> ">"
  }
}

fn flag_form(flag: Flag) -> String {
  let text = flag_text(flag)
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

/// The refusal of a group alone: the form of each of its commands.
pub fn forms_of_group(group: Group) -> String {
  below([group.word])
  |> list.map(fn(command) { use_form(command.id) })
  |> string.join("\n")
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

/// The first word that starts with "--" and that the command does not
/// declare as an option. The word after an option that takes a value is its
/// value. None for a command with an argument of free text.
pub fn unknown_option(
  command: Command,
  words: List(String),
) -> Result(String, Nil) {
  case list.any(command.arguments, fn(argument) { argument.takes == AnyText }) {
    True -> Error(Nil)
    False -> first_unknown(command.flags, words)
  }
}

fn first_unknown(
  flags: List(Flag),
  words: List(String),
) -> Result(String, Nil) {
  case words {
    [] -> Error(Nil)
    [word, ..rest] ->
      case string.starts_with(word, "--") {
        False -> first_unknown(flags, rest)
        True -> {
          let name = case string.split_once(word, "=") {
            Ok(#(name, _)) -> name
            Error(Nil) -> word
          }
          case list.find(flags, fn(flag) { flag.name == name }) {
            Error(Nil) -> Ok(word)
            Ok(Flag(value: Some(_), ..)) if name == word ->
              first_unknown(flags, list.drop(rest, 1))
            Ok(_) -> first_unknown(flags, rest)
          }
        }
      }
  }
}

/// The refusal of a word that is not an option of the command, with the
/// options that it has.
pub fn not_an_option(command: Command, word: String) -> String {
  let name = string.join(command.words, " ")
  let options = case command.flags {
    [] -> "It has no options."
    flags ->
      "Its options: " <> string.join(list.map(flags, flag_text), ", ") <> "."
  }
  "\""
  <> word
  <> "\" is not an option of \"emrys "
  <> name
  <> "\". "
  <> options
  <> " Run \"emrys help "
  <> name
  <> "\" to see its form."
}

/// The instructions for an agent, of `emrys help --agent`: the rule of the
/// process, the commands to start with, and the list and the exit codes of
/// `emrys help`.
pub fn agent_text() -> String {
  [
    [
      "emrys: instructions for an agent",
      "",
      "Agents type, people approve. Type the decision of a person only on their explicit word, and name them with --by.",
      "Do not guess a command or an option. Each command is in the list below, and \"emrys help <command>\" gives its form.",
      "",
      "Start with these commands:",
    ],
    list_lines(list.map([Ready, MapNext, BriefNext, Context], find)),
    ["", "Each command:"],
    list_lines(all()),
    ["", ..exit_code_lines()],
    [
      "",
      "Only \"emrys help --json\" answers in JSON. Each other command answers in text.",
      "When a command or a skill does not work, run \"emrys finding new <name>\".",
    ],
  ]
  |> list.flatten
  |> string.join("\n")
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
