import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome}
import gleam/string
import support/files.{files, files_and_git}
import support/outcome.{be_an_answer, have_exit_code}
import support/spec.{feature}

const map = #("docs/feature-map.yml", "features: []\n")

/// What the context of the brief z gives today, with no line about the plan.
const today =
  "# Read these files for docs/briefs/z.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/z.md\ndocs/feature-map.yml"

const one_fact =
  "| The advance has one place for the branch | Read `app/a.gleam` |\n"

const two_facts =
  "| The advance has one place for the branch | Read `app/a.gleam` |\n| The gate is a setting | Read `tools/settings.env` |\n| The advance asks git for the branch | Read `route` in `app/a.gleam` |\n"

pub fn tests() {
  describe(
    "The files of a plan that changed since the plan",
    feature("plan-refresh", [
      it(
        "context z, for the specified brief z with the last commit abc1234, when app/a.gleam, docs/other.md and lib/new.txt changed since then, a row of \"Verified facts\" names app/a.gleam and a decision names docs/other.md: ends with \"# Since the plan of this brief (commit abc1234), 2 files that it names changed. Verify again each fact that names one, before you write code:\", \"app/a.gleam\", \"#   the fact \"The advance has one place for the branch\"\", \"docs/other.md\" and \"#   no row of \"Verified facts\" names it\", and has no line for lib/new.txt",
        fn() {
          context(
            "specified",
            one_fact,
            "M\tapp/a.gleam\nM\tdocs/other.md\nA\tlib/new.txt\n",
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            today
            <> "\n# Since the plan of this brief (commit abc1234), 2 files that it names changed. Verify again each fact that names one, before you write code:\napp/a.gleam\n#   the fact \"The advance has one place for the branch\"\ndocs/other.md\n#   no row of \"Verified facts\" names it",
          )
          |> or_fail_with(
            "each named file has its lines, after the lines of today",
          )
        },
      ),
      it(
        "context z, for the specified brief z, when only app/a.gleam changed since the plan and two rows of \"Verified facts\" name it: \"# Since the plan of this brief (commit abc1234), 1 file that it names changed. Verify again each fact that names it, before you write code:\", \"app/a.gleam\", and one line \"#   the fact\" for each row, in the order of the table",
        fn() {
          context("specified", two_facts, "M\tapp/a.gleam\n")
          |> should
          |> be_an_answer()
          |> be_equal(
            today
            <> "\n# Since the plan of this brief (commit abc1234), 1 file that it names changed. Verify again each fact that names it, before you write code:\napp/a.gleam\n#   the fact \"The advance has one place for the branch\"\n#   the fact \"The advance asks git for the branch\"",
          )
          |> or_fail_with("each row that names the file has a line")
        },
      ),
      it(
        "context z, for the specified brief z, when app/a.gleam is deleted since the plan: \"# app/a.gleam is deleted\", then the line of its fact",
        fn() {
          context("specified", one_fact, "D\tapp/a.gleam\n")
          |> should
          |> be_an_answer()
          |> be_equal(
            today
            <> "\n# Since the plan of this brief (commit abc1234), 1 file that it names changed. Verify again each fact that names it, before you write code:\n# app/a.gleam is deleted\n#   the fact \"The advance has one place for the branch\"",
          )
          |> or_fail_with("a deleted file is not a file to read")
        },
      ),
      it(
        "context z, for the specified brief z, when only lib/new.txt changed since the plan: \"# No file that the plan of this brief names changed since the plan (commit abc1234).\"",
        fn() {
          context("specified", one_fact, "A\tlib/new.txt\n")
          |> should
          |> be_an_answer()
          |> be_equal(
            today
            <> "\n# No file that the plan of this brief names changed since the plan (commit abc1234).",
          )
          |> or_fail_with("one line says that no named file changed")
        },
      ),
      it(
        "context z, for the accepted brief z, with the same changes: has no line about the plan, as today",
        fn() {
          // git has no answer here: a question to git stops this test.
          cli.run(
            ["context", "z"],
            files_and_git([map, brief("accepted", one_fact)], []),
          )
          |> should
          |> be_an_answer()
          |> be_equal(today)
          |> or_fail_with("a plan in work has no line")
        },
      ),
      it(
        "context z, for the specified brief z, with no git, and with no commit of the brief: has no line about the plan, as today",
        fn() {
          let content = [map, brief("specified", one_fact)]
          #(
            cli.run(["context", "z"], files(content)),
            cli.run(
              ["context", "z"],
              files_and_git(content, [
                #("log -1 --format=%H -- docs/briefs/z.md", Ok("")),
              ]),
            ),
          )
          |> should
          |> be_equal(#(cli.Answer(today), cli.Answer(today)))
          |> or_fail_with("with no start, the context has no line of the plan")
        },
      ),
    ]),
  )
}

/// The context of the brief z, where git gives abc1234 as the start of the
/// last commit of the brief, and these changes since it.
fn context(status: String, facts: String, changes: String) -> Outcome {
  let commit = "abc1234" <> string.repeat("0", 33)
  cli.run(
    ["context", "z"],
    files_and_git([map, brief(status, facts)], [
      #("log -1 --format=%H -- docs/briefs/z.md", Ok(commit <> "\n")),
      #(
        "-c core.quotepath=off diff --no-renames --name-status --relative "
          <> commit
          <> " HEAD",
        Ok(changes),
      ),
    ]),
  )
}

fn brief(status: String, facts: String) -> #(String, String) {
  #(
    "docs/briefs/z.md",
    "# Brief: z\n\nStatus: "
      <> status
      <> "\nFeature: none\n\n## Verified facts\n| Fact | How it was checked |\n|------|------|\n"
      <> facts
      <> "\n## Stacks\n- Engine: no\n- Contract: no\n- Client: no\n\n## Decisions\n- The words of the page are in `docs/other.md`.\n",
  )
}
