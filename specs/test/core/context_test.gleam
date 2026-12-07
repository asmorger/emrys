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
      it(
        "gives the line # The records of the area \"Set up\": and then docs/records/areas/set-up/0001-one.md after the records of the stacks, for a brief of the feature \"a\" in the area \"set-up\"",
        fn() {
          in_areas("x", [
            brief("yes", "no"),
            #("docs/records/areas/set-up/0001-one.md", "Status: accepted\n"),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\n# The records of the area \"Set up\":\ndocs/records/areas/set-up/0001-one.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
          )
          |> or_fail_with("the records of the area should follow the stacks")
        },
      ),
      it(
        "gives the same section of the area \"Set up\" for the feature \"a\" with no brief",
        fn() {
          in_areas("a", [
            #("docs/records/areas/set-up/0001-one.md", "Status: accepted\n"),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for the feature \"a\". It has no brief by the name \"a\".\nAGENTS.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\ndocs/records/client/1.md\n# The records of the area \"Set up\":\ndocs/records/areas/set-up/0001-one.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
          )
          |> or_fail_with("a feature should need no brief")
        },
      ),
      it(
        "gives docs/records/areas/set-up/0002-new.md and leaves out 0001-old.md, which it supersedes",
        fn() {
          in_areas("x", [
            brief("yes", "no"),
            #(
              "docs/records/areas/set-up/0001-old.md",
              "Status: superseded\nSuperseded by: docs/records/areas/set-up/0002-new.md\n",
            ),
            #("docs/records/areas/set-up/0002-new.md", "Status: accepted\n"),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\n# The records of the area \"Set up\":\ndocs/records/areas/set-up/0002-new.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
          )
          |> or_fail_with("a superseded record of the area should not be read")
        },
      ),
      it(
        "gives no record of the area \"run\" for the feature \"a\" in the area \"set-up\", when \"a\" comes after no feature of \"run\"",
        fn() {
          cli.run(
            ["context", "x"],
            files(
              list.flatten([
                [
                  #(
                    "docs/feature-map.yml",
                    "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run a change\nfeatures:\n  - id: a\n    name: A\n    horizon: now\n    area: set-up\n  - id: b\n    name: B\n    horizon: shipped\n    area: run\n",
                  ),
                ],
                list.filter(repository, fn(file) {
                  file.0 != "docs/feature-map.yml"
                }),
                [
                  brief("yes", "no"),
                  #("docs/records/areas/run/0001-x.md", "Status: accepted\n"),
                ],
              ]),
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam",
          )
          |> or_fail_with("the records of another area should not be read")
        },
      ),
      it(
        "gives no section of the area when docs/records/areas/set-up has no record",
        fn() {
          in_areas("x", [brief("yes", "no")])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
          )
          |> or_fail_with("an area with no record should have no section")
        },
      ),
      it("gives the list of today for a map with no areas", fn() {
        context("x", [
          brief("yes", "no"),
          #("docs/records/areas/set-up/0001-one.md", "Status: accepted\n"),
        ])
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal(
          "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
        )
        |> or_fail_with("a map with no areas should give the list of today")
      }),
      it(
        "gives the line # The owner of the area \"Set up\" is Ana Ruiz: ask them about a decision of the area. after the records of the stacks, and then the records of the area \"Set up\", for a brief of the feature \"a\" in the area \"Set up\" with the owner Ana Ruiz",
        fn() {
          owned("Ana Ruiz", "x", [
            brief("yes", "no"),
            #("docs/records/areas/set-up/0001-one.md", "Status: accepted\n"),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\n# The owner of the area \"Set up\" is Ana Ruiz: ask them about a decision of the area.\n# The records of the area \"Set up\":\ndocs/records/areas/set-up/0001-one.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
          )
          |> or_fail_with(
            "the owner should come before the records of the area",
          )
        },
      ),
      it(
        "gives the same line of the owner when the area \"Set up\" has no record, and no section of records",
        fn() {
          owned("Ana Ruiz", "x", [brief("yes", "no")])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\n# The owner of the area \"Set up\" is Ana Ruiz: ask them about a decision of the area.\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
          )
          |> or_fail_with("the owner should be named with no record")
        },
      ),
      it(
        "gives the same line of the owner for the feature \"a\" with no brief",
        fn() {
          owned("Ana Ruiz", "a", [])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for the feature \"a\". It has no brief by the name \"a\".\nAGENTS.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\ndocs/records/client/1.md\n# The owner of the area \"Set up\" is Ana Ruiz: ask them about a decision of the area.\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
          )
          |> or_fail_with("a feature should name the owner too")
        },
      ),
      it(
        "gives the list of today, with no line of an owner, when the area \"Set up\" has no owner",
        fn() {
          owned("", "x", [brief("yes", "no")])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
          )
          |> or_fail_with("no owner, no line")
        },
      ),
      it(
        "gives the list of today, with no line of an owner, for a brief with \"Feature: none\" in a map whose area \"Set up\" has the owner Ana Ruiz",
        fn() {
          owned("Ana Ruiz", "x", [
            #(
              "docs/briefs/x.md",
              "Status: draft\nFeature: none\n\n## Stacks\n- Engine: yes\n- Client: no\n",
            ),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md",
          )
          |> or_fail_with("a brief of no feature names no owner")
        },
      ),
      it(
        "gives the line # The records of the area \"Run a change\": and docs/records/areas/run/0001-r.md in the section of \"b\", before its records, for a brief of the feature \"a\" in \"Set up\" that comes after \"b\" in \"Run a change\"",
        fn() {
          after_areas("[b]", "run", "run", [
            #("docs/records/areas/run/0001-r.md", "Status: accepted\n"),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\n# The records of the area \"Run a change\":\ndocs/records/areas/run/0001-r.md\nspecs/test/core/b_test.gleam",
          )
          |> or_fail_with("the area of b should be read before b")
        },
      ),
      it(
        "gives the records of \"Set up\" once, in the section of the area of \"a\", when \"b\" is in the same area \"Set up\"",
        fn() {
          after_areas("[b]", "set-up", "run", [
            #("docs/records/areas/set-up/0001-s.md", "Status: accepted\n"),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\n# The records of the area \"Set up\":\ndocs/records/areas/set-up/0001-s.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
          )
          |> or_fail_with("the area of a should be listed once")
        },
      ),
      it(
        "gives the records of \"Run a change\" once, in the section of \"b\", when \"a\" comes after \"b\" and \"c\", both in \"Run a change\"",
        fn() {
          after_areas("[b, c]", "run", "run", [
            #("docs/records/areas/run/0001-r.md", "Status: accepted\n"),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\n# The records of the area \"Run a change\":\ndocs/records/areas/run/0001-r.md\nspecs/test/core/b_test.gleam\n# \"a\" comes after \"c\" in the map. A change here can make a sentence of \"c\" wrong: read its records and specifications.",
          )
          |> or_fail_with("the area should be listed once")
        },
      ),
      it(
        "gives no section of an area in the section of \"b\" when the area \"Run a change\" has no record",
        fn() {
          after_areas("[b]", "run", "run", [])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
          )
          |> or_fail_with("an area with no record has no section")
        },
      ),
      it("gives the list of today when \"b\" has no area", fn() {
        after_areas("[b]", "", "run", [
          #("docs/records/areas/run/0001-r.md", "Status: accepted\n"),
        ])
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal(
          "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\ndocs/records/engine/1.md\ndocs/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\nspecs/test/core/a_test.gleam\n# \"a\" comes after \"b\" in the map. A change here can make a sentence of \"b\" wrong: read its records and specifications.\nspecs/test/core/b_test.gleam",
        )
        |> or_fail_with("a feature with no area adds no area")
      }),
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

/// The repository, with a map of two areas: "a" in "set-up" ("Set up"), and
/// "b" in "run" ("Run a change").
fn in_areas(name: String, more: List(#(String, String))) -> cli.Outcome {
  let others =
    list.filter(repository, fn(file) { file.0 != "docs/feature-map.yml" })
  cli.run(
    ["context", name],
    files(
      list.flatten([
        [
          #(
            "docs/feature-map.yml",
            "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run a change\nfeatures:\n  - id: a\n    name: A\n    horizon: now\n    area: set-up\n    after: [b]\n  - id: b\n    name: B\n    horizon: shipped\n    area: run\n",
          ),
        ],
        others,
        more,
      ]),
    ),
  )
}

/// The repository with the map of the two areas, where "set-up" has this
/// owner, or none for "".
fn owned(
  owner: String,
  name: String,
  more: List(#(String, String)),
) -> cli.Outcome {
  let others =
    list.filter(repository, fn(file) { file.0 != "docs/feature-map.yml" })
  let owner_line = case owner {
    "" -> ""
    _ -> "    owner: " <> owner <> "\n"
  }
  cli.run(
    ["context", name],
    files(
      list.flatten([
        [
          #(
            "docs/feature-map.yml",
            "areas:\n  - id: set-up\n    name: Set up\n"
              <> owner_line
              <> "  - id: run\n    name: Run a change\nfeatures:\n  - id: a\n    name: A\n    horizon: now\n    area: set-up\n    after: [b]\n  - id: b\n    name: B\n    horizon: shipped\n    area: run\n",
          ),
        ],
        others,
        more,
      ]),
    ),
  )
}

/// The brief x of the feature "a" in "set-up", after these features, with "b"
/// in the area that "b_area" names ("" for none) and "c" in "c_area".
fn after_areas(
  after: String,
  b_area: String,
  c_area: String,
  more: List(#(String, String)),
) -> cli.Outcome {
  let area = fn(id) {
    case id {
      "" -> ""
      _ -> "    area: " <> id <> "\n"
    }
  }
  cli.run(
    ["context", "x"],
    files(
      list.flatten([
        [
          #(
            "docs/feature-map.yml",
            "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run a change\nfeatures:\n  - id: a\n    name: A\n    horizon: now\n    area: set-up\n    after: "
              <> after
              <> "\n  - id: b\n    name: B\n    horizon: shipped\n"
              <> area(b_area)
              <> "  - id: c\n    name: C\n    horizon: shipped\n"
              <> area(c_area),
          ),
        ],
        list.filter(repository, fn(file) { file.0 != "docs/feature-map.yml" }),
        [brief("yes", "no"), ..more],
      ]),
    ),
  )
}
