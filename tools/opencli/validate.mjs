// Validates an OpenCLI document, read from standard input, with the schema of
// spectreconsole/open-cli at commit 2118553 (tools/opencli/schema.json; engine
// record 0018). Prints "valid", or each fault, and exits with 0 or 1.
//   node app/bin/emrys.mjs help --json | node tools/opencli/validate.mjs
// The schema has a pattern for an e-mail address (".+\@.+\..+") that is not
// valid in the unicode mode of ajv, so that mode is off. The format "uri" is
// not checked: ajv-formats is not installed, and emrys gives no URI.
import Ajv2020 from "ajv/dist/2020.js";
import { readFileSync } from "node:fs";

const schema = JSON.parse(readFileSync(new URL("./schema.json", import.meta.url), "utf8"));
const ajv = new Ajv2020({ strict: false, unicodeRegExp: false, logger: false });
const validate = ajv.compile(schema);

let document;
try {
  document = JSON.parse(readFileSync(0, "utf8"));
} catch (error) {
  console.log(`not JSON: ${error.message}`);
  process.exit(1);
}
if (validate(document)) {
  console.log("valid");
} else {
  for (const fault of validate.errors) console.log(`${fault.instancePath || "/"} ${fault.message}`);
  process.exit(1);
}
