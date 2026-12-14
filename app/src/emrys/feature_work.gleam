//// The kind of work "feature": a brief in two parts. The only module that
//// names its statuses and sections.

import emrys/brief.{type Brief}
import emrys/document
import emrys/feature_map.{type Feature}
import emrys/kind.{type NextStep, Kind, NextStep, Status}
import emrys/report
import emrys/settings.{type Settings}
import emrys/stacks as named_stacks
import emrys/trackers
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string

/// The statuses of the kind, in order, with their steps: for a question about
/// the order or the next step. Its rules do not know the map or the settings,
/// so a move asks `kind` (engine record 0028).
pub fn shape() -> Kind {
  kind([], settings.parse(""))
}

const first_status = "draft"

/// The kind of work "feature", with its faults.
pub type Kind =
  kind.Kind(Fault)

type Rule =
  kind.Rule(Fault)

/// A fault of a brief of a feature (engine record 0028). `describe_fault`
/// writes its words.
pub type Fault {
  /// No line "# Brief: <name>", or one with no name.
  NoTitle
  /// The title is the one of the template.
  TemplateTitle
  /// The line "Feature" is empty, or the text of the template.
  NoFeatureLine
  /// The line "Feature" names an id that the map does not have.
  UnknownFeature(id: String)
  NoWhy
  NoDoneWhen
  NoGoals
  NoNonGoals
  NoExamples
  /// The settings require a ticket, and the line is not "AB#<number>".
  BadTicket
  /// A fault of the lines of the trackers (engine record 0029).
  Link(trackers.LinkFault)
  NoFacts
  UncheckedFact
  /// A line of Part 2 does not start with yes or no.
  NotYesOrNo(line: String, heading: String)
  /// A line of "Stacks" names a stack that the settings do not have.
  NotAStack(name: String, stacks: List(String))
  /// "Breaking" is yes, and no row of "Contract changes" is breaking.
  BreakingWithoutRow
}

/// The words of the faults of a brief, or of a status that the kind does not
/// have.
pub fn describe_faults(
  faults: Result(List(Fault), kind.NotAStatus),
) -> List(String) {
  case faults {
    Ok(faults) -> list.map(faults, describe_fault)
    Error(kind.NotAStatus(status:, names:)) -> [
      "Status is \""
      <> status
      <> "\". Use one of: "
      <> string.join(names, " ")
      <> ".",
    ]
  }
}

/// The words of a fault, as a person reads them.
pub fn describe_fault(fault: Fault) -> String {
  case fault {
    NoTitle ->
      "the brief has no title. Write \"# Brief: <name>\" on the first line."
    TemplateTitle ->
      "the title is the template's, \""
      <> template_title
      <> "\". Write the name of the change."
    NoFeatureLine ->
      "The Feature line is empty. Write a feature id from "
      <> feature_map.path
      <> ", or \"none\"."
    UnknownFeature(id) ->
      "Feature \""
      <> id
      <> "\" is not in "
      <> feature_map.path
      <> ". Add the feature to the map, or correct the id."
    NoWhy -> "\"## Why\" is empty. Write the problem, and why now."
    NoDoneWhen ->
      "\"## Done when\" is empty. Write one sentence that a person can check."
    NoGoals -> "\"## Goals\" has no item."
    NoNonGoals ->
      "\"## Non-goals\" has no item. Write one thing that this change does not do."
    NoExamples ->
      "\"## Examples from the domain\" has no row with a source. Add one row of real input and expected output."
    BadTicket -> "The Ticket line must be AB#<number>."
    Link(fault) -> trackers.describe_link_fault(fault)
    NoFacts ->
      "\"## Verified facts\" has no row. Record one fact with the command or the file that you checked."
    UncheckedFact ->
      "A row in \"## Verified facts\" has an empty \"How it was checked\" column."
    NotYesOrNo(line, heading) ->
      "The line \"- "
      <> line
      <> ":\" in \"## "
      <> heading
      <> "\" must start with yes or no."
    NotAStack(name, stacks) ->
      "\"## Stacks\" has a line for "
      <> name
      <> ", which is not a stack of "
      <> settings.path
      <> ". Write one line for each stack: "
      <> string.join(stacks, ", ")
      <> "."
    BreakingWithoutRow ->
      "\"- Breaking:\" is yes, but no row of \"## Contract changes\" is breaking. Add the row, or write no."
  }
}

/// The kind, for the features of the map and the settings of the repository.
pub fn kind(ids: List(String), env: Settings) -> Kind {
  Kind(
    name: "feature",
    first: Status(
      name: first_status,
      rules: [title, feature_is_known(_, ids)],
      notes: [draft_load(_, settings.po_load_limit(env))],
      step: draft_step,
      entered: fn() { [] },
    ),
    rest: [
      Status(
        name: "proposed",
        rules: list.flatten([
          part_one(),
          case settings.require_ticket(env) {
            True -> [ticket]
            False -> []
          },
          [fn(text) { trackers.rule(env)(text) |> list.map(Link) }],
        ]),
        notes: [],
        step: proposed_step,
        entered: proposed_entered,
      ),
      Status(
        name: "accepted",
        rules: part_two(env),
        notes: [review],
        step: accepted_step,
        entered: accepted_entered,
      ),
      Status(
        name: "specified",
        rules: [],
        notes: [],
        step: specified_step,
        entered: specified_entered,
      ),
    ],
  )
}

/// The brief has a status from which it carries a link for each tracker, so
/// that emrys asks the trackers about its links (engine record 0029).
pub fn has_links(brief: Brief) -> Bool {
  case kind.locate(shape(), brief) {
    Ok(position) -> !list.contains(kind.later(position), "proposed")
    Error(_) -> False
  }
}

fn proposed_entered() -> List(String) {
  [
    "This status is the decision of the Product Owner. Next: a developer writes Part 2 with the skill emrys-plan.",
  ]
}

fn accepted_entered() -> List(String) {
  [
    "Owner of this step: developer, after the Product Owner agrees with the plan.",
    "Next: write the specifications as stubs with the skill emrys-specify, then STOP for the Product Owner.",
  ]
}

fn specified_entered() -> List(String) {
  [
    "This status is the decision of the Product Owner, after reading the stubs (emrys spec list <feature> --pending).",
    "An agent types it only on their explicit word, and names them in the commit.",
    "Next: a person approves and merges the planning pull request. Code starts after that merge.",
  ]
}

fn draft_step(name: String, _: Bool) -> NextStep {
  NextStep(
    next: [
      "The Product Owner completes Part 1 and decides \"proposed\". Then: emrys brief advance "
      <> name
      <> " --by <Product Owner>",
    ],
    skill: Some("emrys-brief"),
    who: "Product Owner",
  )
}

fn proposed_step(name: String, _: Bool) -> NextStep {
  NextStep(
    next: [
      "A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance "
      <> name
      <> " --by <Product Owner>",
    ],
    skill: Some("emrys-plan"),
    who: "developer, then Product Owner",
  )
}

fn accepted_step(name: String, _: Bool) -> NextStep {
  NextStep(
    next: [
      "Write the specifications as stubs in each stack that Part 2 names. Give the output of",
      "\"emrys spec list <feature> --pending\" to the Product Owner. STOP.",
      "The Product Owner decides \"specified\". Then: emrys brief advance "
        <> name
        <> " --by <Product Owner>",
    ],
    skill: Some("emrys-specify"),
    who: "developer, then Product Owner",
  )
}

fn specified_step(name: String, waits: Bool) -> NextStep {
  case waits {
    True ->
      NextStep(
        next: [
          "Open the planning pull request for this branch. After a person merges it: emrys brief advance "
          <> name
          <> " --by <that person>",
        ],
        skill: None,
        who: "a person approves the merge",
      )
    False ->
      NextStep(
        next: [
          "Write code until the specifications pass. Then close the brief with the skill emrys-close, and",
          "land it: emrys brief advance "
            <> name
            <> " --by <the architect or the lead developer>",
        ],
        skill: Some("emrys-implement, then emrys-close"),
        who: "developer. The architect or the lead developer approves the implementation pull request.",
      )
  }
}

const template_title = "<short name of the change>"

/// The first line with text is "# Brief: <name>", and the name is not the one
/// of the template.
fn title(text: String) -> List(Fault) {
  let first =
    document.lines(text)
    |> list.map(fn(line) { string.replace(line, "\u{FEFF}", "") |> string.trim })
    |> list.find(fn(line) { line != "" })
    |> result.unwrap("")
  case first {
    "# Brief:" <> name ->
      case string.trim(name) {
        "" -> [NoTitle]
        name if name == template_title -> [TemplateTitle]
        _ -> []
      }
    _ -> [NoTitle]
  }
}

/// The answer of a line "- Name: ..." of Part 2 (engine record 0028).
pub type Answer {
  Yes
  No
  /// No line, or nothing after the name.
  NotWritten
  /// The text of the template: "<yes or no ...>".
  Template
  /// A first word that is not yes or no.
  Other(word: String)
}

/// The answer of the line "- Name:" of a brief.
pub fn answer(text: String, line: String) -> Answer {
  case document.answer(text, line) {
    "yes" -> Yes
    "no" -> No
    "" -> NotWritten
    "<yes" -> Template
    word -> Other(word)
  }
}

fn is_answered(answer: Answer) -> Bool {
  case answer {
    Yes | No -> True
    NotWritten | Template | Other(_) -> False
  }
}

/// Yes, or not answered yet: a reader takes it as yes until Part 2 says.
fn may_be_yes(answer: Answer) -> Bool {
  case answer {
    Yes | NotWritten | Template -> True
    No | Other(_) -> False
  }
}

/// A draft whose Part 2 has text: a fact, or a line of "Stacks" or "Review
/// triggers" that starts with yes or no.
pub fn part_two_at_draft(found: Brief, env: Settings) -> Bool {
  let text = brief.text(found)
  let answered = fn(line) { is_answered(answer(text, line)) }
  brief.status(found) == first_status
  && {
    rows_with_a_first_cell(text, "Verified facts") != []
    || list.any(
      list.flatten([
        list.map(named_stacks.names(env), line_name),
        named_stacks.names(env),
        ["Contract", "Architecture", "Breaking"],
      ]),
      answered,
    )
  }
}

fn feature_is_known(text: String, ids: List(String)) -> List(Fault) {
  case brief.feature_of_text(text) {
    brief.NoFeature -> [NoFeatureLine]
    brief.Maintenance -> []
    brief.OfFeature(id) ->
      case list.contains(ids, id) {
        True -> []
        False -> [UnknownFeature(id)]
      }
  }
}

fn part_one() -> List(Rule) {
  [
    needs(fn(text) { document.section(text, "Why") |> document.written }, NoWhy),
    needs(
      fn(text) { document.section(text, "Done when") |> document.written },
      NoDoneWhen,
    ),
    needs(items(_, "Goals"), NoGoals),
    needs(items(_, "Non-goals"), NoNonGoals),
    needs(examples, NoExamples),
  ]
}

fn part_two(env: Settings) -> List(Rule) {
  let names = named_stacks.names(env)
  let contract = case named_stacks.listed(env), settings.contract_compare(env) {
    False, _ | _, True -> [yes_or_no("Contract", "Stacks")]
    True, False -> []
  }
  list.flatten([
    [facts],
    // The Contract line comes after the first stack, as in the template.
    list.map(list.take(names, 1), stack_line),
    contract,
    list.map(list.drop(names, 1), stack_line),
    [only_stacks(_, names)],
    list.map(["Architecture", "Breaking"], yes_or_no(_, "Review triggers")),
    [breaking],
  ])
}

fn needs(found: fn(String) -> List(a), fault: Fault) -> Rule {
  fn(text) {
    case found(text) {
      [] -> [fault]
      _ -> []
    }
  }
}

fn items(text: String, heading: String) -> List(String) {
  document.section(text, heading) |> document.items
}

fn examples(text: String) -> List(List(String)) {
  example_rows(text)
}

/// The rows of "Examples from the domain" that have a source.
pub fn example_rows(text: String) -> List(List(String)) {
  rows_with_a_first_cell(text, "Examples from the domain")
}

fn rows_with_a_first_cell(text: String, heading: String) -> List(List(String)) {
  document.section(text, heading)
  |> document.rows
  |> list.filter(fn(row) { is_filled(document.cell(row, 1)) })
}

fn is_filled(cell: String) -> Bool {
  cell != "" && !string.starts_with(cell, "<")
}

fn ticket(text: String) -> List(Fault) {
  let digits = case document.field(text, "Ticket") {
    "AB#" <> digits -> string.to_graphemes(digits)
    _ -> []
  }
  case
    digits != [] && list.all(digits, fn(d) { string.contains("0123456789", d) })
  {
    True -> []
    False -> [BadTicket]
  }
}

fn facts(text: String) -> List(Fault) {
  let #(checked, unchecked) =
    rows_with_a_first_cell(text, "Verified facts")
    |> list.partition(fn(row) { is_filled(document.cell(row, 2)) })
  list.append(
    case checked {
      [] -> [NoFacts]
      _ -> []
    },
    case unchecked {
      [] -> []
      _ -> [UncheckedFact]
    },
  )
}

fn yes_or_no(line: String, heading: String) -> Rule {
  fn(text) {
    case is_answered(answer(text, line)) {
      True -> []
      False -> [NotYesOrNo(line, heading)]
    }
  }
}

/// The rows of "Contract changes" are not judged: that is the feature
/// "contract". With no row, no row is breaking.
fn breaking(text: String) -> List(Fault) {
  let rows = rows_with_a_first_cell(text, "Contract changes")
  case answer(text, "Breaking"), rows {
    Yes, [] -> [BreakingWithoutRow]
    _, _ -> []
  }
}

/// The levels of records of the stacks of the settings.
pub fn stack_levels(env: Settings) -> List(String) {
  named_stacks.names(env)
}

/// The name of the Stacks line of a stack, as a person writes it: "Engine".
pub fn line_name(stack: String) -> String {
  string.capitalise(stack)
}

/// The answer of the Stacks line of a stack, with the case of its name
/// ignored.
fn stack_answer(text: String, stack: String) -> Answer {
  case answer(text, line_name(stack)) {
    NotWritten -> answer(text, stack)
    found -> found
  }
}

/// The Stacks line of a stack starts with yes or no.
fn stack_line(stack: String) -> Rule {
  fn(text) {
    case is_answered(stack_answer(text, stack)) {
      True -> []
      False -> yes_or_no(line_name(stack), "Stacks")(text)
    }
  }
}

/// Each line of "## Stacks" is a stack of the settings, or Contract.
fn only_stacks(text: String, names: List(String)) -> List(Fault) {
  document.section(text, "Stacks")
  |> document.items
  |> list.filter_map(fn(item) {
    case string.split_once(string.drop_start(item, 2), ":") {
      Ok(#(name, _)) -> {
        let name = string.lowercase(string.trim(name))
        case name == "contract" || list.contains(names, name) {
          True -> Error(Nil)
          False -> Ok(NotAStack(name, names))
        }
      }
      Error(Nil) -> Error(Nil)
    }
  })
}

/// Each item that a close keeps or lets go, with its section.
pub fn kept_items(text: String) -> List(#(String, String)) {
  list.flat_map(["Non-goals", "Open questions", "Decisions"], fn(section) {
    document.section(text, section)
    |> document.items
    |> list.map(fn(item) { #(section, item) })
  })
}

/// The brief says that an architect must review.
pub fn architecture(text: String) -> Bool {
  answer(text, "Architecture") == Yes
}

/// The brief may change the architecture: its line "Architecture" says yes,
/// or does not say yet.
pub fn may_change_architecture(text: String) -> Bool {
  may_be_yes(answer(text, "Architecture"))
}

/// The levels of records that a brief reads: each stack that it changes, or
/// each stack while its Part 2 does not say.
pub fn stacks(text: String, env: Settings) -> List(String) {
  list.filter(named_stacks.names(env), fn(stack) {
    may_be_yes(stack_answer(text, stack))
  })
}

/// The briefs against the map: the rules for parallel work.
pub fn against_map(
  briefs: List(Brief),
  features: List(Feature),
) -> List(String) {
  let #(_, faults) =
    list.fold(briefs, #([], []), fn(state, each) {
      let #(seen, faults) = state
      let path = brief.path(each)
      case brief.feature(each) {
        brief.OfFeature(id) ->
          case list.find(features, fn(feature) { feature.id == id }) {
            Error(Nil) -> state
            Ok(feature) -> #(
              [id, ..seen],
              list.append(
                faults,
                list.append(
                  dropped(path, feature),
                  in_work_already(path, id, seen),
                ),
              ),
            )
          }
        brief.Maintenance | brief.NoFeature -> state
      }
    })
  list.append(faults, contract_changes(briefs))
}

fn dropped(path: String, feature: Feature) -> List(String) {
  case feature.horizon {
    feature_map.Dropped -> [
      path
      <> ": feature \""
      <> feature.id
      <> "\" is dropped. Delete the brief, or change the horizon.",
    ]
    _ -> []
  }
}

fn in_work_already(
  path: String,
  id: String,
  seen: List(String),
) -> List(String) {
  case list.contains(seen, id) {
    True -> [
      path
      <> ": feature \""
      <> id
      <> "\" has a brief in work already. Only one brief for each feature. The second brief waits on its branch.",
    ]
    False -> []
  }
}

fn contract_changes(briefs: List(Brief)) -> List(String) {
  case
    list.filter(briefs, fn(each) { answer(brief.text(each), "Contract") == Yes })
  {
    [] | [_] -> []
    several -> [
      "Two briefs change the contract: "
      <> string.join(list.map(several, brief.path), " ")
      <> ". Only one change to the contract can be in work.",
    ]
  }
}

/// The load, from the draft on: the Product Owner sees it before they
/// propose the brief, when a split costs less. A draft with no decision to
/// judge has no load to show.
fn draft_load(text: String, limit: Int) -> List(String) {
  case document.field(text, "Status"), decisions(text) {
    "draft", 0 -> []
    _, _ -> load(text, limit)
  }
}

/// The count of the decisions that the Product Owner judges in a brief: its
/// example rows, its non-goals and its open questions.
pub fn decisions(text: String) -> Int {
  list.length(examples(text))
  + list.length(items(text, "Non-goals"))
  + list.length(items(text, "Open questions"))
}

/// The decisions that the Product Owner must judge.
fn load(text: String, limit: Int) -> List(String) {
  let rows = list.length(examples(text))
  let non_goals = list.length(items(text, "Non-goals"))
  let questions = list.length(items(text, "Open questions"))
  let total = rows + non_goals + questions
  let warning = case total > limit {
    True -> [
      report.render(report.Warned(
        "The load is above the limit of "
        <> int.to_string(limit)
        <> " ("
        <> settings.path
        <> "). Propose a split to the Product Owner.",
      )),
    ]
    False -> []
  }
  [
    "      The Product Owner's load: "
      <> int.to_string(total)
      <> " decision(s) to judge ("
      <> int.to_string(rows)
      <> " example row(s), "
      <> int.to_string(non_goals)
      <> " non-goal(s), "
      <> int.to_string(questions)
      <> " open question(s)).",
    ..warning
  ]
}

fn review(text: String) -> List(String) {
  case answer(text, "Architecture"), answer(text, "Breaking") {
    Yes, _ | _, Yes -> [
      "      A review trigger is yes: an architect must be in the review of this brief.",
    ]
    _, _ -> []
  }
}
