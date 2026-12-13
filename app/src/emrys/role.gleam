//// The role of the person at the computer (engine record 0035): a fact of the
//// person, in one file of their home, and not of the repository. With no
//// file, the role is developer.

import emrys/files.{type Files}
import emrys/report.{Done, Failed, Field, Warned}
import gleam/string

pub type Role {
  Developer
  ProductOwner
}

/// Where the role of the person comes from.
pub type Source {
  /// The file names it.
  Set
  /// There is no file.
  Default
  /// The file holds a word that is not a role: the role is the default.
  NotARole(word: String)
}

/// The file of the role, from the home of the person.
pub const file = ".config/emrys/role"

/// The words of the roles, as `emrys role` takes them.
pub const words = ["product-owner", "developer"]

/// The role of the person, and where it comes from.
pub fn read(files: Files) -> #(Role, Source) {
  case files.read(path(files)) {
    Error(Nil) -> #(Developer, Default)
    Ok(text) ->
      case parse(string.trim(text)) {
        Ok(role) -> #(role, Set)
        Error(Nil) -> #(Developer, NotARole(string.trim(text)))
      }
  }
}

/// The role of the person.
pub fn of(files: Files) -> Role {
  read(files).0
}

pub fn parse(word: String) -> Result(Role, Nil) {
  case word {
    "product-owner" -> Ok(ProductOwner)
    "developer" -> Ok(Developer)
    _ -> Error(Nil)
  }
}

pub fn word(role: Role) -> String {
  case role {
    ProductOwner -> "product-owner"
    Developer -> "developer"
  }
}

/// The name of the role in a sentence.
pub fn name(role: Role) -> String {
  case role {
    ProductOwner -> "Product Owner"
    Developer -> "developer"
  }
}

/// `emrys role`: what the role is, and where it comes from.
pub fn shown(files: Files) -> List(report.Said) {
  case read(files) {
    #(role, Set) -> [
      Field("role", name(role) <> ", set in ~/" <> file),
    ]
    #(role, Default) -> [
      Field(
        "role",
        name(role) <> ", the default: ~/" <> file <> " does not exist",
      ),
      report.Text(
        "Set it with: emrys role product-owner, or emrys role developer",
      ),
    ]
    #(role, NotARole(word)) -> [
      Field("role", name(role) <> ", the default"),
      Warned(
        "~/"
        <> file
        <> " holds \""
        <> word
        <> "\", which is not a role. Set it with: emrys role product-owner, or emrys role developer",
      ),
    ]
  }
}

/// `emrys role <word>`: write the role into the file of the home.
pub fn set(
  files: Files,
  role: Role,
) -> Result(List(report.Said), List(report.Said)) {
  case files.write(path(files), word(role) <> "\n") {
    Ok(Nil) -> Ok([Done("the role is " <> name(role) <> ", in ~/" <> file)])
    Error(Nil) -> Error([Failed("could not write ~/" <> file)])
  }
}

fn path(files: Files) -> String {
  trim_slash(files.home()) <> "/" <> file
}

fn trim_slash(path: String) -> String {
  case string.ends_with(path, "/") && path != "/" {
    True -> trim_slash(string.drop_end(path, 1))
    False -> path
  }
}
