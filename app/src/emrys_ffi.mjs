import { readSync, rmdirSync, writeSync } from "node:fs";
import { homedir } from "node:os";
import { Error, Ok } from "./gleam.mjs";

// Set the exit code and let Node end by itself, so that the output is written first.
export function exit(code) {
  process.exitCode = code;
}

// The home folder of the person, with "/" between its folders.
export function home() {
  return homedir().replaceAll("\\", "/");
}

// Remove a folder only when it is empty: rmdirSync with no option "recursive"
// refuses a folder that holds a file (engine record 0025).
export function removeFolder(path) {
  try {
    rmdirSync(path);
    return new Ok(undefined);
  } catch {
    return new Error(undefined);
  }
}

// A person is at a terminal when the standard input is one (client record 0005).
export function terminal() {
  return process.stdin.isTTY === true;
}

// Print the text, and read one line from the standard input with a blocking
// read, so that the core stays synchronous (client record 0005). A read of 0
// bytes (Ctrl-D) is the end of input.
export function ask(text) {
  writeSync(1, text);
  const buffer = Buffer.alloc(1);
  const bytes = [];
  for (;;) {
    let count;
    try {
      count = readSync(0, buffer, 0, 1, null);
    } catch (fault) {
      if (fault.code === "EAGAIN") continue;
      if (fault.code === "EOF") return endOfInput();
      throw fault;
    }
    if (count === 0) {
      return bytes.length === 0 ? endOfInput() : new Ok(line(bytes));
    }
    if (buffer[0] === 0x0a) return new Ok(line(bytes));
    bytes.push(buffer[0]);
  }
}

// The terminal does not end the line of Ctrl-D: end it, for the next text.
function endOfInput() {
  writeSync(1, "\n");
  return new Error(undefined);
}

function line(bytes) {
  return Buffer.from(bytes).toString("utf8").replace(/\r$/, "");
}
