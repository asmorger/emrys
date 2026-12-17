//// The command line of emrys, as a pure function: arguments in, an outcome
//// out. It prints nothing, and gets the files through functions, so it runs
//// on both targets.

import emrys/agents
import emrys/branch_prune
import emrys/brief
import emrys/brief_advance
import emrys/brief_close
import emrys/brief_drop
import emrys/brief_next
import emrys/brief_pending
import emrys/checks.{type Printed, Fault, FileFault, Line}
import emrys/commands.{type Id}
import emrys/context
import emrys/cycle_report
import emrys/discovery
import emrys/feature_check
import emrys/feature_map
import emrys/feature_pages
import emrys/feature_report
import emrys/files.{type Files}
import emrys/finding
import emrys/foundation
import emrys/init
import emrys/install
import emrys/map_next
import emrys/map_queue
import emrys/map_render
import emrys/new_brief
import emrys/new_record
import emrys/opencli
import emrys/paths
import emrys/ready
import emrys/report
import emrys/role
import emrys/settings
import emrys/settings_migrate
import emrys/skills_sync
import emrys/specification
import emrys/stack_add
import emrys/stack_install
import emrys/uninstall
import emrys/worktree_work
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

pub const version = "0.13.0"

/// What a run of the command gives: the text to print, and the exit code.
/// A refusal goes to the error stream, with a code that is not 0. A report is
/// the answer that a person asked for, and it has faults.
pub type Outcome {
  Answer(text: String)
  Report(text: String)
  /// The exit code of a refusal is 2 (`commands.exit_codes`).
  Refusal(text: String)
}

/// A report of one fault.
fn failed(fault: String) -> Outcome {
  Report(report.render(report.Failed(fault)))
}

pub fn run(arguments: List(String), files: Files) -> Outcome {
  let asked = case arguments {
    ["help", ..words] -> words
    words -> words
  }
  case commands.former(asked) {
    Ok(former) -> Refusal(commands.former_text(former))
    Error(Nil) ->
      case
        needs_no_settings(arguments),
        settings.is_old(files) && !is_migration(arguments),
        settings.is_known(settings.read(files))
      {
        True, _, _ | False, False, True -> run_a_command(arguments, files)
        // The old file is not read, and the defaults are not the settings of
        // the team (engine record 0048).
        False, True, _ -> failed(settings.old_fault)
        // The settings of a broken emrys.toml are not known, so no command
        // runs with them (engine record 0045).
        False, False, False -> failed(settings.describe_fault(settings.NotToml))
      }
  }
}

/// One line for each folder of emrys that is not at the root, for an agent
/// that reads a skill with the names of the root (engine record 0046).
fn moved_folders(files: Files) -> String {
  case settings.is_known(settings.read(files)) {
    False -> ""
    True ->
      paths.moved(paths.read(files))
      |> list.map(fn(folder) {
        "\nThe folder " <> folder.0 <> " of emrys is " <> folder.1 <> "."
      })
      |> string.concat
      |> fn(lines) {
        case lines {
          "" -> ""
          _ -> "\n" <> lines
        }
      }
  }
}

/// The words ask only for the help or the version of emrys, which read no
/// settings.
fn needs_no_settings(arguments: List(String)) -> Bool {
  case arguments {
    [] | ["help", ..] | ["version"] | ["--version"] -> True
    words -> list.any(words, list.contains(commands.help_flags, _))
  }
}

/// The one command that reads the old file of the settings.
fn is_migration(arguments: List(String)) -> Bool {
  case commands.named(arguments) {
    Ok(#(command, _)) -> command.id == commands.SettingsMigrate
    Error(Nil) -> False
  }
}

fn run_a_command(arguments: List(String), files: Files) -> Outcome {
  case
    list.split_while(arguments, fn(word) {
      !list.contains(commands.help_flags, word)
    })
  {
    #(before, [_, ..]) -> Answer(help_of_words(before))
    #(_, []) ->
      case arguments {
        [] -> Answer(commands.list_text())
        ["--version"] -> Answer(version_text())
        words -> dispatch(words, files)
      }
  }
}

/// The command that the words name, run with the rest of the words.
fn dispatch(words: List(String), files: Files) -> Outcome {
  case commands.named(words) {
    Ok(#(command, rest)) ->
      case commands.unknown_option(command, rest) {
        Ok(word) -> Refusal(commands.not_an_option(command, word))
        Error(Nil) ->
          case handle(command.id, files, rest) {
            Ok(outcome) -> outcome
            Error(Nil) ->
              case command.wrong_form {
                commands.ShowForm -> Refusal(commands.use_form(command.id))
                commands.NotACommand ->
                  Refusal(commands.not_a_command_form(words))
              }
          }
      }
    Error(Nil) ->
      case commands.group(words) {
        Ok(commands.Group(alone: commands.FormsOfGroup, ..) as group) ->
          Refusal(commands.forms_of_group(group))
        Ok(group) -> Answer(commands.group_text(group))
        Error(Nil) -> Refusal(commands.not_a_command(words))
      }
  }
}

/// The help before a --help or -h: of the longest command that the words
/// name, or of their group, or the list.
fn help_of_words(words: List(String)) -> String {
  case commands.named(words) {
    Ok(#(command, _)) -> commands.command_text(command)
    Error(Nil) ->
      case commands.group(list.take(words, 1)) {
        Ok(group) -> commands.group_text(group)
        Error(Nil) -> commands.list_text()
      }
  }
}

/// `emrys help <words>`: the words must name a command or a group.
fn help(words: List(String)) -> Outcome {
  case commands.named(words), commands.group(words) {
    Ok(#(command, [])), _ -> Answer(commands.command_text(command))
    _, Ok(group) -> Answer(commands.group_text(group))
    _, _ -> Refusal(commands.not_a_command(words))
  }
}

fn install_outcome(files: Files) -> Outcome {
  case install.run(files) {
    install.Installed(text:) -> Answer(text)
    install.Failed(text:) | install.Stopped(text:) -> Report(text)
    install.NoTerminal(text:) -> Refusal(text)
  }
}

fn init_outcome(files: Files) -> Outcome {
  case init.run(files) {
    init.Started(text:) -> Answer(text)
    init.Failed(text:) -> Report(text)
  }
}

fn uninstall_outcome(files: Files) -> Outcome {
  case uninstall.run(files) {
    uninstall.Uninstalled(text:) -> Answer(text)
    uninstall.Failed(text:) | uninstall.Stopped(text:) -> Report(text)
    uninstall.NoTerminal(text:) -> Refusal(text)
  }
}

fn skills_sync_outcome(
  files: Files,
  words: List(String),
) -> Result(Outcome, Nil) {
  case skills_sync.target(words) {
    Ok(target) ->
      Ok(case skills_sync.run(files, target) {
        skills_sync.Synced(text:) -> Answer(text)
        skills_sync.Failed(text:) -> Report(text)
      })
    Error(fault) -> skills_sync.describe_fault(fault) |> result.map(Refusal)
  }
}

fn version_text() -> String {
  "emrys " <> version
}

/// What a command does with the words after its own. Error(Nil) when their
/// form is wrong: the table says what the person sees then.
fn handle(id: Id, files: Files, words: List(String)) -> Result(Outcome, Nil) {
  case for_a_role(id) {
    False -> for_anybody(id, files, words)
    True ->
      case role.of(files) {
        role.ProductOwner -> for_product_owner(id, files, words)
        role.Developer -> for_anybody(id, files, words)
      }
  }
}

/// The commands whose answer depends on the role of the person.
fn for_a_role(id: Id) -> Bool {
  case id {
    commands.Ready
    | commands.FeatureVerify
    | commands.SpecList
    | commands.ReportTests
    | commands.BriefClose
    | commands.BriefSync -> True
    _ -> False
  }
}

/// A Product Owner has no tool of a stack (engine record 0035): `ready` and
/// the pending page need none, and a command that needs one is refused.
fn for_product_owner(
  id: Id,
  files: Files,
  words: List(String),
) -> Result(Outcome, Nil) {
  case id, words {
    commands.Ready, [] ->
      Ok(case ready.lines_for_product_owner(files) {
        Ok(lines) -> Answer(string.join(lines, "\n"))
        Error(lines) -> Report(string.join(lines, "\n"))
      })
    commands.SpecList, [feature, "--pending"] ->
      Ok(case feature_map.read(files) {
        Error(fault) -> failed(fault)
        Ok(features) ->
          case list.any(features, fn(known) { known.id == feature }) {
            False -> failed(feature_map.not_in_map(paths.read(files), feature))
            True ->
              case brief_pending.of_feature(files, feature) {
                Ok(lines) -> Answer(string.join(lines, "\n"))
                Error(fault) -> failed(fault)
              }
          }
      })
    commands.FeatureVerify, [feature] ->
      Ok(Refusal(
        needs_tools(commands.find(id).words)
        <> " A Product Owner runs: emrys spec list "
        <> feature
        <> " --pending",
      ))
    commands.SpecList, [_]
    | commands.SpecList, [_, "--all"]
    | commands.ReportTests, []
    | commands.ReportTests, [_]
    | commands.BriefClose, [_]
    | commands.BriefSync, [_]
    -> Ok(Refusal(needs_tools(commands.find(id).words)))
    _, _ -> for_anybody(id, files, words)
  }
}

/// The refusal of a command that needs the tools of the stacks.
fn needs_tools(words: List(String)) -> String {
  "emrys "
  <> string.join(words, " ")
  <> " needs the tools of the stacks: a developer runs it."
}

fn for_anybody(
  id: Id,
  files: Files,
  words: List(String),
) -> Result(Outcome, Nil) {
  case id, words {
    commands.Help, [] -> Ok(Answer(commands.list_text()))
    commands.Help, ["--json"] -> Ok(Answer(opencli.document(version)))
    commands.Help, ["--agent"] ->
      Ok(Answer(commands.agent_text() <> moved_folders(files)))
    commands.Help, words -> Ok(help(words))
    commands.Version, [] -> Ok(Answer(version_text()))
    commands.Init, [] -> Ok(init_outcome(files))
    commands.AgentsSync, [] ->
      Ok(case agents.run(files) {
        agents.Synced(text:) -> Answer(text)
        agents.Failed(text:) -> Report(text)
      })
    commands.SkillsInstall, [] -> Ok(install_outcome(files))
    commands.SkillsRemove, [] -> Ok(uninstall_outcome(files))
    commands.SkillsSync, words -> skills_sync_outcome(files, words)
    commands.Check, [] -> Ok(outcome(checks.all(files)))
    commands.Check, ["--changed"] -> Ok(outcome(checks.changed(files)))
    commands.MapCheck, [] -> Ok(outcome(checks.map(files)))
    commands.MapNext, [] -> Ok(map_next(files))
    commands.MapNext, [area] -> Ok(map_next_of_area(files, area))
    commands.MapList, [] -> Ok(map_render(files))
    commands.MapQueue, [feature, first, ..rest] ->
      Ok(case map_queue.run(files, feature, [first, ..rest]) {
        Ok(lines) -> Answer(report.text(lines))
        Error(lines) -> Report(report.text(lines))
      })
    commands.BranchPrune, [] ->
      Ok(case branch_prune.run(files) {
        Ok(lines) -> Answer(report.text(lines))
        Error(lines) -> Report(report.text(lines))
      })
    commands.Context, [name] -> Ok(context_lines(files, name))
    commands.ReportCycle, [] ->
      Ok(case cycle_report.run(files) {
        Ok(lines) -> Answer(report.text(lines))
        Error(lines) -> Report(report.text(lines))
      })
    commands.DiscoveryNew, [slug] -> Ok(discovery_new(files, slug))
    commands.DiscoveryList, [] ->
      Ok(Answer(discovery.lines(files) |> string.join("\n")))
    commands.FindingNew, [slug] -> Ok(finding_new(files, slug))
    commands.FindingList, [] ->
      Ok(Answer(finding.lines(files) |> string.join("\n")))
    commands.FoundationNew, [level] -> Ok(foundation_new(files, level))
    commands.FoundationList, [] ->
      Ok(Answer(report.text(foundation.list_lines(files))))
    commands.RecordNew, [level, name] -> Ok(record_new(files, level, name, ""))
    commands.RecordNew, ["feature", id, name] ->
      Ok(record_new(files, "feature", name, id))
    commands.RecordNew, ["area", id, name] ->
      Ok(record_new(files, "area", name, id))
    commands.RecordCheck, paths -> Ok(outcome(checks.records(files, paths)))
    commands.BriefNext, [name] -> Ok(brief_next(files, name))
    commands.BriefSync, [name] ->
      Ok(case brief_pending.run(files, name) {
        Ok(lines) -> Answer(report.text(lines))
        Error(lines) -> Report(report.text(lines))
      })
    commands.BriefAdvance, words -> brief_advance(files, words)
    commands.BriefClose, [name] -> Ok(brief_close(files, name))
    commands.BriefDrop, words -> brief_drop(files, words)
    commands.BriefNew, [name] -> Ok(brief_new(files, name, ""))
    commands.BriefNew, [name, feature] -> Ok(brief_new(files, name, feature))
    commands.BriefCheck, names ->
      Ok(
        outcome(list.append(
          checks.briefs(files, names),
          brief_pending.stale(files, names) |> list.map(checks.Line),
        )),
      )
    commands.FeatureVerify, [feature] -> Ok(feature_check(files, feature))
    commands.SpecList, [feature, "--pending"] ->
      Ok(feature_page(files, feature_pages.Pending, feature))
    commands.ReportTests, [] -> Ok(feature_report(files, None))
    commands.ReportTests, [feature] -> Ok(feature_report(files, Some(feature)))
    commands.SpecList, [feature] ->
      Ok(feature_page(files, feature_pages.Specs, feature))
    commands.SpecList, [feature, "--all"] ->
      Ok(feature_page(files, feature_pages.Full, feature))
    commands.Ready, [] ->
      Ok(case ready.lines(files) {
        Ok(lines) -> Answer(string.join(lines, "\n"))
        Error(lines) -> Report(string.join(lines, "\n"))
      })
    commands.Role, [] -> Ok(Answer(report.text(role.shown(files))))
    commands.Role, [word] ->
      case role.parse(word) {
        Ok(chosen) ->
          Ok(case role.set(files, chosen) {
            Ok(lines) -> Answer(report.text(lines))
            Error(lines) -> Report(report.text(lines))
          })
        Error(Nil) -> Error(Nil)
      }
    commands.SettingsMigrate, [] ->
      Ok(case settings_migrate.run(files) {
        Ok(lines) -> Answer(report.text(lines))
        Error(lines) -> Report(report.text(lines))
      })
    commands.SpecCheck, [] -> Ok(outcome(checks.specifications(files)))
    commands.SpecSearch, [word] if word != "" -> Ok(spec_search(files, word))
    commands.StackNew, [name, template] ->
      Ok(stack_new(files, name, template, None))
    commands.StackNew, [name, template, "--folder", folder]
    | commands.StackNew, ["--folder", folder, name, template]
    -> Ok(stack_new(files, name, template, Some(folder)))
    commands.StackInstall, [name] ->
      Ok(case stack_install.run(files, name) {
        Ok(lines) -> Answer(report.text(lines))
        Error(lines) -> Report(report.text(lines))
      })
    commands.BriefClose, _
    | commands.BriefNew, _
    | commands.BriefNext, _
    | commands.BriefSync, _
    | commands.Check, _
    | commands.Context, _
    | commands.ReportCycle, _
    | commands.DiscoveryList, _
    | commands.DiscoveryNew, _
    | commands.FeatureVerify, _
    | commands.ReportTests, _
    | commands.SpecList, _
    | commands.FindingList, _
    | commands.FindingNew, _
    | commands.FoundationList, _
    | commands.FoundationNew, _
    | commands.Init, _
    | commands.AgentsSync, _
    | commands.SkillsInstall, _
    | commands.MapCheck, _
    | commands.MapNext, _
    | commands.MapList, _
    | commands.MapQueue, _
    | commands.BranchPrune, _
    | commands.Ready, _
    | commands.RecordNew, _
    | commands.Role, _
    | commands.SettingsMigrate, _
    | commands.SpecCheck, _
    | commands.SpecSearch, _
    | commands.StackNew, _
    | commands.StackInstall, _
    | commands.SkillsRemove, _
    | commands.Version, _
    -> Error(Nil)
  }
}

pub fn exit_code(outcome: Outcome) -> Int {
  case outcome {
    Answer(_) -> 0
    Report(_) -> 1
    Refusal(_) -> 2
  }
}

/// An answer, or a report with the count of its faults.
fn outcome(printed: List(Printed)) -> Outcome {
  let text =
    list.map(printed, fn(line) {
      case line {
        Line(said:) -> report.render(said)
        Fault(text:) | FileFault(text:, ..) ->
          report.render(report.Failed(text))
      }
    })
    |> string.join("\n")
  case list.count(printed, checks.is_fault) {
    0 -> Answer(text)
    count ->
      Report(
        text
        <> "\n"
        <> int.to_string(count)
        <> " fault(s). Correct them and run the command again.",
      )
  }
}

fn map_next(files: Files) -> Outcome {
  use map <- with_map(files)
  map_next.lines(
    paths.read(files),
    map,
    checks.brief_texts(files),
    worktree_work.read(files),
    worktree_work.feature_of(files, _),
  )
}

fn map_next_of_area(files: Files, area: String) -> Outcome {
  case checks.the_map(files) {
    Error(fault) -> failed(fault)
    Ok(map) ->
      case
        map_next.lines_of_area(
          paths.read(files),
          map,
          checks.brief_texts(files),
          worktree_work.read(files),
          worktree_work.feature_of(files, _),
          area,
        )
      {
        Ok(lines) -> Answer(string.join(lines, "\n"))
        Error(fault) -> failed(fault)
      }
  }
}

fn map_render(files: Files) -> Outcome {
  use map <- with_map(files)
  map_render.lines(map, checks.brief_texts(files), checks.record_count(files, _))
}

/// A map that cannot be read gives its fault alone, with no count.
fn with_map(
  files: Files,
  lines: fn(feature_map.Map) -> List(String),
) -> Outcome {
  case checks.the_map(files) {
    Ok(map) -> Answer(lines(map) |> string.join("\n"))
    Error(fault) -> failed(fault)
  }
}

fn context_lines(files: Files, name: String) -> Outcome {
  case context.lines(files, name) {
    Ok(lines) -> Answer(string.join(lines, "\n"))
    Error(fault) -> failed(fault)
  }
}

fn feature_check(files: Files, feature: String) -> Outcome {
  case feature_check.lines(files, feature) {
    Ok(printed) -> outcome(printed)
    Error(fault) -> failed(fault)
  }
}

fn feature_page(
  files: Files,
  page: feature_pages.Page,
  feature: String,
) -> Outcome {
  case feature_pages.lines(files, page, feature) {
    Ok(lines) -> Answer(string.join(lines, "\n"))
    Error(lines) -> Report(string.join(lines, "\n"))
  }
}

fn feature_report(files: Files, feature: Option(String)) -> Outcome {
  case feature_report.lines(files, feature) {
    Ok(lines) -> Answer(report.text(lines))
    Error(lines) -> Report(report.text(lines))
  }
}

fn spec_search(files: Files, word: String) -> Outcome {
  case checks.specification_paths(files) {
    [] ->
      failed(
        "No specification files in "
        <> string.join(checks.specification_folders(files), " or ")
        <> ".",
      )
    paths ->
      Answer(
        list.flat_map(paths, fn(path) {
          files.read(path)
          |> result.unwrap("")
          |> specification.search(path, _, word)
        })
        |> string.join("\n"),
      )
  }
}

fn finding_new(files: Files, slug: String) -> Outcome {
  create(files, finding.new(files, slug), [
    "Write what happened, what you expected, and the change that you propose.",
  ])
}

fn discovery_new(files: Files, slug: String) -> Outcome {
  create(files, discovery.new(files, slug), [
    "Write the request in the words of the person who asked. Then: the skill emrys-discover.",
  ])
}

fn foundation_new(files: Files, level: String) -> Outcome {
  case foundation.new(files, level) {
    foundation.NotALevel(text) -> Refusal(text)
    foundation.New(new) ->
      create(files, new, [
        "Give each item an ending, or delete an item that this project does not have.",
      ])
  }
}

fn brief_next(files: Files, name: String) -> Outcome {
  let path = checks.brief_path(files, name)
  case brief.read(files, path) {
    Error(Nil) ->
      // The worktrees come first: they need no fetch.
      case
        worktree_work.of(worktree_work.read(files), brief.name_of(path))
        |> result.try(brief_next.in_worktree(files, path, _))
        |> result.lazy_or(fn() { brief_next.elsewhere(files, path) })
      {
        Ok(lines) -> Answer(string.join(lines, "\n"))
        Error(Nil) ->
          failed("Use: emrys brief next <name>. " <> path <> " does not exist.")
      }
    Ok(found) ->
      // The queue of the feature is in the map.
      case
        feature_map.read(files)
        |> result.map_error(fn(fault) { [report.render(report.Failed(fault))] })
        |> result.try(fn(_) { brief_next.lines(files, found) })
      {
        Ok(lines) ->
          Answer(string.join(
            list.append(
              lines,
              brief_next.folder(worktree_work.read(files), found),
            ),
            "\n",
          ))
        Error(lines) -> Report(string.join(lines, "\n"))
      }
  }
}

fn brief_advance(files: Files, words: List(String)) -> Result(Outcome, Nil) {
  case brief_advance.asked(words) {
    brief_advance.NotAsked -> Error(Nil)
    brief_advance.NoPerson(name) -> Ok(Refusal(brief_advance.no_person(name)))
    brief_advance.Asked(name, by, mode) ->
      Ok(
        case
          case mode {
            brief_advance.FastForward ->
              brief_advance.fast_forward(files, name, by)
            brief_advance.OneStatus -> brief_advance.advance(files, name, by)
          }
        {
          Ok(lines) -> Answer(report.text(lines))
          Error(lines) -> Report(report.text(lines))
        },
      )
  }
}

fn brief_drop(files: Files, words: List(String)) -> Result(Outcome, Nil) {
  case brief_drop.asked(words) {
    brief_drop.NotAsked -> Error(Nil)
    brief_drop.NoPerson(name) -> Ok(Refusal(brief_drop.no_person(name)))
    brief_drop.NoReason(name) -> Ok(Refusal(brief_drop.no_reason(name)))
    brief_drop.Asked(name:, by:, reason:) ->
      Ok(case brief_drop.drop(files, name, by, reason) {
        Ok(lines) -> Answer(report.text(lines))
        Error(lines) -> Report(report.text(lines))
      })
  }
}

fn brief_close(files: Files, name: String) -> Outcome {
  case brief_close.close(files, name) {
    Ok(lines) -> Answer(report.text(lines))
    Error(lines) -> Report(report.text(lines))
  }
}

fn brief_new(files: Files, name: String, feature: String) -> Outcome {
  let created =
    create(files, new_brief.new(files, name, feature), [
      "Next: the Product Owner writes Part 1 with the skill emrys-brief.",
    ])
  // A feature that does not start now gets one more line.
  case created, new_brief.horizon_note(files, feature) {
    Answer(text), Some(note) ->
      Answer(text <> "\n" <> report.render(report.Noted(note)))
    _, _ -> created
  }
}

fn record_new(
  files: Files,
  level: String,
  slug: String,
  feature: String,
) -> Outcome {
  case new_record.level_refusal(files, level) {
    Error(refusal) -> Refusal(refusal)
    Ok(Nil) -> record_new_of_a_level(files, level, slug, feature)
  }
}

fn record_new_of_a_level(
  files: Files,
  level: String,
  slug: String,
  feature: String,
) -> Outcome {
  create(files, new_record.new(files, level, slug, feature), [
    "Write one decision or one non-goal, and its reason. Do not describe behavior.",
  ])
}

/// Write a new file, and tell the person what to do with it.
fn create(
  files: Files,
  new: Result(#(String, String), String),
  notes: List(String),
) -> Outcome {
  case new {
    Error(fault) -> failed(fault)
    Ok(#(path, text)) ->
      case files.write(path, text) {
        Error(Nil) -> failed(path <> " could not be written.")
        Ok(Nil) ->
          Answer(
            [
              report.render(report.Done("created " <> path)),
              ..list.map(notes, fn(note) { "      " <> note })
            ]
            |> string.join("\n"),
          )
      }
  }
}

fn stack_new(
  files: Files,
  name: String,
  template: String,
  folder: Option(String),
) -> Outcome {
  case stack_add.run(files, name, template, folder) {
    stack_add.Added(lines) -> Answer(report.text(lines))
    stack_add.NotAdded(lines) -> Report(report.text(lines))
    stack_add.Refused(text) -> Refusal(text)
  }
}
