//// The templates of a known stack (engine record 0039): the files that
//// `emrys stack new` writes, and the block of its settings. Only the files of
//// a template know its test tool: the core knows its name.

import emrys/stacks
import emrys/template_texts
import gleam/list
import gleam/string

/// A template that emrys ships.
pub type Template {
  Bobcat
  SerenityJs
  DreamTest
}

/// Each template, in the order that emrys names them.
pub const all = [Bobcat, SerenityJs, DreamTest]

/// The word of a template on the command line.
pub fn word(template: Template) -> String {
  case template {
    Bobcat -> "bobcat"
    SerenityJs -> "serenity-js"
    DreamTest -> "dream_test"
  }
}

/// The template of a word, if emrys knows it.
pub fn parse(text: String) -> Result(Template, Nil) {
  list.find(all, fn(template) { word(template) == text })
}

/// The name of the test tool, as a person writes it.
pub fn tool(template: Template) -> String {
  case template {
    Bobcat -> "Bobcat"
    SerenityJs -> "Serenity/JS"
    DreamTest -> "dream_test"
  }
}

/// The name of the file of the settings in the folder of a template.
const settings_file = "settings.env"

/// The name of the file of the prompt, after the name of the stack.
pub fn prompt(stack: String) -> String {
  "tools/adapters/" <> stack <> ".md"
}

/// The files of the template for a stack, by their path from the root, in
/// the order of their paths. "@@date@@" is the date of today.
pub fn files(
  template: Template,
  stack: String,
  today: String,
) -> List(#(String, String)) {
  texts(template)
  |> list.filter(fn(file) { file.0 != settings_file })
  |> list.map(fn(file) {
    #(
      for_stack(file.0, stack),
      for_stack(file.1, stack) |> string.replace("@@date@@", today),
    )
  })
}

/// The block of the settings of the stack, with no STACKS line.
pub fn settings(template: Template, stack: String) -> String {
  case list.key_find(texts(template), settings_file) {
    Ok(text) -> for_stack(text, stack)
    Error(Nil) -> ""
  }
}

fn texts(template: Template) -> List(#(String, String)) {
  case template {
    Bobcat -> template_texts.bobcat
    SerenityJs -> template_texts.serenity_js
    DreamTest -> template_texts.dream_test
  }
}

/// A text of a template for a stack: its name, the names of its settings,
/// and its name as a Gleam module.
fn for_stack(text: String, stack: String) -> String {
  text
  |> string.replace("@@STACK@@_", stacks.setting(stack, ""))
  |> string.replace("@@module@@", string.replace(stack, "-", "_"))
  |> string.replace("@@stack@@", stack)
}
