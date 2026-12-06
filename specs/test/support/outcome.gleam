//// Matchers for the outcome of the core: emrys/cli.Outcome.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import emrys/cli.{type Outcome, Answer, Refusal, Report}
import gleam/int
import gleam/option.{Some}

/// The outcome is an answer. The chain continues with its text.
pub fn be_an_answer(result: MatchResult(Outcome)) -> MatchResult(String) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(Answer(text:)) -> MatchOk(text)
    MatchOk(Report(text:)) ->
      failed("be_an_answer", "the report: " <> text, "expected an answer")
    MatchOk(Refusal(text:, ..)) ->
      failed("be_an_answer", "the refusal: " <> text, "expected an answer")
  }
}

/// The outcome is a refusal. The chain continues with its text.
pub fn be_a_refusal(result: MatchResult(Outcome)) -> MatchResult(String) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(Refusal(text:, ..)) -> MatchOk(text)
    MatchOk(Report(text:)) ->
      failed("be_a_refusal", "the report: " <> text, "expected a refusal")
    MatchOk(Answer(text:)) ->
      failed("be_a_refusal", "the answer: " <> text, "expected a refusal")
  }
}

/// The outcome is a report of faults. The chain continues with its text.
pub fn be_a_report(result: MatchResult(Outcome)) -> MatchResult(String) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(Report(text:)) -> MatchOk(text)
    MatchOk(Answer(text:)) ->
      failed("be_a_report", "the answer: " <> text, "expected a report")
    MatchOk(Refusal(text:, ..)) ->
      failed("be_a_report", "the refusal: " <> text, "expected a report")
  }
}

/// The outcome gives this exit code. The chain continues with the outcome.
pub fn have_exit_code(
  result: MatchResult(Outcome),
  expected: Int,
) -> MatchResult(Outcome) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(outcome) ->
      case cli.exit_code(outcome) == expected {
        True -> MatchOk(outcome)
        False ->
          failed(
            "have_exit_code",
            "the exit code " <> int.to_string(cli.exit_code(outcome)),
            "expected the exit code " <> int.to_string(expected),
          )
      }
  }
}

fn failed(
  operator: String,
  actual: String,
  description: String,
) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator:,
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
