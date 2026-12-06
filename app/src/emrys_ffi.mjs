// Set the exit code and let Node end by itself, so that the output is written first.
export function exit(code) {
  process.exitCode = code;
}
