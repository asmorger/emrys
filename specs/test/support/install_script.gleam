//// Runs install.sh of the release, build/release/install.sh (client record
//// 0007), in a new home, as a person runs it, and then a new shell. The
//// program of each system is the release file behind a small script, so that
//// the gate builds no program. Build it first: node tools/bundle

import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import shellout
import simplifile
import support/terminal.{type Terminal, Terminal, version_of_app}

/// Where ~/.local/bin is on the path of the person before the install.
pub type OnThePath {
  /// It is not on the path.
  NotOnThePath
  /// It is on the path already.
  OnThePath
  /// It is on the path, after a folder with an emrys of npm, which answers
  /// "emrys 0.6.0".
  AfterNpm
}

/// Where a run of install.sh downloads from.
pub type Download {
  /// A folder with the program of each system.
  Programs
  /// A folder with no program: the download fails.
  NoPrograms
}

/// What a run of install.sh left.
pub type Installed {
  Installed(
    /// Each run of the script, in order.
    runs: List(Terminal),
    /// The home of the person, to name the files in a test.
    home: String,
    /// The text of each start file of a shell that exists after the runs.
    start_files: List(#(String, String)),
    /// ~/.local/bin/emrys exists.
    installed: Bool,
    /// The emrys of npm still exists, when there was one.
    npm_kept: Bool,
    /// The script started sudo.
    sudo: Bool,
    /// emrys, with the words of `then`, in a new login shell of the same
    /// kind, for zsh and bash.
    new_shell: Option(Terminal),
  )
}

/// The line that install.sh adds to the start file of zsh or bash.
pub const line = "export PATH=\"$HOME/.local/bin:$PATH\""

/// The start files of a shell that install.sh can write, from the home.
pub const start_files = [
  ".zshrc", ".bashrc", ".bash_profile", ".config/fish/conf.d/emrys.fish",
]

/// Run install.sh `runs` times for a person whose login shell is `shell`
/// ("zsh", "bash", or another name), then `emrys <then>` in a new shell.
pub fn install_sh(
  shell: String,
  on_the_path: OnThePath,
  runs: Int,
  then: List(String),
) -> Installed {
  install_runs(shell, on_the_path, list.repeat(Programs, runs), then)
}

/// Run install.sh one time for each download, in order, then `emrys <then>`
/// in a new shell.
pub fn install_runs(
  shell: String,
  on_the_path: OnThePath,
  downloads: List(Download),
  then: List(String),
) -> Installed {
  let home = new_folder()
  let tools = home <> "/../" <> name_of(home) <> "-tools"
  let assert Ok(Nil) = simplifile.create_directory_all(tools <> "/download")
  let assert Ok(Nil) = simplifile.create_directory_all(tools <> "/npm")
  let assert Ok(Nil) = simplifile.create_directory_all(tools <> "/bin")
  let assert Ok(Nil) = simplifile.create_directory_all(tools <> "/empty")
  stand_in_programs(tools <> "/download")
  // A sudo that leaves a mark, and an emrys of npm.
  executable(
    tools <> "/bin/sudo",
    "#!/bin/sh\ntouch '" <> tools <> "/sudo-was-run'\nexit 1\n",
  )
  executable(tools <> "/npm/emrys", "#!/bin/sh\necho 'emrys 0.6.0'\n")
  let system = tools <> "/bin:/usr/bin:/bin"
  let path = case on_the_path {
    NotOnThePath -> system
    OnThePath -> home <> "/.local/bin:" <> system
    AfterNpm -> tools <> "/npm:" <> home <> "/.local/bin:" <> system
  }
  let shell_path = case shell {
    "zsh" | "bash" -> program_path(shell)
    other -> "/bin/" <> other
  }
  let script = "../build/release/install.sh"
  let assert Ok(script) = absolute(script)
  let done =
    list.map(downloads, fn(download) {
      let from = case download {
        Programs -> tools <> "/download"
        NoPrograms -> tools <> "/empty"
      }
      run("env", [
        "-i",
        "HOME=" <> home,
        "PATH=" <> path,
        "SHELL=" <> shell_path,
        "EMRYS_DOWNLOAD=file://" <> from,
        "sh",
        script,
      ])
    })
  let written =
    list.filter_map(start_files, fn(file) {
      case simplifile.read(home <> "/" <> file) {
        Ok(text) -> Ok(#(file, text))
        Error(_) -> Error(Nil)
      }
    })
  let new_shell = case shell {
    "zsh" | "bash" ->
      Some(
        run("env", [
          "-i",
          "HOME=" <> home,
          "PATH=" <> path,
          "TERM=dumb",
          shell_path,
          "-l",
          "-i",
          "-c",
          string.join(["emrys", ..then], " "),
        ]),
      )
    _ -> None
  }
  let installed =
    Installed(
      runs: done,
      home:,
      start_files: written,
      installed: simplifile.is_file(home <> "/.local/bin/emrys") == Ok(True),
      npm_kept: simplifile.is_file(tools <> "/npm/emrys") == Ok(True),
      sudo: simplifile.is_file(tools <> "/sudo-was-run") == Ok(True),
      new_shell:,
    )
  let _ = simplifile.delete(home)
  let _ = simplifile.delete(tools)
  installed
}

/// The system and the processor, as install.sh names them: "macOS (arm64)"
/// or "Linux (x64)".
pub fn system_name() -> String {
  let assert Ok(words) =
    shellout.command(run: "uname", with: ["-s", "-m"], in: ".", opt: [])
  case string.split(string.trim(words), " ") {
    ["Darwin", "arm64"] -> "macOS (arm64)"
    ["Darwin", _] -> "macOS (x64)"
    _ -> "Linux (x64)"
  }
}

/// How many times the start file holds the line.
pub fn lines_in(installed: Installed, file: String) -> Int {
  case list.key_find(installed.start_files, file) {
    Ok(text) -> list.length(string.split(text, line)) - 1
    Error(Nil) -> 0
  }
}

/// The program of each system, gzipped, as install.sh downloads it: the
/// release file, run by the Node of the test with its absolute path, so that
/// the path of the person needs no Node.
fn stand_in_programs(folder: String) -> Nil {
  let version = version_of_app()
  let assert Ok(release) =
    absolute("../build/release/emrys-v" <> version <> ".mjs")
  let program = folder <> "/emrys"
  executable(
    program,
    "#!/bin/sh\nexec '"
      <> program_path("node")
      <> "' '"
      <> release
      <> "' \"$@\"\n",
  )
  list.each(["macos-arm64", "macos-x64", "linux-x64"], fn(system) {
    let gz = folder <> "/emrys-v" <> version <> "-" <> system <> ".gz"
    let assert Ok(_) =
      shellout.command(
        run: "sh",
        with: ["-c", "gzip -c '" <> program <> "' > '" <> gz <> "'"],
        in: ".",
        opt: [],
      )
    Nil
  })
}

fn executable(path: String, text: String) -> Nil {
  let assert Ok(Nil) = simplifile.write(to: path, contents: text)
  let assert Ok(Nil) = simplifile.set_permissions_octal(path, 0o755)
  Nil
}

fn program_path(name: String) -> String {
  let assert Ok(path) =
    shellout.command(
      run: "sh",
      with: ["-c", "command -v " <> name],
      in: ".",
      opt: [],
    )
  string.trim(path)
}

fn absolute(path: String) -> Result(String, Nil) {
  case simplifile.current_directory() {
    Ok(here) -> Ok(here <> "/" <> path)
    Error(_) -> Error(Nil)
  }
}

fn run(program: String, words: List(String)) -> Terminal {
  case shellout.command(run: program, with: words, in: ".", opt: []) {
    Ok(output) -> Terminal(output:, exit_code: 0)
    Error(#(exit_code, output)) -> Terminal(output:, exit_code:)
  }
}

fn name_of(path: String) -> String {
  string.split(path, "/")
  |> list.last
  |> option.from_result
  |> option.unwrap("")
}

fn new_folder() -> String {
  let path = temporary_folder()
  let assert Ok(Nil) = simplifile.create_directory_all(path)
  path
}

@external(erlang, "terminal_ffi", "new_folder")
fn temporary_folder() -> String
