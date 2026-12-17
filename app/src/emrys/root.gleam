//// The root of the repository: the nearest folder, from the current one
//// upward, that holds the Feature Map (feature record check/0003).

import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// What to put before a path from the root: "", "../", "../../" and so on.
/// "current" is the current folder, with the separators of any system, and
/// "has_map" says if the map is there with this before its path.
pub fn prefix(current: String, has_map: fn(String) -> Bool) -> String {
  candidates(current) |> list.find(has_map) |> result.unwrap("")
}

/// A path from the root, as a path from the current folder. An absolute path
/// stays as it is.
pub fn from_current(prefix: String, path: String) -> String {
  case string.starts_with(path, "/") || string.contains(path, ":") {
    True -> path
    False -> prefix <> path
  }
}

/// A path that was found from the current folder, as a path from the root:
/// the opposite of `from_current`. An absolute path stays as it is (engine
/// record 0025).
pub fn to_root(prefix: String, path: String) -> String {
  case string.starts_with(path, "/") || string.contains(path, ":") {
    True -> path
    False -> string.drop_start(path, string.length(prefix))
  }
}

/// The folder of a file, which a write creates first. A file in the current
/// folder has none to create: "" is not a folder, and Windows refuses to
/// create "/".
pub fn folder_of(path: String) -> Option(String) {
  let folder =
    string.split(path, "/")
    |> list.reverse
    |> list.drop(1)
    |> list.reverse
    |> string.join("/")
  case folder {
    "" -> None
    _ -> Some(folder)
  }
}

fn candidates(current: String) -> List(String) {
  let folders =
    string.replace(current, "\\", "/")
    |> string.split("/")
    |> list.filter(fn(folder) { folder != "" })
  [
    "",
    ..list.index_map(folders, fn(_, index) { string.repeat("../", index + 1) })
  ]
}
