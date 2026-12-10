import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/commands
import gleam/string
import support/files.{files, no_files}
import support/outcome.{be_a_refusal, be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The commands of emrys",
    feature("usage", [
      it("gives the list of commands when there is no command", fn() {
        cli.run([], no_files())
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> contain_string("emrys help")
        |> contain_string("emrys version")
        |> or_fail_with("the answer should name each command")
      }),
      it("gives the same list for the help command", fn() {
        cli.run(["help"], no_files())
        |> should
        |> be_equal(cli.run([], no_files()))
        |> or_fail_with("help should answer the same as no command")
      }),
      it(
        "gives \"emrys feature specs <feature> [--all]\" in the list of commands, with \"With --all, also its tests and recorded cases.\"",
        fn() {
          cli.run(["help"], no_files())
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "  emrys feature specs <feature> [--all]\n                                  Print all specifications of a feature. With --all,\n                                  also its tests and recorded cases.\n",
          )
          |> or_fail_with("the list should give --all")
        },
      ),
      it("gives the version for the version command", fn() {
        cli.run(["version"], no_files())
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal("emrys 0.6.0")
        |> or_fail_with("the answer should be the name and the version")
      }),
      it("refuses a word that is not a command, with exit code 2", fn() {
        cli.run(["advnce"], no_files())
        |> should
        |> have_exit_code(2)
        |> be_a_refusal()
        |> contain_string("advnce")
        |> or_fail_with("the refusal should repeat the word")
      }),
      it("names the help command in a refusal", fn() {
        cli.run(["advnce"], no_files())
        |> should
        |> be_a_refusal()
        |> contain_string("emrys help")
        |> or_fail_with("the refusal should name the correction")
      }),
      it(
        "emrys help --json says that the document follows a draft: info.description is \"This document follows OpenCLI 0.1, a draft: the specification of spectreconsole/open-cli at commit 2118553. It can change before version 1.\", and the root command has the metadata opencliDraft, true",
        fn() {
          cli.run(["help", "--json"], no_files())
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "\"description\":\"This document follows OpenCLI 0.1, a draft: the specification of spectreconsole/open-cli at commit 2118553. It can change before version 1.\"",
          )
          |> contain_string(
            "\"metadata\":[{\"name\":\"opencliDraft\",\"value\":true}]",
          )
          |> or_fail_with("the document should say that it follows a draft")
        },
      ),
      it(
        "emrys --advance refuses with exit code 2 and names no command: a word that starts with - is never taken for a mistyped command",
        fn() {
          cli.run(["--advance"], no_files())
          |> should
          |> have_exit_code(2)
          |> be_a_refusal()
          |> be_equal(
            "\"--advance\" is not a command of emrys. Run \"emrys help\" to see the commands.",
          )
          |> or_fail_with("a word that starts with - should name no command")
        },
      ),
      it(
        "emrys chk refuses with exit code 2 and names no command: the nearest command is at most 2 changes away, and at most one change for each 3 letters of the word",
        fn() {
          cli.run(["chk"], no_files())
          |> should
          |> have_exit_code(2)
          |> be_a_refusal()
          |> be_equal(
            "\"chk\" is not a command of emrys. Run \"emrys help\" to see the commands.",
          )
          |> or_fail_with("chk is 2 changes from check, with 3 letters")
        },
      ),
      it(
        "emrys --help gives the same list of commands as emrys help, with exit code 0",
        fn() {
          cli.run(["--help"], no_files())
          |> should
          |> be_equal(cli.run(["help"], no_files()))
          |> or_fail_with("--help should answer the list")
        },
      ),
      it(
        "emrys -h gives the same list of commands as emrys help, with exit code 0",
        fn() {
          cli.run(["-h"], no_files())
          |> should
          |> be_equal(cli.run(["help"], no_files()))
          |> or_fail_with("-h should answer the list")
        },
      ),
      it(
        "emrys brief --help gives the help of the group brief: its six commands advance, check, close, new, next and status, each with its form and its description, with exit code 0",
        fn() {
          cli.run(["brief", "--help"], no_files())
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "  emrys brief advance <name> --by <person> [--fast-forward]\n                                  Do the bookkeeping of a decision: status, commit, branch.",
          )
          |> contain_string(
            "  emrys brief check [name ...]    Check some briefs, or all briefs.",
          )
          |> contain_string(
            "  emrys brief close <name>        Check the endings of a brief, and delete it.",
          )
          |> contain_string(
            "  emrys brief new <name> [feature]\n                                  Create a brief from the template.",
          )
          |> contain_string(
            "  emrys brief next <name>         Print the next step for a brief.",
          )
          |> contain_string(
            "  emrys brief status <name> <status>\n                                  Change the status of a brief to the next one.",
          )
          |> or_fail_with("the help should give the six commands of brief")
        },
      ),
      it(
        "emrys brief advance --help gives the help of that command, with exit code 0, and advances nothing: the form \"emrys brief advance <name> --by <person> [--fast-forward]\", its description, what <name> and <person> are, and the example: emrys brief advance help-for-agents --by \"Sir Approvesalot\"",
        fn() {
          cli.run(["brief", "advance", "--help"], no_files())
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "emrys brief advance <name> --by <person> [--fast-forward]\n",
          )
          |> contain_string(
            "Do the bookkeeping of a decision: status, commit, branch.",
          )
          |> contain_string(
            "  <name>          The name of the brief: docs/briefs/<name>.md.",
          )
          |> contain_string(
            "  --by <person>   The person who made the decision.",
          )
          |> contain_string(
            "  emrys brief advance help-for-agents --by \"Sir Approvesalot\"",
          )
          |> or_fail_with(
            "the help should give the form, the words and the example",
          )
        },
      ),
      it(
        "emrys help brief gives the same help as emrys brief --help, with exit code 0",
        fn() {
          cli.run(["help", "brief"], no_files())
          |> should
          |> be_equal(cli.run(["brief", "--help"], no_files()))
          |> or_fail_with("help brief should answer the help of brief")
        },
      ),
      it(
        "emrys help record new gives the help of that command, with exit code 0: the form \"emrys record new <level> <slug> [id]\", <level> is one of product, engine, client, area, feature, [id] is the id of the feature or of the area, given only with the level feature or area, and the example \"emrys record new engine one-table-of-commands\"",
        fn() {
          cli.run(["help", "record", "new"], no_files())
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string("emrys record new <level> <slug> [id]\n")
          |> contain_string(
            "  <level>  The level of the record. One of: product, engine, client, area, feature.",
          )
          |> contain_string(
            "  [id]     The id of the feature or of the area. Only with the level feature or area.",
          )
          |> contain_string("  emrys record new engine one-table-of-commands")
          |> or_fail_with("the help should give the levels and the example")
        },
      ),
      it(
        "emrys brief, with no other word, gives the same help as emrys brief --help, with exit code 0",
        fn() {
          cli.run(["brief"], no_files())
          |> should
          |> be_equal(cli.run(["brief", "--help"], no_files()))
          |> or_fail_with("brief alone should answer the help of brief")
        },
      ),
      it(
        "emrys help nothing refuses with exit code 2: \"nothing\" is not a command of emrys. Run \"emrys help\" to see the commands.",
        fn() {
          cli.run(["help", "nothing"], no_files())
          |> should
          |> have_exit_code(2)
          |> be_a_refusal()
          |> be_equal(
            "\"nothing\" is not a command of emrys. Run \"emrys help\" to see the commands.",
          )
          |> or_fail_with("help nothing should be refused")
        },
      ),
      it(
        "emrys --version gives \"emrys 0.6.0\", with exit code 0, the same as emrys version",
        fn() {
          cli.run(["--version"], no_files())
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("emrys 0.6.0")
          |> or_fail_with("--version should answer the version")
        },
      ),
      it(
        "emrys advnce refuses with exit code 2 and names the nearest command, also when it is not a first word: \"advnce\" is not a command of emrys. Did you mean \"emrys brief advance\"? Run \"emrys help\" to see the commands.",
        fn() {
          cli.run(["advnce"], no_files())
          |> should
          |> have_exit_code(2)
          |> be_a_refusal()
          |> be_equal(
            "\"advnce\" is not a command of emrys. Did you mean \"emrys brief advance\"? Run \"emrys help\" to see the commands.",
          )
          |> or_fail_with("the refusal should name brief advance")
        },
      ),
      it(
        "emrys brief advnce refuses with exit code 2: \"brief advnce\" is not a command of emrys. Did you mean \"emrys brief advance\"? Run \"emrys help brief\" to see the commands of brief.",
        fn() {
          cli.run(["brief", "advnce"], no_files())
          |> should
          |> have_exit_code(2)
          |> be_a_refusal()
          |> be_equal(
            "\"brief advnce\" is not a command of emrys. Did you mean \"emrys brief advance\"? Run \"emrys help brief\" to see the commands of brief.",
          )
          |> or_fail_with(
            "the refusal should name brief advance and the help of brief",
          )
        },
      ),
      it(
        "emrys spec search --help gives the help of spec search, with exit code 0: --help and -h are reserved in each command, and are never a word to search",
        fn() {
          cli.run(["spec", "search", "--help"], no_files())
          |> should
          |> be_equal(cli.run(["help", "spec", "search"], no_files()))
          |> or_fail_with("--help should give the help of spec search")
        },
      ),
      it(
        "emrys help --json gives one JSON document, with exit code 0: opencli is the version of the draft that it follows, info has the title emrys and the version 0.6.0, a root command emrys has subcommands that follow the groups, acceptedValues give the level of record new and the status of brief status, the options are --by, which brief advance requires, --fast-forward, --all and --changed, and exitCodes give 0, 1 and 2, each with its meaning",
        fn() {
          cli.run(["help", "--json"], no_files())
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string("\"opencli\":\"0.1\"")
          |> contain_string("\"info\":{\"title\":\"emrys\",")
          |> contain_string("\"version\":\"0.6.0\"")
          |> contain_string(
            "{\"name\":\"brief\",\"description\":\"Start and follow a brief.\",\"commands\":[{\"name\":\"advance\"",
          )
          |> contain_string(
            "\"acceptedValues\":[\"product\",\"engine\",\"client\",\"area\",\"feature\"]",
          )
          |> contain_string(
            "\"acceptedValues\":[\"proposed\",\"accepted\",\"specified\"]",
          )
          |> contain_string("{\"name\":\"--by\",\"required\":true,")
          |> contain_string("{\"name\":\"--fast-forward\",\"required\":false,")
          |> contain_string("{\"name\":\"--all\",\"required\":false,")
          |> contain_string("{\"name\":\"--changed\",\"required\":false,")
          |> contain_string(
            "\"exitCodes\":[{\"code\":0,\"description\":\"The answer.\"},{\"code\":1,\"description\":\"A report with faults.\"},{\"code\":2,\"description\":\"A refusal: the command or its form is wrong.\"}]",
          )
          |> or_fail_with("the document should give each field")
        },
      ),
      it(
        "emrys help gives the list of commands, then a section \"Exit codes\": 0, the answer; 1, a report with faults; 2, a refusal, when the command or its form is wrong; with exit code 0",
        fn() {
          cli.run(["help"], no_files())
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "  emrys version                   Print the version.\n\nExit codes:\n  0  The answer.\n  1  A report with faults.\n  2  A refusal: the command or its form is wrong.\n",
          )
          |> or_fail_with("the list should end with the exit codes")
        },
      ),
      it(
        "emrys help map next gives the form \"emrys map next [area]\", and [area] is the id of an area of the map, with exit code 0",
        fn() {
          cli.run(["help", "map", "next"], no_files())
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string("emrys map next [area]\n")
          |> contain_string(
            "  [area]  The id of an area of the map. Only its work.",
          )
          |> or_fail_with("the help should give the area")
        },
      ),
      it(
        "emrys map next --json refuses with exit code 2, and reads no area: \"--json\" is not an option of \"emrys map next\". It has no options. Run \"emrys help map next\" to see its form.",
        fn() {
          cli.run(["map", "next", "--json"], no_files())
          |> should
          |> have_exit_code(2)
          |> be_a_refusal()
          |> be_equal(
            "\"--json\" is not an option of \"emrys map next\". It has no options. Run \"emrys help map next\" to see its form.",
          )
          |> or_fail_with("--json should not be read as an area")
        },
      ),
      it(
        "emrys feature specs usage --json refuses with exit code 2, and names the options of the command: \"--json\" is not an option of \"emrys feature specs\". Its options: --all. Run \"emrys help feature specs\" to see its form.",
        fn() {
          cli.run(["feature", "specs", "usage", "--json"], no_files())
          |> should
          |> have_exit_code(2)
          |> be_a_refusal()
          |> be_equal(
            "\"--json\" is not an option of \"emrys feature specs\". Its options: --all. Run \"emrys help feature specs\" to see its form.",
          )
          |> or_fail_with("the refusal should name --all")
        },
      ),
      it(
        "emrys map render --json refuses with exit code 2, as an option and not as a command: \"--json\" is not an option of \"emrys map render\". It has no options. Run \"emrys help map render\" to see its form.",
        fn() {
          cli.run(["map", "render", "--json"], no_files())
          |> should
          |> have_exit_code(2)
          |> be_a_refusal()
          |> be_equal(
            "\"--json\" is not an option of \"emrys map render\". It has no options. Run \"emrys help map render\" to see its form.",
          )
          |> or_fail_with("--json should be refused as an option")
        },
      ),
      it(
        "emrys spec search --by is not refused: it searches the specification files for the word \"--by\", because the word of a search is free text",
        fn() {
          cli.run(
            ["spec", "search", "--by"],
            files([
              #("specs/test/core/a_test.gleam", "advance needs --by\n"),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("specs/test/core/a_test.gleam:1:advance needs --by")
          |> or_fail_with("--by should be the word of the search")
        },
      ),
      it(
        "emrys help --agent gives the text for an agent, with exit code 0, in this order: the title \"emrys: instructions for an agent\"; \"Agents type, people approve. Type the decision of a person only on their explicit word, and name them with --by.\"; \"Do not guess a command or an option. Each command is in the list below, and \"emrys help <command>\" gives its form.\"; the four commands to start with, emrys ready, emrys map next, emrys brief next <name> and emrys context <name>, each with its description; the list of commands and the exit codes of emrys help; \"Only \"emrys help --json\" answers in JSON. Each other command answers in text.\"; \"When a command or a skill does not work, run \"emrys finding new <slug>\".\"",
        fn() {
          let assert [_, list] =
            string.split(commands.list_text(), commands.title <> "\n\n")
          let assert [commands_and_codes, _] =
            string.split(list, "\n\nRun \"emrys help <command>\"")
          cli.run(["help", "--agent"], no_files())
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "emrys: instructions for an agent\n\nAgents type, people approve. Type the decision of a person only on their explicit word, and name them with --by.\nDo not guess a command or an option. Each command is in the list below, and \"emrys help <command>\" gives its form.\n\nStart with these commands:\n  emrys ready                     Check the conditions of the repository.\n  emrys map next [area]           Print which work can start now.\n  emrys brief next <name>         Print the next step for a brief.\n  emrys context <name>            Print the files to read for a brief or a feature.\n\nEach command:\n"
            <> commands_and_codes
            <> "\n\nOnly \"emrys help --json\" answers in JSON. Each other command answers in text.\nWhen a command or a skill does not work, run \"emrys finding new <slug>\".",
          )
          |> or_fail_with("the text should give each part, in this order")
        },
      ),
    ]),
  )
}
