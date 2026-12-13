//// The skill emrys-survey: what its text says beside the rows of the brief.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/ready
import emrys/skill_texts
import gleam/list
import gleam/string
import support/spec.{feature}

fn skill() -> String {
  let assert Ok(text) = list.key_find(skill_texts.all, "emrys-survey")
  text
}

pub fn tests() {
  describe(
    "The skill emrys-survey, its text",
    feature("source-survey", [
      it(
        "the skill emrys-survey, the sections of a survey: the source, the shape with each field, its type and how often it is present, and how each count was made",
        fn() {
          list.map(
            [
              "Write the section \"## The source\"",
              "Write the section \"## The shape\"",
              "field with its type and how often it is present",
              "Write the section \"## How each count was made\"",
            ],
            string.contains(skill(), _),
          )
          |> should
          |> be_equal([True, True, True, True])
          |> or_fail_with("the skill should say it")
        },
      ),
      it(
        "the skill emrys-survey, what the intake can use: the field that holds a statement, the field that identifies it, the groups and the marks",
        fn() {
          list.map(
            [
              "Write the section \"## What the intake can use\". Name the field that",
              "holds a statement, the field that identifies it, the groups of the",
              "statements, and the marks.",
            ],
            string.contains(skill(), _),
          )
          |> should
          |> be_equal([True, True, True])
          |> or_fail_with("the skill should say it")
        },
      ),
      it(
        "the skill emrys-survey, real values: shown where they explain the shape, with two samples of each other field",
        fn() {
          list.map(
            [
              "Show real values where they explain the shape.",
              "- For each other field, give its type and two samples.",
            ],
            string.contains(skill(), _),
          )
          |> should
          |> be_equal([True, True])
          |> or_fail_with("the skill should say it")
        },
      ),
      it(
        "the skill emrys-survey, the life of a survey: temporary, and a person deletes it when the ledger of the statements of that source exists",
        fn() {
          list.map(
            [
              "A survey is temporary, as a discovery note is. A person deletes it when\nthe ledger of the statements of that source exists.",
            ],
            string.contains(skill(), _),
          )
          |> should
          |> be_equal([True])
          |> or_fail_with("the skill should say it")
        },
      ),
      it(
        "the skill emrys-survey, the source code of a legacy system: not read for a survey",
        fn() {
          list.map(
            ["- Do not read the source code of a legacy system for a survey."],
            string.contains(skill(), _),
          )
          |> should
          |> be_equal([True])
          |> or_fail_with("the skill should say it")
        },
      ),
      it(
        "the skill emrys-survey, the quality of the requirements: not judged",
        fn() {
          list.map(
            ["- Do not judge the quality of the requirements."],
            string.contains(skill(), _),
          )
          |> should
          |> be_equal([True])
          |> or_fail_with("the skill should say it")
        },
      ),
      it(
        "emrys ready for a Product Owner: emrys-survey is not one of the skills that it asks for",
        fn() {
          list.contains(ready.skills_of_a_product_owner, "emrys-survey")
          |> should
          |> be_equal(False)
          |> or_fail_with(
            "emrys-survey should not be a skill of a Product Owner",
          )
        },
      ),
      it(
        "the skill emrys-survey: no section \"Talk to the Product Owner\"",
        fn() {
          string.contains(skill(), "## Talk to the Product Owner")
          |> should
          |> be_equal(False)
          |> or_fail_with(
            "the skill should have no section for the Product Owner",
          )
        },
      ),
    ]),
  )
}
