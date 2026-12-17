//// The parts of the issue of a brief (feature ticket-create): what gh
//// printed, the title, the text, and the line "Ticket".

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Refusal, Report}
import emrys/feature_map
import emrys/files.{Files}
import emrys/gh.{Issue}
import emrys/issue
import emrys/ticket_words
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import support/files.{files_and_runs} as _
import support/spec.{feature}

pub fn tests() {
  describe(
    "the issue of a brief",
    feature("ticket-create", [
      it(
        "gh printed one or more addresses of an issue: the issue is the last one, with its number as the ticket",
        fn() {
          [
            "https://github.com/o/r/issues/12\n",
            "Creating issue in o/r\n\nhttps://github.com/o/r/issues/12\r\n",
            "https://github.com/o/r/issues/3\nhttps://ghe.example/o/r/issues/45\n",
          ]
          |> list.map(gh.issue_of)
          |> should
          |> be_equal([
            Some(Issue("#12", "https://github.com/o/r/issues/12")),
            Some(Issue("#12", "https://github.com/o/r/issues/12")),
            Some(Issue("#45", "https://ghe.example/o/r/issues/45")),
          ])
          |> or_fail_with("read the number from the address")
        },
      ),
      it(
        "gh printed no address that ends with the number of an issue: no issue, which is a fault of gh",
        fn() {
          [
            "", "done\n", "https://github.com/o/r/pull/12\n",
            "https://github.com/o/r/issues/new\n", "o/r/issues/12\n",
            "https://github.com/o/r/issues/\n",
          ]
          |> list.map(gh.issue_of)
          |> should
          |> be_equal([None, None, None, None, None, None])
          |> or_fail_with("no number, no issue")
        },
      ),
      it(
        "the create of a ticket: with gh for GitHub Issues with the setting, not possible for another system with the setting, and none with no setting",
        fn() {
          [
            issue.create(ticket_words.GitHubIssues, True),
            issue.create(ticket_words.GitHubIssues, False),
            issue.create(ticket_words.AzureBoards, True),
            issue.create(ticket_words.UnknownSystem("jira"), True),
            issue.create(ticket_words.AzureBoards, False),
          ]
          |> should
          |> be_equal([
            issue.WithGh,
            issue.NoCreate,
            issue.NotPossible,
            issue.NotPossible,
            issue.NoCreate,
          ])
          |> or_fail_with("the create needs the system and the setting")
        },
      ),
      it(
        "the title of the issue: the title of the brief, or the name of the brief when it has no title",
        fn() {
          [
            issue.title("# Brief: Late fees\n\nStatus: draft\n", "x"),
            issue.title("\n\u{FEFF}# Brief:   Late fees  \n", "x"),
            issue.title("# Brief:\n", "x"),
            issue.title("Status: draft\n", "x"),
          ]
          |> should
          |> be_equal(["Late fees", "Late fees", "x", "x"])
          |> or_fail_with("a brief with no title gives its name")
        },
      ),
      it(
        "the text of the issue: the lines of \"Why\" and of \"Done when\" with no empty line and no comment, and the path of the brief",
        fn() {
          issue.text(
            "# Brief: t\n\n## Why\n<!-- a comment -->\nOne.\n\nTwo.\n\n## Done when\nThree.\n\n## Goals\n- g\n",
            "docs/briefs/x.md",
          )
          |> should
          |> be_equal(
            "One.\nTwo.\n\nDone when: Three.\n\nBrief: docs/briefs/x.md",
          )
          |> or_fail_with("the why, the end, and the path")
        },
      ),
      it(
        "the line Ticket goes after Feature, or after Status, or to the top",
        fn() {
          [
            "# Brief: t\n\nStatus: draft\nFeature: f\nOpened: 1\n",
            "# Brief: t\n\nStatus: draft\n\n## Why\n",
            "## Why\nFeature: not a line of the head\n",
            "text\n",
          ]
          |> list.map(issue.with_ticket(_, "#12"))
          |> should
          |> be_equal([
            "# Brief: t\n\nStatus: draft\nFeature: f\nTicket: #12\nOpened: 1\n",
            "# Brief: t\n\nStatus: draft\nTicket: #12\n\n## Why\n",
            "## Why\nFeature: not a line of the head\nTicket: #12\n",
            "Ticket: #12\ntext\n",
          ])
          |> or_fail_with("one line, at one place")
        },
      ),
      it(
        "ready, with the create and no gh on the computer: \"todo  gh is not on the PATH. Install it from https://cli.github.com\", and no line about the sign-in",
        fn() {
          let shown = case
            cli.run(
              ["ready"],
              Files(
                ..files_and_runs(
                  [
                    #(
                      "tools/settings.env",
                      "TICKET_SYSTEM=github-issues\nCREATE_TICKETS=yes\n",
                    ),
                  ],
                  [#("gh --version", Error(files.NotFound))],
                ),
                git: fn(_) { Ok("") },
              ),
            )
          {
            Answer(shown) | Report(shown) | Refusal(shown) -> shown
          }
          string.contains(
            shown,
            "The tickets\ntodo  gh is not on the PATH. Install it from https://cli.github.com\n",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("one line for a computer with no gh")
        },
      ),
      it(
        "the warning of a fault of gh: one advice for a computer with no gh, and one for a gh that ended with a fault",
        fn() {
          [gh.advice(gh.NotInstalled, "x"), gh.advice(gh.NoIssue, "x")]
          |> should
          |> be_equal([
            "gh is not on the PATH: no ticket was created for x. The decision stays. Install gh from https://cli.github.com: the next decision tries again.",
            "gh did not create a ticket for x. The decision stays. Run \"gh auth status\", and correct what it says: the next decision tries again.",
          ])
          |> or_fail_with("one advice for each fault")
        },
      ),
      it(
        "the ticket of a feature in the text of a map: a new line ticket in quotes at the end of the feature, a changed line when the feature has one, and no other line changes",
        fn() {
          let map =
            "features:\n  - id: a\n    name: A\n    horizon: now\n\n  - id: b\n    name: B\n    ticket: \"#1\"\n    horizon: later\n"
          [
            feature_map.with_ticket(map, "a", "#34"),
            feature_map.with_ticket(map, "b", "#34"),
            feature_map.with_ticket(map, "c", "#34"),
            feature_map.with_ticket(map, "a", "34"),
          ]
          |> should
          |> be_equal([
            Ok(
              "features:\n  - id: a\n    name: A\n    horizon: now\n    ticket: \"#34\"\n\n  - id: b\n    name: B\n    ticket: \"#1\"\n    horizon: later\n",
            ),
            Ok(
              "features:\n  - id: a\n    name: A\n    horizon: now\n\n  - id: b\n    name: B\n    ticket: \"#34\"\n    horizon: later\n",
            ),
            Error(Nil),
            Error(Nil),
          ])
          |> or_fail_with("one line of one feature")
        },
      ),
      it(
        "the text of the issue of a feature with no outcome: only its id and the path of the map",
        fn() {
          [
            issue.feature_text(None, "fees", "docs/feature-map.yml"),
            issue.feature_text(Some("An outcome."), "fees", "m.yml"),
          ]
          |> should
          |> be_equal([
            "Feature: fees, in docs/feature-map.yml",
            "An outcome.\n\nFeature: fees, in m.yml",
          ])
          |> or_fail_with("the outcome only when the map has one")
        },
      ),
      it(
        "the map could not be written after the create of the issue of a feature: the warning names the ticket, the feature, the map and the line to write",
        fn() {
          gh.map_not_written(
            Issue("#34", "https://github.com/o/r/issues/34"),
            "fees",
            "docs/feature-map.yml",
          )
          |> should
          |> be_equal(
            "The ticket #34 of the feature fees exists, and emrys could not write it into docs/feature-map.yml. Write the line ticket: \"#34\" into the feature.",
          )
          |> or_fail_with("a person can write the line of an issue that exists")
        },
      ),
      it(
        "the brief could not be written after the create: the fault names the ticket and the line to write, and says nothing more when no ticket was created",
        fn() {
          [
            gh.not_written(
              Some(Issue("#12", "https://github.com/o/r/issues/12")),
            ),
            gh.not_written(None),
          ]
          |> should
          |> be_equal([
            " The ticket #12 exists: write the line \"Ticket: #12\" into the brief.",
            "",
          ])
          |> or_fail_with("a person can write the line of an issue that exists")
        },
      ),
    ]),
  )
}
