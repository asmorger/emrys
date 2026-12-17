//// The places of the three folders of emrys: docs, templates and tools.
//// They are at the root, or where the table "[paths]" of emrys.toml puts
//// them. Only this module makes a path of one of the three folders (engine
//// record 0046).

import emrys/files.{type Files}
import emrys/settings.{type MovedFolder, type Settings, Docs, Templates, Tools}
import gleam/list
import gleam/result
import gleam/string

/// The folder of each of the three, as a path from the root. Only `at_root`,
/// `of` and `read` make one.
pub opaque type Paths {
  Paths(docs: String, templates: String, tools: String)
}

/// The three folders at the root, with their own names.
pub fn at_root() -> Paths {
  Paths(
    docs: settings.folder_name(Docs),
    templates: settings.folder_name(Templates),
    tools: settings.folder_name(Tools),
  )
}

/// The places that the settings give: a folder with no setting is at the
/// root.
pub fn of(env: Settings) -> Paths {
  let place = fn(folder) {
    settings.moved(env, folder)
    |> result.unwrap(settings.folder_name(folder))
  }
  Paths(docs: place(Docs), templates: place(Templates), tools: place(Tools))
}

/// The places of the repository.
pub fn read(files: Files) -> Paths {
  of(settings.read(files))
}

/// A path in the folder of the documents: `docs(paths, "briefs")` is
/// "docs/briefs" at the root.
pub fn docs(paths: Paths, rest: String) -> String {
  paths.docs <> "/" <> rest
}

/// A path in the folder of the templates.
pub fn templates(paths: Paths, rest: String) -> String {
  paths.templates <> "/" <> rest
}

/// A path in the folder of the tools.
pub fn tools(paths: Paths, rest: String) -> String {
  paths.tools <> "/" <> rest
}

/// The parts of a path below the folder of the documents:
/// "docs/records/engine/1.md" gives ["records", "engine", "1.md"]. An error
/// for a path that is not in that folder.
pub fn below_docs(paths: Paths, path: String) -> Result(List(String), Nil) {
  let folder = paths.docs <> "/"
  case string.starts_with(path, folder) {
    True ->
      Ok(string.split(string.drop_start(path, string.length(folder)), "/"))
    False -> Error(Nil)
  }
}

/// Each folder that is not at its place of the root: its name, and where it
/// is.
pub fn moved(paths: Paths) -> List(#(String, String)) {
  [
    #(Docs, paths.docs),
    #(Templates, paths.templates),
    #(Tools, paths.tools),
  ]
  |> list.filter_map(fn(pair: #(MovedFolder, String)) {
    let name = settings.folder_name(pair.0)
    case pair.1 == name {
      True -> Error(Nil)
      False -> Ok(#(name, pair.1))
    }
  })
}

/// A text of a template of emrys, which names the folders by their names at
/// the root, with the places of this repository: "tools/adapters/x" becomes
/// "<tools>/adapters/x". A name counts only at the start of a path.
pub fn in_text(paths: Paths, text: String) -> String {
  text
  |> replace_folder("tools/adapters/", paths.tools <> "/adapters/")
  |> replace_folder("docs/records/", paths.docs <> "/records/")
}

fn replace_folder(text: String, name: String, place: String) -> String {
  case name == place {
    True -> text
    False -> string.replace(text, name, place)
  }
}
