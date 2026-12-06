import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/list
import support/files.{files}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

const repository = [
  #(
    "docs/feature-map.yml",
    "features:\n  - id: a\n    name: A\n    horizon: now\n    after: [b]\n  - id: b\n    name: B\n    horizon: shipped\n",
  ),
  #("docs/records/product/1.md", "x"),
  #("docs/records/engine/1.md", "x"),
  #("docs/records/client/1.md", "x"),
  #("docs/records/features/a/1.md", "x"),
  #("specs/test/core/a_test.gleam", "feature(\"a\", [])"),
  #("specs/test/core/b_test.gleam", "feature(\"b\", [])"),
]

pub fn tests() {
  describe(
    "The files to read",
    feature("context", [
      it(
        "gives the records of the product, the engine, the client and \"a\", and the specifications of \"a\" and of \"b\" that it comes after, for a brief with Engine and Client yes",
        fn() {
          context("x", [brief("yes", "yes")])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\ndocs/records/client/1.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
          )
          |> or_fail_with("each file of the brief should have its line")
        },
      ),
      it(
        "leaves out docs/records/engine/2.md, whose status is superseded, and gives docs/records/engine/3.md that replaces it, and the same for a record of the feature",
        fn() {
          context("x", [
            brief("yes", "no"),
            #(
              "docs/records/engine/2.md",
              "Status: superseded\nSuperseded by: docs/records/engine/3.md\n",
            ),
            #("docs/records/engine/3.md", "Status: accepted\n"),
            #("docs/records/features/a/2.md", "Status: superseded\n"),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\ndocs/records/engine/3.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
          )
          |> or_fail_with("a superseded record should not be read")
        },
      ),
      it(
        "leaves out the records of the client for a brief with Engine yes and Client no",
        fn() {
          context("x", [brief("yes", "no")])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
          )
          |> or_fail_with("the client should be left out")
        },
      ),
      it("gives the files of the feature \"a\" with no brief", fn() {
        context("a", [])
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal(
          "# Read these files for the feature \"a\". It has no brief by the name \"a\".\nAGENTS.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\ndocs/records/client/1.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
        )
        |> or_fail_with("a feature should need no brief")
      }),
      it(
        "says that \"ghost\" is not a brief and not a feature id, with exit code 1",
        fn() {
          context("ghost", [])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  \"ghost\" is not a brief in docs/briefs and not a feature id in docs/feature-map.yml.",
          )
          |> or_fail_with("the person should see that the name is not known")
        },
      ),
      it(
        "gives a section \"The architecture model: this brief may change the architecture\" with docs/architecture/emrys.c4 after the records, for a brief with \"Architecture: yes\"",
        fn() {
          context("x", [
            #("docs/architecture/emrys.c4", "model {}"),
            #(
              "docs/briefs/x.md",
              "Status: specified\nFeature: a\n\n## Stacks\n- Engine: yes\n- Client: no\n\n## Review triggers\n- Architecture: yes\n",
            ),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\n# The architecture model: this brief may change the architecture.\ndocs/architecture/emrys.c4\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
          )
          |> or_fail_with("the model should be listed")
        },
      ),
    ]),
  )
}

fn context(name: String, briefs: List(#(String, String))) -> cli.Outcome {
  cli.run(["context", name], files(list.append(repository, briefs)))
}

fn brief(engine: String, client: String) {
  #(
    "docs/briefs/x.md",
    "Status: draft\nFeature: a\n\n## Stacks\n- Engine: "
      <> engine
      <> "\n- Client: "
      <> client
      <> "\n",
  )
}
