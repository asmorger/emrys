import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Refusal}
import emrys/commands
import gleam/list
import support/files.{files}

pub fn tests() {
  describe("commands", [
    it("each id is one command of the table", fn() {
      commands.all()
      |> list.map(fn(command) { command.id })
      |> list.unique
      |> list.length
      |> should
      |> be_equal(list.length(commands.all()))
      |> or_fail_with("each id is one command of the table")
    }),
    it("no two commands have the same words", fn() {
      commands.all()
      |> list.map(fn(command) { command.words })
      |> list.unique
      |> list.length
      |> should
      |> be_equal(list.length(commands.all()))
      |> or_fail_with("no two commands have the same words")
    }),
    it("each first word of two words is a group", fn() {
      commands.all()
      |> list.filter_map(fn(command) {
        case command.words {
          [first, _] -> Ok(first)
          _ -> Error(Nil)
        }
      })
      |> list.unique
      |> list.all(fn(word) { commands.group([word]) != Error(Nil) })
      |> should
      |> be_equal(True)
      |> or_fail_with("each first word of two words is a group")
    }),
    it("the forms of a refusal are the forms before the table", fn() {
      [
        commands.BriefAdvance,
        commands.BriefClose,
        commands.BriefNew,
        commands.BriefNext,
        commands.BriefPending,
        commands.BriefStatus,
        commands.Context,
        commands.DiscoveryNew,
        commands.FeatureCheck,
        commands.FeaturePending,
        commands.FeatureReport,
        commands.FeatureSpecs,
        commands.FindingNew,
        commands.FoundationNew,
        commands.Init,
        commands.Ready,
        commands.RecordNew,
        commands.Role,
        commands.SpecSearch,
      ]
      |> list.map(commands.use_form)
      |> should
      |> be_equal([
        "Use: emrys brief advance <name> --by <person> [--fast-forward]",
        "Use: emrys brief close <name>",
        "Use: emrys brief new <name> [feature]",
        "Use: emrys brief next <name>",
        "Use: emrys brief pending <name>",
        "Use: emrys brief status <name> <proposed|accepted|specified>",
        "Use: emrys context <brief name or feature id>",
        "Use: emrys discovery new <slug>",
        "Use: emrys feature check <feature>",
        "Use: emrys feature pending <feature>",
        "Use: emrys feature report [feature]",
        "Use: emrys feature specs <feature> [--all]",
        "Use: emrys finding new <slug>",
        "Use: emrys foundation new <level>",
        "Use: emrys init",
        "Use: emrys ready",
        "Use: emrys record new <product|engine|client|area|feature> <slug> [id]",
        "Use: emrys role [product-owner|developer]",
        "Use: emrys spec search <word>",
      ])
      |> or_fail_with("the forms of a refusal are the forms before the table")
    }),
    it("the commands that show their form are the ones above", fn() {
      commands.all()
      |> list.filter(fn(command) { command.wrong_form == commands.ShowForm })
      |> list.length
      |> should
      |> be_equal(19)
      |> or_fail_with("the commands that show their form are the ones above")
    }),
    it("a wrong form of brief new shows its form", fn() {
      cli.run(["brief", "new"], files([]))
      |> should
      |> be_equal(Refusal("Use: emrys brief new <name> [feature]"))
      |> or_fail_with("a wrong form of brief new shows its form")
    }),
    it("a wrong form of map check names no form", fn() {
      cli.run(["map", "check", "x"], files([]))
      |> should
      |> be_equal(Refusal(
        "\"map check x\" is not a command of emrys. Run \"emrys help\" to see the commands.",
      ))
      |> or_fail_with("a wrong form of map check names no form")
    }),
    it("the list has each form, its description, and the exit codes", fn() {
      cli.run(["help"], files([]))
      |> should
      |> be_equal(Answer(
        "emrys: commands for a process where agents type and people approve

  emrys brief advance <name> --by <person> [--fast-forward]
                                  Do the bookkeeping of a decision: status, commit, branch.
  emrys brief check [name ...]    Check some briefs, or all briefs.
  emrys brief close <name>        Check the endings of a brief, and delete it.
  emrys brief new <name> [feature]
                                  Create a brief from the template.
  emrys brief next <name>         Print the next step for a brief.
  emrys brief pending <name>      Write the pending specifications of the feature into
                                  the brief, for a Product Owner. A developer runs it.
  emrys brief status <name> <status>
                                  Change the status of a brief to the next one.
  emrys check [--changed]         Run all checks. With --changed, a fault in a file
                                  that is not changed is a warning.
  emrys context <name>            Print the files to read for a brief or a feature.
  emrys cycle report              Write the report of the cycle since the last report.
  emrys discovery list            Print the discovery notes and their state.
  emrys discovery new <slug>      Create a discovery note from the template.
  emrys feature check <feature>   Compare the results of a feature with the map.
  emrys feature pending <feature>
                                  Print the specifications with no code.
  emrys feature report [feature]  Make the report of each test tool, and print where it is.
                                  With no feature, the report of the whole run.
  emrys feature specs <feature> [--all]
                                  Print all specifications of a feature. With --all,
                                  also its tests and recorded cases.
  emrys finding list              Print the findings and their status.
  emrys finding new <slug>        Create a finding from the template.
  emrys foundation list           Print each item of the foundation checklists, with its ending.
  emrys foundation new <level>    Create the foundation checklist of a level from its template.
  emrys help [command ...] [--json] [--agent]
                                  List the commands, or the help of one command.
                                  With --json, the commands as an OpenCLI document.
                                  With --agent, the instructions for an agent.
  emrys init                      Write the starting files of a root of emrys in the
                                  current folder: the map, the templates, the settings
                                  and AGENTS.md.
  emrys install                   Write the skills of emrys for your agent. It asks
                                  where, and which folder structure.
  emrys map check                 Check the Feature Map.
  emrys map next [area]           Print which work can start now.
  emrys map render                Print the map as a table.
  emrys ready                     Check the conditions of the repository.
  emrys record check [file ...]   Check some records, or all records.
  emrys record new <level> <slug> [id]
                                  Create a record from the template.
  emrys role [product-owner|developer]
                                  Print or set your role on this computer: developer,
                                  or product-owner, which needs no tool of a stack.
  emrys spec check                Check the feature id of each specification file.
  emrys spec search <word>        Search the specification files, case ignored.
  emrys uninstall                 Remove the skills of emrys. It asks where, and which
                                  folder structure. emrys itself stays installed.
  emrys version                   Print the version.

Exit codes:
  0  The answer.
  1  A report with faults.
  2  A refusal: the command or its form is wrong.

Run \"emrys help <command>\" for the help of one command.",
      ))
      |> or_fail_with(
        "the list has each form, its description, and the exit codes",
      )
    }),
    it(
      "--help after words that are not a command gives the help of their group",
      fn() {
        cli.run(["brief", "x", "--help"], files([]))
        |> should
        |> be_equal(cli.run(["help", "brief"], files([])))
        |> or_fail_with("brief x --help gives the help of brief")
      },
    ),
    it("--help after words that name nothing gives the list", fn() {
      cli.run(["nothing", "--help"], files([]))
      |> should
      |> be_equal(cli.run(["help"], files([])))
      |> or_fail_with("nothing --help gives the list")
    }),
    it("-h before the words gives the list", fn() {
      cli.run(["-h", "brief"], files([]))
      |> should
      |> be_equal(cli.run(["help"], files([])))
      |> or_fail_with("-h brief gives the list")
    }),
    it("--help after a value gives the help of the command", fn() {
      cli.run(["brief", "advance", "x", "--by", "--help"], files([]))
      |> should
      |> be_equal(cli.run(["help", "brief", "advance"], files([])))
      |> or_fail_with("--help is never the person")
    }),
    it("help --help gives the help of help", fn() {
      cli.run(["help", "--help"], files([]))
      |> should
      |> be_equal(Answer(commands.command_text(commands.find(commands.Help))))
      |> or_fail_with("help --help gives the help of help")
    }),
    it("--json with the words of a command is refused", fn() {
      cli.run(["help", "brief", "--json"], files([]))
      |> should
      |> be_equal(Refusal(
        "\"brief --json\" is not a command of emrys. Run \"emrys help brief\" to see the commands of brief.",
      ))
      |> or_fail_with("--json is only for the list")
    }),
    it("--version with more words is refused", fn() {
      cli.run(["--version", "x"], files([]))
      |> should
      |> be_equal(Refusal(
        "\"--version x\" is not a command of emrys. Run \"emrys help\" to see the commands.",
      ))
      |> or_fail_with("--version x is refused")
    }),
    it("a typo names the shorter of two commands at the same distance", fn() {
      cli.run(["chek"], files([]))
      |> should
      |> be_equal(Refusal(
        "\"chek\" is not a command of emrys. Did you mean \"emrys check\"? Run \"emrys help\" to see the commands.",
      ))
      |> or_fail_with("chek names emrys check, not emrys brief check")
    }),
    it("a typo in a group names only a command of that group", fn() {
      cli.run(["map", "chek"], files([]))
      |> should
      |> be_equal(Refusal(
        "\"map chek\" is not a command of emrys. Did you mean \"emrys map check\"? Run \"emrys help map\" to see the commands of map.",
      ))
      |> or_fail_with("map chek names map check")
    }),
    it("the distance of two words", fn() {
      [
        #("advnce", "advance"),
        #("kitten", "sitting"),
        #("", "abc"),
        #("abc", ""),
        #("same", "same"),
        #("ab", "ba"),
      ]
      |> list.map(fn(pair) { commands.distance(pair.0, pair.1) })
      |> should
      |> be_equal([1, 3, 3, 3, 0, 2])
      |> or_fail_with("the distance of two words")
    }),
  ])
}
