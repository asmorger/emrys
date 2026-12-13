// The commands of emrys that a view names: each "emrys <words>" in the label of a step or a relation
// is compared with the forms that `emrys help` prints, from the Node build. The usage of the product
// states the forms, so this file keeps no list of commands.
//   - the literal words of the form come first, in its order;
//   - each <placeholder> that is not in [ ] takes one word, or the rest of the label when it is
//     the last one; a word that starts with "--" never fills it;
//   - a word in [ ] may be left out; "[name ...]" is one or more words.
// The text of a label ends at a comma: "code, then emrys brief close <name>".
import { join, sep } from "node:path";

export async function forms(built) {
  const url = (path) => new URL(`file://${path.split(sep).join("/")}`).href;
  const { toList } = await import(url(join(built, "prelude.mjs")));
  const { Files } = await import(url(join(built, "emrys", "emrys", "files.mjs")));
  const cli = await import(url(join(built, "emrys", "emrys", "cli.mjs")));
  const none = () => ({ isOk: () => false });
  const files = new Files(none, () => toList([]), none, () => false, () => "", none, none, none, none, none, () => "/home/gate", () => "/home/gate/repository", () => false, none);
  const text = cli.run(toList(["help"]), files).text;
  return text
    .split("\n")
    .filter((line) => line.startsWith("  emrys "))
    .map((line) => line.trim().split(/\s{2,}/)[0].split(" ").slice(1));
}

// The commands that a label names: the words after each "emrys ", up to a comma or the end.
export function named(label) {
  const found = [];
  const re = /(?:^|\s)emrys\s+([^,]+)/g;
  let m;
  while ((m = re.exec(label)) !== null) found.push(m[1].trim().split(/\s+/));
  return found;
}

// Whether the words fit the form. The words of an optional part may be left out.
export function fits(words, form) {
  const go = (w, f) => {
    if (f.length === 0) return w.length === 0;
    const [token, ...rest] = f;
    if (token.startsWith("[")) {
      const inner = token.replace(/^\[|\]$/g, "");
      // "[name ...]": the last placeholder takes the rest of the label.
      const parts = inner.split(" ").filter((p) => p && p !== "...");
      return go(w, rest) || go(w, [...parts.map(required), ...rest]);
    }
    if (token.startsWith("<")) {
      if (w.length === 0 || w[0].startsWith("--")) return false;
      if (rest.length === 0) return !w.some((x) => x.startsWith("--"));
      for (let n = 1; n <= w.length; n++) {
        if (w.slice(0, n).some((x) => x.startsWith("--"))) break;
        if (go(w.slice(n), rest)) return true;
      }
      return false;
    }
    return w[0] === token && go(w.slice(1), rest);
  };
  return go(words, joined(form));
}

const required = (word) => (word.startsWith("<") || word.startsWith("--") ? word : `<${word}>`);

// "[name", "...]" and "[file", "...]" are one optional part.
function joined(form) {
  const out = [];
  for (const word of form) {
    const last = out.at(-1);
    if (last && last.startsWith("[") && !last.endsWith("]")) out[out.length - 1] = `${last} ${word}`;
    else out.push(word);
  }
  return out;
}
