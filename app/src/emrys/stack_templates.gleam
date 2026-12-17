//// The templates of a known stack (engine record 0039): the files that
//// `emrys stack new` writes, and the block of its settings. Only the files of
//// a template know its test tool: the core knows its name.

import emrys/paths.{type Paths}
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
const settings_file = "settings.toml"

/// The name of the file of the prompt, after the name of the stack.
pub fn prompt(stack: String) -> String {
  "tools/adapters/" <> stack <> ".md"
}

/// A new stack: its name, and the folder of its specification project, from
/// the root.
pub type New {
  New(stack: String, folder: String)
}

/// The folder of the project of a stack, when a person gives none.
pub fn default_folder(stack: String) -> String {
  "specs/" <> stack
}

/// The files of the template for a stack, by their path from the root, in
/// the order of their paths. "@@date@@" is the date of today.
pub fn files(
  template: Template,
  new: New,
  places: Paths,
  today: String,
) -> List(#(String, String)) {
  texts(template)
  |> list.filter(fn(file) { file.0 != settings_file })
  |> list.map(fn(file) {
    #(
      for_stack(file.0, new, places),
      for_stack(file.1, new, places) |> string.replace("@@date@@", today),
    )
  })
}

/// The table of the stack in the settings, below its notes.
pub fn settings(template: Template, new: New, places: Paths) -> String {
  case list.key_find(texts(template), settings_file) {
    Ok(text) -> for_stack(text, new, places)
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

/// A text of a template for a stack: the folders of emrys (engine record
/// 0046), the name of the stack, its name as a Gleam module, and the folder
/// of its project. That folder comes last: it stays as the person gave it.
fn for_stack(text: String, new: New, places: Paths) -> String {
  let New(stack:, folder:) = new
  paths.in_text(places, text)
  |> string.replace(default_folder("@@stack@@"), "@@folder@@")
  |> string.replace("@@module@@", string.replace(stack, "-", "_"))
  |> string.replace("@@stack@@", stack)
  |> string.replace("@@folder@@", folder)
}
