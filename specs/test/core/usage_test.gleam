import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Refusal, Report}
import emrys/commands
import emrys/files.{Files}
import gleam/list
import gleam/result
import gleam/string
import support/files.{files, files_to_write, no_files} as _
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
        "gives \"emrys spec list <feature> [--all] [--pending]\" in the list of commands, with \"With --all, also its tests and recorded cases. With --pending, only the specifications with no code.\"",
        fn() {
          cli.run(["help"], no_files())
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "  emrys spec list <feature> [--all] [--pending]\n                                  Print all specifications of a feature. With --all,\n                                  also its tests and recorded cases. With --pending,\n                                  only the specifications with no code.\n",
          )
          |> or_fail_with("the list should give --all and --pending")
        },
      ),
      it("gives the version for the version command", fn() {
        cli.run(["version"], no_files())
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal("emrys 0.12.1")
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
        "emrys brief --help gives the help of the group brief: its seven commands advance, check, close, drop, new, next and sync, each with its form and its description, with exit code 0",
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
            "  emrys brief drop <name> --by <person> --reason <text>\n                                  Delete a brief in its planning: the decision that\n                                  the change does not continue.",
          )
          |> contain_string(
            "  emrys brief new <name> [feature]\n                                  Create a brief from the template.",
          )
          |> contain_string(
            "  emrys brief next <name>         Print the next step for a brief.",
          )
          |> contain_string(
            "  emrys brief sync <name>         Write the pending specifications of the feature into\n                                  the brief, for a Product Owner. A developer runs it.",
          )
          |> or_fail_with("the help should give the seven commands of brief")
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
        "emrys help record new gives the help of that command, with exit code 0: the form \"emrys record new <level> [id] <name>\", <level> is one of product, engine, client, area, feature, [id] is the id of the feature or of the area, given only with the level feature or area, and the example \"emrys record new engine one-table-of-commands\"",
        fn() {
          cli.run(["help", "record", "new"], no_files())
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string("emrys record new <level> [id] <name>\n")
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
        "emrys --version gives \"emrys 0.12.1\", with exit code 0, the same as emrys version",
        fn() {
          cli.run(["--version"], no_files())
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("emrys 0.12.1")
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
        "emrys help --json gives one JSON document, with exit code 0: opencli is the version of the draft that it follows, info has the title emrys and the version 0.12.1, a root command emrys has subcommands that follow the groups, acceptedValues give the level of record new, the options are --by, which brief advance requires, --reason, which brief drop requires, --fast-forward, --all, --pending and --changed, and exitCodes give 0, 1 and 2, each with its meaning",
        fn() {
          cli.run(["help", "--json"], no_files())
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string("\"opencli\":\"0.1\"")
          |> contain_string("\"info\":{\"title\":\"emrys\",")
          |> contain_string("\"version\":\"0.12.1\"")
          |> contain_string(
            "{\"name\":\"brief\",\"description\":\"Start and follow a brief.\",\"commands\":[{\"name\":\"advance\"",
          )
          |> contain_string(
            "\"acceptedValues\":[\"product\",\"engine\",\"client\",\"area\",\"feature\"]",
          )
          |> contain_string("{\"name\":\"--by\",\"required\":true,")
          |> contain_string("{\"name\":\"--reason\",\"required\":true,")
          |> contain_string("{\"name\":\"--fast-forward\",\"required\":false,")
          |> contain_string("{\"name\":\"--all\",\"required\":false,")
          |> contain_string("{\"name\":\"--pending\",\"required\":false,")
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
        "emrys spec list usage --json refuses with exit code 2, and names the options of the command: \"--json\" is not an option of \"emrys spec list\". Its options: --all, --pending. Run \"emrys help spec list\" to see its form.",
        fn() {
          cli.run(["spec", "list", "usage", "--json"], no_files())
          |> should
          |> have_exit_code(2)
          |> be_a_refusal()
          |> be_equal(
            "\"--json\" is not an option of \"emrys spec list\". Its options: --all, --pending. Run \"emrys help spec list\" to see its form.",
          )
          |> or_fail_with("the refusal should name --all")
        },
      ),
      it(
        "emrys map list --json refuses with exit code 2, as an option and not as a command: \"--json\" is not an option of \"emrys map list\". It has no options. Run \"emrys help map list\" to see its form.",
        fn() {
          cli.run(["map", "list", "--json"], no_files())
          |> should
          |> have_exit_code(2)
          |> be_a_refusal()
          |> be_equal(
            "\"--json\" is not an option of \"emrys map list\". It has no options. Run \"emrys help map list\" to see its form.",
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
        "emrys help --agent gives the text for an agent, with exit code 0, in this order: the title \"emrys: instructions for an agent\"; \"Agents type, people approve. Type the decision of a person only on their explicit word, and name them with --by.\"; \"Do not guess a command or an option. Each command is in the list below, and \"emrys help <command>\" gives its form.\"; the four commands to start with, emrys ready, emrys map next, emrys brief next <name> and emrys context <name>, each with its description; the list of commands and the exit codes of emrys help; \"Only \"emrys help --json\" answers in JSON. Each other command answers in text.\"; \"When a command or a skill does not work, run \"emrys finding new <name>\".\"",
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
            "emrys: instructions for an agent\n\nAgents type, people approve. Type the decision of a person only on their explicit word, and name them with --by.\nDo not guess a command or an option. Each command is in the list below, and \"emrys help <command>\" gives its form.\n\nStart with these commands:\n  emrys ready                     Check that the foundation is in place: the\n                                  specifications, the adapters, the stack records, and\n                                  the gate.\n  emrys map next [area]           Print which work can start now.\n  emrys brief next <name>         Print the next step for a brief.\n  emrys context <name>            Print the files to read for a brief or a feature.\n\nEach command:\n"
            <> commands_and_codes
            <> "\n\nOnly \"emrys help --json\" answers in JSON. Each other command answers in text.\nWhen a command or a skill does not work, run \"emrys finding new <name>\".",
          )
          |> or_fail_with("the text should give each part, in this order")
        },
      ),
      it(
        "emrys spec list usage prints the specifications of the feature usage, and with --all also its tests and recorded cases; emrys feature specs usage refuses with exit code 2: \"emrys feature specs\" has a new name: \"emrys spec list\". Run \"emrys help spec list\" to see its form.",
        fn() {
          #([cli.run(["feature", "specs", "usage"], no_files())], [
            name_of(["spec", "list", "usage", "--all"]),
          ])
          |> should
          |> be_equal(
            #(
              [
                Refusal(
                  "\"emrys feature specs\" has a new name: \"emrys spec list\". Run \"emrys help spec list\" to see its form.",
                ),
              ],
              [Ok(commands.SpecList)],
            ),
          )
          |> or_fail_with(
            "the former name should refuse with the new name, and the new words should name the command",
          )
        },
      ),
      it(
        "emrys spec list usage --pending prints the specifications with no code; emrys feature pending usage refuses with exit code 2: \"emrys feature pending\" has a new name: \"emrys spec list <feature> --pending\". Run \"emrys help spec list\" to see its form.",
        fn() {
          #([cli.run(["feature", "pending", "usage"], no_files())], [
            name_of(["spec", "list", "usage", "--pending"]),
          ])
          |> should
          |> be_equal(
            #(
              [
                Refusal(
                  "\"emrys feature pending\" has a new name: \"emrys spec list <feature> --pending\". Run \"emrys help spec list\" to see its form.",
                ),
              ],
              [Ok(commands.SpecList)],
            ),
          )
          |> or_fail_with(
            "the former name should refuse with the new name, and the new words should name the command",
          )
        },
      ),
      it(
        "emrys brief sync <name> writes the pending specifications of the feature into the brief; emrys brief pending <name> refuses with exit code 2: \"emrys brief pending\" has a new name: \"emrys brief sync\". Run \"emrys help brief sync\" to see its form.",
        fn() {
          #([cli.run(["brief", "pending", "x"], no_files())], [
            name_of(["brief", "sync", "x"]),
          ])
          |> should
          |> be_equal(
            #(
              [
                Refusal(
                  "\"emrys brief pending\" has a new name: \"emrys brief sync\". Run \"emrys help brief sync\" to see its form.",
                ),
              ],
              [Ok(commands.BriefSync)],
            ),
          )
          |> or_fail_with(
            "the former name should refuse with the new name, and the new words should name the command",
          )
        },
      ),
      it(
        "emrys brief status <name> proposed refuses with exit code 2, and changes no file: \"emrys brief status\" is removed. Use \"emrys brief advance <name> --by <person>\". Run \"emrys help brief advance\" to see its form.; the list of commands has no \"brief status\"",
        fn() {
          #(
            cli.run(
              ["brief", "status", "x", "proposed"],
              Files(
                ..files([#("docs/briefs/x.md", "Status: draft")]),
                write: fn(_, _) { panic as "brief status must write no file" },
              ),
            ),
            string.contains(commands.list_text(), "brief status"),
          )
          |> should
          |> be_equal(#(
            Refusal(
              "\"emrys brief status\" is removed. Use \"emrys brief advance <name> --by <person>\". Run \"emrys help brief advance\" to see its form.",
            ),
            False,
          ))
          |> or_fail_with(
            "brief status should refuse, write nothing, and not be in the list",
          )
        },
      ),
      it(
        "emrys feature verify usage compares the results of the feature with the map; emrys feature check usage refuses with exit code 2: \"emrys feature check\" has a new name: \"emrys feature verify\". Run \"emrys help feature verify\" to see its form.",
        fn() {
          #([cli.run(["feature", "check", "usage"], no_files())], [
            name_of(["feature", "verify", "usage"]),
          ])
          |> should
          |> be_equal(
            #(
              [
                Refusal(
                  "\"emrys feature check\" has a new name: \"emrys feature verify\". Run \"emrys help feature verify\" to see its form.",
                ),
              ],
              [Ok(commands.FeatureVerify)],
            ),
          )
          |> or_fail_with(
            "the former name should refuse with the new name, and the new words should name the command",
          )
        },
      ),
      it(
        "emrys skills install writes the skills, and emrys skills remove removes them; emrys install refuses with exit code 2: \"emrys install\" has a new name: \"emrys skills install\". Run \"emrys help skills install\" to see its form.; emrys uninstall refuses with exit code 2: \"emrys uninstall\" has a new name: \"emrys skills remove\". Run \"emrys help skills remove\" to see its form.",
        fn() {
          #(
            [
              cli.run(["install"], no_files()),
              cli.run(["uninstall"], no_files()),
            ],
            [name_of(["skills", "install"]), name_of(["skills", "remove"])],
          )
          |> should
          |> be_equal(
            #(
              [
                Refusal(
                  "\"emrys install\" has a new name: \"emrys skills install\". Run \"emrys help skills install\" to see its form.",
                ),
                Refusal(
                  "\"emrys uninstall\" has a new name: \"emrys skills remove\". Run \"emrys help skills remove\" to see its form.",
                ),
              ],
              [Ok(commands.SkillsInstall), Ok(commands.SkillsRemove)],
            ),
          )
          |> or_fail_with(
            "the former name should refuse with the new name, and the new words should name the command",
          )
        },
      ),
      it(
        "emrys stack new api bobcat adds the stack; emrys stack add api bobcat refuses with exit code 2: \"emrys stack add\" has a new name: \"emrys stack new\". Run \"emrys help stack new\" to see its form.",
        fn() {
          #([cli.run(["stack", "add", "api", "bobcat"], no_files())], [
            name_of(["stack", "new", "api", "bobcat"]),
          ])
          |> should
          |> be_equal(
            #(
              [
                Refusal(
                  "\"emrys stack add\" has a new name: \"emrys stack new\". Run \"emrys help stack new\" to see its form.",
                ),
              ],
              [Ok(commands.StackNew)],
            ),
          )
          |> or_fail_with(
            "the former name should refuse with the new name, and the new words should name the command",
          )
        },
      ),
      it(
        "emrys map list prints the map as a table; emrys map render refuses with exit code 2: \"emrys map render\" has a new name: \"emrys map list\". Run \"emrys help map list\" to see its form.",
        fn() {
          #([cli.run(["map", "render"], no_files())], [name_of(["map", "list"])])
          |> should
          |> be_equal(
            #(
              [
                Refusal(
                  "\"emrys map render\" has a new name: \"emrys map list\". Run \"emrys help map list\" to see its form.",
                ),
              ],
              [Ok(commands.MapList)],
            ),
          )
          |> or_fail_with(
            "the former name should refuse with the new name, and the new words should name the command",
          )
        },
      ),
      it(
        "emrys help foundation new gives the form \"emrys foundation new <stack>\": <stack> is a stack of the settings, or project, and the help does not say \"level\"",
        fn() {
          let help = cli.run(["help", "foundation", "new"], no_files())
          #(help, string.contains(help.text, "level"))
          |> should
          |> be_equal(#(
            Answer(
              "emrys foundation new <stack>\n\nCreate the foundation checklist of the project, or of a stack, from its template.\n\nArguments:\n  <stack>  A stack of the settings, or project.\n\nExample:\n  emrys foundation new project",
            ),
            False,
          ))
          |> or_fail_with("the help should say <stack>, and not level")
        },
      ),
      it(
        "emrys help finding new, emrys help record new and emrys help discovery new: each form says <name>, as \"emrys brief new <name>\" does, and no form says <slug>",
        fn() {
          [["finding", "new"], ["record", "new"], ["discovery", "new"]]
          |> list.map(fn(words) {
            let help = cli.run(["help", ..words], no_files()).text
            #(string.contains(help, "<name>"), string.contains(help, "slug"))
          })
          |> should
          |> be_equal([#(True, False), #(True, False), #(True, False)])
          |> or_fail_with("each form should say <name>, and none slug")
        },
      ),
      it(
        "emrys record new feature usage one-table-of-commands creates the record of the feature usage: the form is \"emrys record new <level> [id] <name>\", the id is before the name, and the level area has the same order",
        fn() {
          #(
            cli.run(
              ["record", "new", "feature", "usage", "one-table-of-commands"],
              files_to_write(
                [usage_map, record_template],
                "docs/records/features/usage/0001-one-table-of-commands.md",
                "# 0001. <title>\n\nStatus: proposed\nDate: 2026-12-02\nLevel: feature\nFeature: usage\nSuperseded by:\n",
              ),
            ),
            commands.form(commands.find(commands.RecordNew)),
            cli.run(["record", "new", "area"], no_files()),
          )
          |> should
          |> be_equal(#(
            Answer(
              "ok    created docs/records/features/usage/0001-one-table-of-commands.md\n      Write one decision or one non-goal, and its reason. Do not describe behavior.",
            ),
            "record new <level> [id] <name>",
            Refusal(
              "Use: emrys record new <product|engine|client|area|feature> [id] <name>",
            ),
          ))
          |> or_fail_with("the id should come before the name")
        },
      ),
      it(
        "emrys help ready gives the description \"Check that the foundation is in place: the specifications, the adapters, the stack records, and the gate.\"",
        fn() {
          cli.run(["help", "ready"], no_files())
          |> should
          |> be_equal(Answer(
            "emrys ready\n\nCheck that the foundation is in place: the specifications, the adapters, the stack records, and the gate.\n\nExample:\n  emrys ready",
          ))
          |> or_fail_with("the help of ready should say what it checks")
        },
      ),
      it(
        "emrys report cycle writes the report of the cycle; emrys cycle report refuses with exit code 2: \"emrys cycle report\" has a new name: \"emrys report cycle\". Run \"emrys help report cycle\" to see its form.; the list of commands has no group cycle",
        fn() {
          #(
            [cli.run(["cycle", "report"], no_files())],
            [name_of(["report", "cycle"])],
            commands.group(["cycle"]),
          )
          |> should
          |> be_equal(#(
            [
              Refusal(
                "\"emrys cycle report\" has a new name: \"emrys report cycle\". Run \"emrys help report cycle\" to see its form.",
              ),
            ],
            [Ok(commands.ReportCycle)],
            Error(Nil),
          ))
          |> or_fail_with(
            "the former name should refuse with the new name, and the new words should name the command",
          )
        },
      ),
      it(
        "emrys report tests usage makes the report of each test tool, and with no feature the report of the whole run; emrys feature report usage refuses with exit code 2: \"emrys feature report\" has a new name: \"emrys report tests\". Run \"emrys help report tests\" to see its form.",
        fn() {
          #(
            [
              cli.run(["feature", "report", "usage"], no_files()),
              cli.run(["feature", "report"], no_files()),
            ],
            [
              name_of(["report", "tests", "usage"]),
              name_of(["report", "tests"]),
            ],
          )
          |> should
          |> be_equal(
            #(
              [
                Refusal(
                  "\"emrys feature report\" has a new name: \"emrys report tests\". Run \"emrys help report tests\" to see its form.",
                ),
                Refusal(
                  "\"emrys feature report\" has a new name: \"emrys report tests\". Run \"emrys help report tests\" to see its form.",
                ),
              ],
              [Ok(commands.ReportTests), Ok(commands.ReportTests)],
            ),
          )
          |> or_fail_with(
            "the former name should refuse with the new name, and the new words should name the command",
          )
        },
      ),
      it(
        "emrys record new feature one-table-of-commands usage, the old order, when one-table-of-commands is not a feature of the map: refuses, writes no file, and names the new order: \"emrys record new feature <id> <name>\"",
        fn() {
          cli.run(
            ["record", "new", "feature", "one-table-of-commands", "usage"],
            Files(..files([usage_map, record_template]), write: fn(_, _) {
              panic as "the old order must write no file"
            }),
          )
          |> should
          |> be_equal(Report(
            "FAIL  Feature \"one-table-of-commands\" is not in docs/feature-map.yml. The id comes before the name: emrys record new feature <id> <name>",
          ))
          |> or_fail_with("the old order should be refused, with the new order")
        },
      ),
    ]),
  )
}

const usage_map = #(
  "docs/feature-map.yml",
  "features:\n  - id: usage\n    name: U\n    horizon: now\n",
)

const record_template = #(
  "templates/record.md",
  "# 0000. <title>\n\nStatus: proposed\nDate: <YYYY-MM-DD>\nLevel: <level>\nFeature: <id>\nSuperseded by:\n",
)

/// The command that these words name.
fn name_of(words: List(String)) -> Result(commands.Id, Nil) {
  commands.named(words) |> result.map(fn(found) { { found.0 }.id })
}
