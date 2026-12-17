//// The files of the templates of a stack, by their path from the folder of
//// the template. Written by node tools/stack-templates from templates/stacks/
//// (engine record 0039): do not change this file, change the files and run the
//// tool.

/// templates/stacks/bobcat
pub const bobcat = [
  #(
    "docs/records/@@stack@@/0001-bobcat-specifications.md",
    "# 0001. The specifications of @@stack@@ are Bobcat specifications on xUnit v3

Status: proposed
Date: @@date@@
Level: @@stack@@
Superseded by:

## Decision or non-goal
The specifications of the stack @@stack@@ are Bobcat specifications on xUnit v3, in the
project in `specs/@@stack@@`, in files `*Specs.cs`. A class of specifications carries its
feature id as a trait: `[Trait(\"feature\", \"<id>\")]`. A pending specification is
`[Fact(Skip = \"pending\", DisplayName = \"<sentence>\")]` with an empty body. xUnit skips
it. A Bobcat specification with the lifecycle Acceptance that fails is pending too: xUnit
skips it, and no code makes it pass yet. So is `[BobcatSpec(Pending = true)]`. The adapter is `tools/adapters/@@stack@@.cs`, a .NET file-based
app, and the HTML page of Bobcat is the report for a person.

## Reason
emrys wrote this record from its template bobcat. The template is on xUnit v3: a trait or
a category is the only filter that the four runners of Bobcat share. The adapter is in C#,
the language of the stack, so it needs no other program.

## Consequences
A developer of @@stack@@ needs the .NET 10 SDK. `emrys stack install @@stack@@` restores
the Bobcat tool and the packages. A team on TUnit, NUnit or MSTest changes the adapter: it
belongs to the team, and emrys does not update it. The architect accepts this record.
",
  ),
  #(
    "settings.toml",
    "# The stack @@stack@@: Bobcat specifications on xUnit v3, from the template bobcat of emrys. Its
# record is in docs/records/@@stack@@, and tools/adapters/@@stack@@.md says how to create its project.
[[stacks]]
name = '@@stack@@'
folder = 'specs/@@stack@@'
spec_files = '*Specs.cs'
feature_id = 'Trait(\"feature\", \"{id}\")'
adapter = 'dotnet run tools/adapters/@@stack@@.cs --'
install = 'dotnet run tools/adapters/@@stack@@.cs -- install'
",
  ),
  #(
    "specs/@@stack@@/ExampleSpecs.cs",
    "using Xunit;

namespace Specifications;

// An example of a pending specification of the stack @@stack@@, from the template bobcat of emrys.
// It carries the feature id \"example\". Give it the id of a feature of docs/feature-map.yml, or
// delete this file when the stack has its first specification.
[Trait(\"feature\", \"example\")]
public class ExampleSpecs
{
    [Fact(Skip = \"pending\", DisplayName = \"An example: the Product Owner reads this sentence before the code exists\")]
    public void an_example() { }
}
",
  ),
  #(
    "tools/adapters/@@stack@@.cs",
    "// The test adapter of emrys for the stack @@stack@@: Bobcat specifications on xUnit v3, in
// specs/@@stack@@. emrys wrote it from the template bobcat. It belongs to the team now: emrys does
// not update it. It is a .NET file-based app, and emrys starts it from the repository root:
//   dotnet run tools/adapters/@@stack@@.cs -- results <feature>
//     One line for each specification of the feature: passed, failed or pending, a tab, and its
//     sentence. xUnit skips a stub (Skip = \"pending\") and a failing Acceptance specification of
//     Bobcat: both are pending, because no code makes them pass yet.
//   dotnet run tools/adapters/@@stack@@.cs -- render <feature> pending|all|tests
//     The pending specifications, or all of them, as Markdown. \"tests\" prints nothing: this stack
//     has only specifications.
//   dotnet run tools/adapters/@@stack@@.cs -- report [feature]
//     Runs the specifications, writes the HTML page of Bobcat, and prints \"feature\" or \"all\", a
//     tab, and its path.
//   dotnet run tools/adapters/@@stack@@.cs -- install
//     Restores the tools of the manifest (dotnet tool restore) and the packages of the project.
// A specification carries its feature id as the trait [Trait(\"feature\", \"<id>\")]. The adapter
// runs only the specifications of the feature, and reads the CTRF report of xUnit.
// Exit 0 when the specifications ran, whatever their results. Exit 1 when they could not run.
using System.Diagnostics;
using System.Text.Json;

const string Project = \"specs/@@stack@@\";
const string Folder = \"specs/@@stack@@/TestResults/emrys\";

var words = args;
if (words.Length == 0) Stop(2, Use());
switch (words[0])
{
    case \"install\":
        Install();
        return 0;
    case \"results\" when words.Length == 2:
        foreach (var spec in Run(words[1]))
            Console.WriteLine($\"{spec.Result}\\t{spec.Sentence}\");
        return 0;
    case \"render\" when words.Length == 3 && words[2] is \"pending\" or \"all\" or \"tests\":
        if (words[2] != \"tests\") Render(Run(words[1]), words[2] == \"all\");
        return 0;
    case \"report\" when words.Length <= 2:
        Report(words.Length == 2 ? words[1] : null);
        return 0;
    default:
        Stop(2, Use());
        return 2;
}

// Runs the specifications that carry the feature id, or all of them with no id, and reads the CTRF
// report. Bobcat writes its JSON results to the folder that BOBCAT_RESULTS names.
static List<Spec> Run(string? feature, string? bobcat = null)
{
    var ctrf = Path.GetFullPath(Path.Combine(Folder, \"ctrf.json\"));
    if (File.Exists(ctrf)) File.Delete(ctrf);
    var arguments = new List<string> { \"test\", \"--project\", Project };
    if (feature != null) arguments.AddRange([\"--filter-trait\", $\"feature={feature}\"]);
    arguments.AddRange([
        \"--report-xunit-ctrf\", \"--report-xunit-ctrf-filename\", \"ctrf.json\",
        \"--results-directory\", Path.GetFullPath(Folder),
    ]);
    var environment = new Dictionary<string, string>();
    if (bobcat != null) environment[\"BOBCAT_RESULTS\"] = Path.GetFullPath(bobcat);
    // A failing specification or a run with no specification ends with a code that is not 0: the
    // report says that the specifications ran.
    Start(\"dotnet\", arguments, environment);
    if (!File.Exists(ctrf)) Stop(1, \"@@stack@@ adapter: the specifications did not run. Try: dotnet test --project specs/@@stack@@\");
    using var report = JsonDocument.Parse(File.ReadAllText(ctrf));
    var specs = new List<Spec>();
    foreach (var test in report.RootElement.GetProperty(\"results\").GetProperty(\"tests\").EnumerateArray())
    {
        var status = test.GetProperty(\"status\").GetString();
        var result = status switch { \"passed\" => \"passed\", \"skipped\" or \"pending\" => \"pending\", _ => \"failed\" };
        var name = test.GetProperty(\"name\").GetString() ?? \"\";
        var type = Extra(test, \"type\");
        var method = Extra(test, \"method\");
        // With no DisplayName, xUnit names a test by its class and method.
        var sentence = name == $\"{type}.{method}\" ? method.Replace('_', ' ') : name;
        var group = type.Contains('.') ? type[(type.LastIndexOf('.') + 1)..] : type;
        var line = test.TryGetProperty(\"line\", out var at) ? at.GetInt32() : 0;
        specs.Add(new Spec(result, sentence, group, line));
    }
    // xUnit runs the classes at the same time: the order of the file is the order of the answer.
    return specs.OrderBy(s => s.Group, StringComparer.Ordinal).ThenBy(s => s.Line).ToList();
}

static string Extra(JsonElement test, string name) =>
    test.TryGetProperty(\"extra\", out var extra) && extra.TryGetProperty(name, out var value)
        ? value.GetString() ?? \"\"
        : \"\";

static void Render(List<Spec> specs, bool all)
{
    foreach (var group in specs.Where(s => all || s.Result == \"pending\").GroupBy(s => s.Group))
    {
        Console.WriteLine($\"## @@stack@@: {group.Key}\\n\");
        foreach (var spec in group)
            Console.WriteLine($\"- {spec.Sentence}{(all && spec.Result == \"pending\" ? \" (pending)\" : \"\")}\");
        Console.WriteLine();
    }
}

// The HTML page of Bobcat for the run. The folder TestResults is ignored by git.
static void Report(string? feature)
{
    var bobcat = Path.Combine(Folder, \"bobcat\");
    if (Directory.Exists(bobcat)) Directory.Delete(bobcat, true);
    var page = Path.Combine(Folder, $\"{feature ?? \"all\"}.html\");
    if (File.Exists(page)) File.Delete(page);
    Run(feature, bobcat);
    Start(\"dotnet\", [\"bobcat\", \"results-html\", Path.GetFullPath(bobcat), \"--out\", Path.GetFullPath(page)], []);
    if (!File.Exists(page)) Stop(1, \"@@stack@@ adapter: Bobcat wrote no page. Try: dotnet tool restore\");
    Console.WriteLine($\"{(feature == null ? \"all\" : \"feature\")}\\t{page.Replace('\\\\', '/')}\");
}

static void Install()
{
    if (Start(\"dotnet\", [\"tool\", \"restore\"], []) != 0) Stop(1, \"@@stack@@ adapter: dotnet tool restore failed.\");
    if (Start(\"dotnet\", [\"restore\", Project], []) != 0)
        Stop(1, \"@@stack@@ adapter: dotnet restore specs/@@stack@@ failed. Does the project exist? See tools/adapters/@@stack@@.md.\");
    Console.WriteLine(\"The tools and the packages of @@stack@@ are installed.\");
}

// Starts a program and waits. What it prints goes to the error stream, so that only the answer of
// the adapter is on the standard output.
static int Start(string program, List<string> arguments, Dictionary<string, string> environment)
{
    var start = new ProcessStartInfo(program) { RedirectStandardOutput = true, UseShellExecute = false };
    foreach (var argument in arguments) start.ArgumentList.Add(argument);
    foreach (var (name, value) in environment) start.Environment[name] = value;
    using var process = Process.Start(start)!;
    process.OutputDataReceived += (_, line) => { if (line.Data != null) Console.Error.WriteLine(line.Data); };
    process.BeginOutputReadLine();
    process.WaitForExit();
    return process.ExitCode;
}

static string Use() =>
    \"Use: dotnet run tools/adapters/@@stack@@.cs -- results <feature> | render <feature> pending|all|tests | report [feature] | install\";

static void Stop(int code, string text)
{
    Console.Error.WriteLine(text);
    Environment.Exit(code);
}

record Spec(string Result, string Sentence, string Group, int Line);
",
  ),
  #(
    "tools/adapters/@@stack@@.md",
    "# Create the Bobcat specification project of the stack @@stack@@

You are an agent. emrys wrote the adapter of the stack @@stack@@, its record and one example
specification. Create the specification project that they need. In
`tools/adapters/@@stack@@.cs` and in the settings of @@stack@@ in `emrys.toml`, change only
the folder of the project, and only as the next part says.

Read `docs/records/@@stack@@/0001-bobcat-specifications.md` first. It says how a
specification carries its feature id, and how a pending specification is written.

## Follow the conventions of the project

Do this before you create a file.

1. Look at how the repository keeps its tests: the folders, the names of the projects and of the namespaces, and
   the place of the versions of the packages. Follow what you find, also when a name below is
   different. With no convention, use the names below. With two, ask the person.
2. The specification project is in `specs/@@stack@@`. If that is not the
   folder `@@stack@@` in `specs`, a person gave it with `--folder`: keep it. If the tests of the repository are in another place, move the project
   to a folder that follows them, for example `backend/tests/specs/Project.Specs`. Do not use a folder
   with the name `bin`, `obj`, `dist`, `reports`, `test-results` or `node_modules`: emrys reads
   no specification there.
3. After a move, the same folder must be in each of these places:
   - `folder` of @@stack@@ in `emrys.toml`;
   - the adapter, `tools/adapters/@@stack@@.cs`;
   - the record, `docs/records/@@stack@@/0001-bobcat-specifications.md`;
   - the example: move its file;
   - the ignored folders below.

A convention does not change the form of the feature id, the form of a pending specification, or
the folder of the report in the project: the adapter needs them.

## What exists

- `tools/adapters/@@stack@@.cs`: the adapter. It runs `dotnet test --project specs/@@stack@@`.
- `specs/@@stack@@/ExampleSpecs.cs`: one pending specification.
- `docs/records/@@stack@@/0001-bobcat-specifications.md`: the record of the stack.

## What you create

The versions below are the versions that emrys tested. Use them.

1. The .NET 10 SDK must be on the computer: `dotnet --version` gives 10 or later. If not,
   stop and tell the person. Do not install it.
2. `global.json` at the repository root, with the test runner of Microsoft.Testing.Platform.
   If the file exists, add only the key `test`:

   ```json
   { \"test\": { \"runner\": \"Microsoft.Testing.Platform\" } }
   ```

3. The project `specs/@@stack@@/Specifications.csproj`. It must be the only project file in
   `specs/@@stack@@`:

   ```xml
   <Project Sdk=\"Microsoft.NET.Sdk\">
     <PropertyGroup>
       <TargetFramework>net10.0</TargetFramework>
       <OutputType>Exe</OutputType>
       <Nullable>enable</Nullable>
       <ImplicitUsings>enable</ImplicitUsings>
       <UseMicrosoftTestingPlatformRunner>true</UseMicrosoftTestingPlatformRunner>
       <BobcatVersion>1.3.8</BobcatVersion>
     </PropertyGroup>
     <ItemGroup>
       <PackageReference Include=\"xunit.v3\" Version=\"4.0.2\" />
       <PackageReference Include=\"Microsoft.NET.Test.Sdk\" Version=\"17.14.1\" />
       <PackageReference Include=\"xunit.runner.visualstudio\" Version=\"4.0.1\" />
       <PackageReference Include=\"Bobcat\" Version=\"$(BobcatVersion)\" />
       <PackageReference Include=\"Bobcat.Generators\" Version=\"$(BobcatVersion)\" PrivateAssets=\"all\" />
       <PackageReference Include=\"Bobcat.Xunit\" Version=\"$(BobcatVersion)\" />
     </ItemGroup>
   </Project>
   ```

   Add a reference to the project of the code that the specifications call, if one exists:
   `dotnet add specs/@@stack@@ reference <path of the project>`.
4. The Bobcat tool, in the tool manifest of the repository. With no manifest, run
   `dotnet new tool-manifest` first. Then run
   `dotnet tool install Bobcat.Console --version 1.3.8`.
5. If the repository has a solution file, add the project to it:
   `dotnet sln <solution> add specs/@@stack@@/Specifications.csproj`.
6. Make git ignore the folders `bin/`, `obj/` and `TestResults/` of `specs/@@stack@@`. The
   adapter writes its reports in `specs/@@stack@@/TestResults/emrys`.

## Check

1. Run `emrys stack install @@stack@@`. It restores the tool and the packages.
2. Run `dotnet run tools/adapters/@@stack@@.cs -- results example`. It prints
   `pending`, a tab, and the sentence of the example.
3. Run `emrys ready`. The line of the @@stack@@ adapter is ok.
4. Run `emrys check`. While `docs/feature-map.yml` has no feature, it warns that the example
   waits for the first feature. That is expected: do not add a feature for it. When the map has
   a feature, the example is a fault: ask the person which id it gets, or delete it.

Tell the person what you created, and which check did not pass.
",
  ),
]

/// templates/stacks/serenity-js
pub const serenity_js = [
  #(
    "docs/records/@@stack@@/0001-serenity-js-specifications.md",
    "# 0001. The specifications of @@stack@@ are Serenity/JS specifications on Playwright Test

Status: proposed
Date: @@date@@
Level: @@stack@@
Superseded by:

## Decision or non-goal
The specifications of the stack @@stack@@ are Serenity/JS specifications on Playwright
Test, in the project in `specs/@@stack@@`, in files `*.spec.ts` in
`specs/@@stack@@/specifications`. A `describe` carries the feature id as its tag:
`describe('<title>', { tag: '@<id>' }, () => ...)`. A pending specification is
`it.fixme('<sentence>', async () => {})`, with two arguments: with one argument, it marks
the whole `describe`. The adapter is `tools/adapters/@@stack@@.ts`, and the HTML reporter of
Serenity/JS, `@serenity-js/html-reporter`, makes the report for a person.

## Reason
emrys wrote this record from its template serenity-js. The adapter is in TypeScript, the
language of the stack, and Node 22.18 or later runs it with no other tool. The HTML
reporter of Serenity/JS needs no Java. A tag on a `describe` gives each test the tag, so
`--grep` runs only the specifications of one feature.

## Consequences
A developer of @@stack@@ needs Node 22.18 or later. `emrys stack install @@stack@@`
installs the packages and the browser of Playwright. The adapter runs Playwright with the
JSON reporter for the results, and with the configuration for a report: the JSON reporter
on the command line replaces the reporters of the configuration. The adapter belongs to the team, and emrys does not update it. The architect
accepts this record.
",
  ),
  #(
    "settings.toml",
    "# The stack @@stack@@: Serenity/JS specifications on Playwright Test, from the template serenity-js of
# emrys. Its record is in docs/records/@@stack@@, and tools/adapters/@@stack@@.md says how to create
# its project.
[[stacks]]
name = '@@stack@@'
folder = 'specs/@@stack@@/specifications'
spec_files = '*.spec.ts'
feature_id = \"tag: '@{id}'\"
adapter = 'node tools/adapters/@@stack@@.ts'
install = 'node tools/adapters/@@stack@@.ts install'
",
  ),
  #(
    "specs/@@stack@@/specifications/example.spec.ts",
    "import { describe, it } from '@serenity-js/playwright-test';

// An example of a pending specification of the stack @@stack@@, from the template serenity-js of
// emrys. It carries the feature id \"example\". Give it the id of a feature of docs/feature-map.yml,
// or delete this file when the stack has its first specification.
describe('An example', { tag: '@example' }, () => {
  it.fixme('the Product Owner reads this sentence before the code exists', async () => {});
});
",
  ),
  #(
    "tools/adapters/@@stack@@.md",
    "# Create the Serenity/JS specification project of the stack @@stack@@

You are an agent. emrys wrote the adapter of the stack @@stack@@, its record and one example
specification. Create the specification project that they need. In
`tools/adapters/@@stack@@.ts` and in the settings of @@stack@@ in `emrys.toml`, change only
the folder of the project, and only as the next part says.

Read `docs/records/@@stack@@/0001-serenity-js-specifications.md` first. It says how a
specification carries its feature id, and how a pending specification is written.

## Follow the conventions of the project

Do this before you create a file.

1. Look at how the repository keeps its tests: the folders, the names of the packages, and
   the program that installs them. Follow what you find, also when a name below is
   different. With no convention, use the names below. With two, ask the person.
2. The specification project is in `specs/@@stack@@`. If that is not the
   folder `@@stack@@` in `specs`, a person gave it with `--folder`: keep it. If the tests of the repository are in another place, move the project
   to a folder that follows them, for example `frontend/tests/specs`. Do not use a folder
   with the name `bin`, `obj`, `dist`, `reports`, `test-results` or `node_modules`: emrys reads
   no specification there.
3. After a move, the same folder must be in each of these places:
   - `folder`, which ends with `/specifications`, of @@stack@@ in `emrys.toml`;
   - the adapter, `tools/adapters/@@stack@@.ts`;
   - the record, `docs/records/@@stack@@/0001-serenity-js-specifications.md`;
   - the example: move its file;
   - the ignored folders below.

A convention does not change the form of the feature id, the form of a pending specification, or
the folder of the report in the project: the adapter needs them.

The adapter installs the packages with `npm`. If the repository uses another program, such as
pnpm, stop and tell the person.

## What exists

- `tools/adapters/@@stack@@.ts`: the adapter. It runs Playwright Test in `specs/@@stack@@`.
- `specs/@@stack@@/specifications/example.spec.ts`: one pending specification.
- `docs/records/@@stack@@/0001-serenity-js-specifications.md`: the record of the stack.

## What you create

The versions below are the versions that emrys tested. Use them.

1. Node 22.18 or later must be on the computer: `node --version`. If not, stop and tell the
   person. Do not install it.
2. `specs/@@stack@@/package.json`:

   ```json
   {
     \"name\": \"@@stack@@-specifications\",
     \"private\": true,
     \"type\": \"module\",
     \"devDependencies\": {
       \"@playwright/test\": \"1.65.2\",
       \"@serenity-js/assertions\": \"3.49.1\",
       \"@serenity-js/core\": \"3.49.1\",
       \"@serenity-js/html-reporter\": \"3.49.1\",
       \"@serenity-js/playwright-test\": \"3.49.1\",
       \"@serenity-js/web\": \"3.49.1\"
     }
   }
   ```

3. `specs/@@stack@@/playwright.config.ts`. The adapter reads the report at
   `specs/@@stack@@/reports/serenity-js/index.html`: keep the folder of the HTML reporter.

   ```ts
   import { defineConfig } from '@playwright/test';
   import type { SerenityFixtures, SerenityWorkerFixtures } from '@serenity-js/playwright-test';

   export default defineConfig<SerenityFixtures, SerenityWorkerFixtures>({
     testDir: './specifications',
     reporter: [
       ['line'],
       ['@serenity-js/playwright-test', {
         crew: [['@serenity-js/html-reporter', { outputDirectory: './reports/serenity-js', specDirectory: './specifications' }]],
       }],
     ],
   });
   ```

   If the specifications open the application in a browser, add its `use: { baseURL }`, and
   a `webServer` that starts it.
4. Make git ignore the folders `node_modules/`, `reports/`, `test-results/` and
   `playwright-report/` of `specs/@@stack@@`.
5. If the repository has a `package.json` with `\"type\": \"commonjs\"`, Node cannot run the
   adapter as a module: stop and tell the person.

## Check

1. Run `emrys stack install @@stack@@`. It writes `specs/@@stack@@/package-lock.json`.
   Commit that file: the next install uses `npm ci`.
2. Run `node tools/adapters/@@stack@@.ts results example`. It prints `pending`, a tab, and
   the sentence of the example.
3. Run `emrys ready`. The line of the @@stack@@ adapter is ok.
4. Run `emrys check`. While `docs/feature-map.yml` has no feature, it warns that the example
   waits for the first feature. That is expected: do not add a feature for it. When the map has
   a feature, the example is a fault: ask the person which id it gets, or delete it.

Tell the person what you created, and which check did not pass.
",
  ),
  #(
    "tools/adapters/@@stack@@.ts",
    "// The test adapter of emrys for the stack @@stack@@: Serenity/JS specifications on Playwright Test,
// in specs/@@stack@@. emrys wrote it from the template serenity-js. It belongs to the team now:
// emrys does not update it. Node 22.18 or later runs it with no other tool, and emrys starts it
// from the repository root:
//   node tools/adapters/@@stack@@.ts results <feature>
//     One line for each specification of the feature: passed, failed or pending, a tab, and its
//     sentence. A stub, it.fixme('<sentence>', async () => {}), is pending.
//   node tools/adapters/@@stack@@.ts render <feature> pending|all|tests
//     The pending specifications, or all of them, as Markdown. \"tests\" prints nothing: this stack
//     has only specifications.
//   node tools/adapters/@@stack@@.ts report [feature]
//     Runs the specifications with the configuration of the project, whose Serenity/JS HTML
//     reporter writes the report for a person, and prints \"feature\" or \"all\", a tab, and its path.
//   node tools/adapters/@@stack@@.ts install
//     Installs the packages of the project, and the browser of Playwright.
// A describe carries the feature id as a tag: describe('<title>', { tag: '@<id>' }, () => ...).
// Exit 0 when the specifications ran, whatever their results. Exit 1 when they could not run.
import { spawnSync } from \"node:child_process\";
import { existsSync, rmSync } from \"node:fs\";
import { join, resolve } from \"node:path\";

const project = \"specs/@@stack@@\";
const page = `${project}/reports/serenity-js/index.html`;
// Node starts the command line of Playwright itself: on Windows, npx is a script.
const playwright = resolve(project, \"node_modules\", \"@playwright\", \"test\", \"cli.js\");

type Spec = { result: string; sentence: string; group: string };

const [question, feature, only] = process.argv.slice(2);
if (question === \"install\") install();
else if (question === \"results\" && feature) {
  for (const spec of run(feature)) console.log(`${spec.result}\\t${spec.sentence}`);
} else if (question === \"render\" && feature && [\"pending\", \"all\", \"tests\"].includes(only)) {
  if (only !== \"tests\") render(run(feature), only === \"all\");
} else if (question === \"report\") report(feature);
else stop(2, \"Use: node tools/adapters/@@stack@@.ts results <feature> | render <feature> pending|all|tests | report [feature] | install\");

// Runs the specifications that carry the tag of the feature, with the JSON reporter of Playwright:
// on the command line, it replaces the reporters of the configuration.
function run(id: string): Spec[] {
  if (!existsSync(playwright)) stop(1, `@@stack@@ adapter: Playwright is not installed. Run: emrys stack install @@stack@@`);
  const ran = spawnSync(process.execPath, [playwright, \"test\", ...grep(id), \"--reporter=json\", \"--pass-with-no-tests\"], {
    cwd: project,
    encoding: \"utf8\",
    stdio: [\"ignore\", \"pipe\", \"inherit\"],
    maxBuffer: 256 * 1024 * 1024,
  });
  let report;
  try {
    report = JSON.parse(ran.stdout);
  } catch {
    stop(1, `@@stack@@ adapter: the specifications did not run. Try: cd ${project} && npx playwright test`);
  }
  if ((report.errors ?? []).length > 0 && (report.suites ?? []).length === 0) {
    for (const error of report.errors) console.error(error.message ?? error);
    stop(1, `@@stack@@ adapter: the specifications did not run. Try: cd ${project} && npx playwright test`);
  }
  const specs: Spec[] = [];
  // The suites at the top are the files. A describe in a file is a group; a test with no describe
  // has the name of its file as its group.
  const walk = (suite: any, groups: string[]) => {
    for (const spec of suite.specs ?? []) {
      if (!(spec.tags ?? []).includes(id)) continue;
      const statuses = (spec.tests ?? []).map((test: any) => test.status);
      const result = statuses.every((status: string) => status === \"skipped\")
        ? \"pending\"
        : statuses.some((status: string) => status === \"unexpected\")
          ? \"failed\"
          : \"passed\";
      specs.push({ result, sentence: spec.title, group: (groups.length > 0 ? groups : [suite.title]).join(\": \") });
    }
    for (const child of suite.suites ?? []) walk(child, [...groups, child.title]);
  };
  for (const file of report.suites ?? []) walk(file, []);
  return specs;
}

// A tag is a word: @stack must not run @stack-templates.
function grep(id: string): string[] {
  return [\"--grep\", `@${id.replace(/[.*+?^${}()|[\\]\\\\]/g, \"\\\\$&\")}(?![\\\\w-])`];
}

function render(specs: Spec[], all: boolean) {
  const groups = new Map<string, Spec[]>();
  for (const spec of specs) {
    if (!all && spec.result !== \"pending\") continue;
    if (!groups.has(spec.group)) groups.set(spec.group, []);
    groups.get(spec.group)!.push(spec);
  }
  for (const [group, list] of groups) {
    console.log(`## @@stack@@: ${group}\\n`);
    for (const spec of list) console.log(`- ${spec.sentence}${all && spec.result === \"pending\" ? \" (pending)\" : \"\"}`);
    console.log(\"\");
  }
}

// The reporters of the configuration write the Serenity/JS report. The folder reports is ignored
// by git.
function report(id: string | undefined) {
  if (!existsSync(playwright)) stop(1, `@@stack@@ adapter: Playwright is not installed. Run: emrys stack install @@stack@@`);
  rmSync(join(project, \"reports\", \"serenity-js\"), { recursive: true, force: true });
  spawnSync(process.execPath, [playwright, \"test\", ...(id ? grep(id) : []), \"--pass-with-no-tests\"], {
    cwd: project,
    stdio: [\"ignore\", 2, 2],
  });
  if (!existsSync(page)) stop(1, `@@stack@@ adapter: Serenity/JS wrote no report. Is its HTML reporter in ${project}/playwright.config.ts?`);
  console.log(`${id ? \"feature\" : \"all\"}\\t${page}`);
}

// npm is a script on Windows, which only a shell starts. The words are fixed, so the shell is safe.
function install() {
  const shell = process.platform === \"win32\";
  const npm = spawnSync(\"npm\", [existsSync(join(project, \"package-lock.json\")) ? \"ci\" : \"install\"], {
    cwd: project,
    stdio: [\"ignore\", 2, 2],
    shell,
  });
  if (npm.status !== 0) stop(1, `@@stack@@ adapter: npm could not install the packages of ${project}. Does its package.json exist? See tools/adapters/@@stack@@.md.`);
  const browser = spawnSync(process.execPath, [playwright, \"install\", \"chromium\"], {
    cwd: project,
    stdio: [\"ignore\", 2, 2],
  });
  if (browser.status !== 0) stop(1, \"@@stack@@ adapter: Playwright could not install its browser.\");
  console.log(\"The packages and the browser of @@stack@@ are installed.\");
}

function stop(code: number, text: string): never {
  console.error(text);
  process.exit(code);
}
",
  ),
]

/// templates/stacks/dream_test
pub const dream_test = [
  #(
    "docs/records/@@stack@@/0001-dream-test-specifications.md",
    "# 0001. The specifications of @@stack@@ are dream_test specifications on Erlang

Status: proposed
Date: @@date@@
Level: @@stack@@
Superseded by:

## Decision or non-goal
The specifications of the stack @@stack@@ are dream_test specifications, in the Gleam
project in `specs/@@stack@@`, on Erlang. A specification file is a `*_test.gleam` in
`specs/@@stack@@/test/specifications`, with a function `tests()`. It gives its feature id
with `feature(\"<id>\", [...])` of `emrys/spec`, around the `it` of a `describe`. A pending
specification is `pending(\"<sentence>\")`. The adapter is the module `emrys/adapter` of the
project, and the BDD report of dream_test is the report for a person.

## Reason
emrys wrote this record from its template dream_test. dream_test runs on Erlang only. The
adapter is in Gleam, the language of the stack, so it needs no other program. It runs the
specifications in its own process, with the runner of dream_test: `gleam run` starts it in
the folder of the project, which the setting `root` names (engine record 0040 of emrys).

## Consequences
A developer of @@stack@@ needs Gleam and Erlang. `emrys stack install @@stack@@` downloads
the packages. A new specification file needs no registration: the adapter and `gleam test`
find each file in `test/specifications`. The adapter, `emrys/spec` and the main module of
the tests belong to the team, and emrys does not update them. The architect accepts this
record.
",
  ),
  #(
    "settings.toml",
    "# The stack @@stack@@: dream_test specifications on Erlang, from the template dream_test of emrys.
# Its adapter is a module of the project in specs/@@stack@@, and starts there. Its record is in
# docs/records/@@stack@@, and tools/adapters/@@stack@@.md says how to create its project.
[[stacks]]
name = '@@stack@@'
folder = 'specs/@@stack@@/test/specifications'
spec_files = '*_test.gleam'
feature_id = 'feature(\"{id}\"'
adapter = 'gleam run --no-print-progress --module emrys/adapter'
install = 'gleam deps download'
root = 'specs/@@stack@@'
",
  ),
  #(
    "specs/@@stack@@/test/@@module@@_specs_test.gleam",
    "//// The specifications of the stack @@stack@@: gleam test. emrys wrote it from the template
//// dream_test, and it belongs to the team now.

import emrys/adapter

pub fn main() {
  adapter.run_for_a_person()
}
",
  ),
  #(
    "specs/@@stack@@/test/emrys/adapter.gleam",
    "//// The test adapter of emrys for the stack @@stack@@: dream_test specifications on Erlang, in
//// specs/@@stack@@/test/specifications. emrys wrote it from the template dream_test. It belongs
//// to the team now: emrys does not update it. emrys starts it in specs/@@stack@@:
////   gleam run --no-print-progress --module emrys/adapter results <feature>
////     One line for each specification of the feature: passed, failed or pending, a tab, and
////     its sentence. A stub, pending(\"<sentence>\"), is pending.
////   gleam run --no-print-progress --module emrys/adapter render <feature> pending|all|tests
////     The pending specifications, or all of them, as Markdown. \"tests\" prints nothing: this
////     stack has only specifications.
////   gleam run --no-print-progress --module emrys/adapter report [feature]
////     Runs the specifications, writes the BDD report of dream_test for a person to
////     specs/@@stack@@/build/reports, and prints \"feature\" or \"all\", a tab, and its path.
//// A specification carries its feature id as a tag: feature(\"<id>\", [...]) of emrys/spec. The
//// adapter runs the specifications in this process, and reads their results.
//// Exit 0 when the specifications ran, whatever their results. Exit 1 when they could not run.

import argv
import dream_test/discover
import dream_test/file
import dream_test/reporters/bdd
import dream_test/runner
import dream_test/types.{
  type RunReport, type TestResult, Passed, Pending, Skipped,
}
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

/// The folder of the specifications, in the folder test.
const folder = \"specifications\"

/// The folder of the reports, from the folder of the project. Gleam ignores build.
const reports = \"build/reports\"

/// The folder of the project, from the repository root.
const project = \"specs/@@stack@@\"

pub fn main() -> Nil {
  case argv.load().arguments {
    [\"results\", feature] ->
      run(Some(feature))
      |> list.each(fn(one) { io.println(result(one) <> \"\\t\" <> one.name) })
    [\"render\", feature, \"pending\"] -> render(run(Some(feature)), False)
    [\"render\", feature, \"all\"] -> render(run(Some(feature)), True)
    [\"render\", _, \"tests\"] -> Nil
    [\"report\"] -> report(None)
    [\"report\", feature] -> report(Some(feature))
    _ -> {
      io.println_error(
        \"Use: gleam run --module emrys/adapter results <feature> | render <feature> pending|all|tests | report [feature]\",
      )
      halt(2)
    }
  }
}

/// The suites of the specifications: each file test/specifications/**_test.gleam with a
/// function tests().
pub fn suites() {
  [discover.tests(folder <> \"/**_test.gleam\") |> discover.to_suite(folder)]
}

/// gleam test: the BDD report of each specification, for a person. It fails when one fails.
pub fn run_for_a_person() {
  runner.new(suites())
  |> runner.results_reporters([bdd.new()])
  |> runner.exit_on_failure()
  |> runner.run()
}

/// The results of the specifications that carry the feature id.
fn run(feature: Option(String)) -> List(TestResult) {
  types.report_tests(ran(feature))
}

fn ran(feature: Option(String)) -> RunReport {
  let builder = runner.new(suites()) |> runner.silent()
  case feature {
    None -> builder
    Some(id) ->
      runner.filter_tests(builder, fn(info) { list.contains(info.tags, id) })
  }
  |> runner.run()
}

fn result(one: TestResult) -> String {
  case one.status {
    Passed -> \"passed\"
    Pending | Skipped -> \"pending\"
    _ -> \"failed\"
  }
}

fn render(tests: List(TestResult), all: Bool) -> Nil {
  tests
  |> list.filter(fn(one) { all || result(one) == \"pending\" })
  |> list.chunk(group)
  |> list.each(fn(tests) {
    let assert [first, ..] = tests
    io.println(\"## @@stack@@: \" <> group(first) <> \"\\n\")
    list.each(tests, fn(one) {
      let mark = case all && result(one) == \"pending\" {
        True -> \" (pending)\"
        False -> \"\"
      }
      io.println(\"- \" <> one.name <> mark)
    })
    io.println(\"\")
  })
}

/// The groups of a specification, after the name of its suite.
fn group(one: TestResult) -> String {
  string.join(list.drop(one.groups, 1), \": \")
}

fn report(feature: Option(String)) -> Nil {
  let #(scope, name) = case feature {
    Some(id) -> #(\"feature\", id)
    None -> #(\"all\", \"all\")
  }
  let path = reports <> \"/\" <> name <> \".txt\"
  case file.write(path, bdd.format(ran(feature))) {
    Ok(Nil) -> io.println(scope <> \"\\t\" <> project <> \"/\" <> path)
    Error(_) -> {
      io.println_error(\"@@stack@@ adapter: the report could not be written.\")
      halt(1)
    }
  }
}

@external(erlang, \"erlang\", \"halt\")
fn halt(code: Int) -> Nil
",
  ),
  #(
    "specs/@@stack@@/test/emrys/spec.gleam",
    "//// What each specification file of the stack @@stack@@ uses: the feature id of the map. emrys
//// wrote it from the template dream_test, and it belongs to the team now.

import dream_test/unit.{type UnitNode, with_tags}
import gleam/list

/// Give each specification of a file the feature id of the map, as a tag:
///
///   describe(\"The commands\", feature(\"usage\", [it(...), pending(...)]))
///
/// \"emrys check\" reads the id from this call, and the adapter reads the tag
/// from the results of the run.
pub fn feature(id: String, specifications: List(UnitNode)) -> List(UnitNode) {
  list.map(specifications, with_tags(_, [id]))
}
",
  ),
  #(
    "specs/@@stack@@/test/specifications/example_test.gleam",
    "//// An example of a pending specification of the stack @@stack@@, from the template dream_test
//// of emrys. It carries the feature id \"example\". Give it the id of a feature of
//// docs/feature-map.yml, or delete this file when the stack has its first specification.

import dream_test/unit.{describe, pending}
import emrys/spec.{feature}

pub fn tests() {
  describe(
    \"An example\",
    feature(\"example\", [
      pending(\"the Product Owner reads this sentence before the code exists\"),
    ]),
  )
}
",
  ),
  #(
    "tools/adapters/@@stack@@.md",
    "# Create the dream_test specification project of the stack @@stack@@

You are an agent. emrys wrote the adapter of the stack @@stack@@, its record and one example
specification. Create the specification project that they need. In the
files of `specs/@@stack@@/test` and in the settings of @@stack@@ in `emrys.toml`, change only
the folder of the project, and only as the next part says.

Read `docs/records/@@stack@@/0001-dream-test-specifications.md` first. It says how a
specification carries its feature id, and how a pending specification is written.

## Follow the conventions of the project

Do this before you create a file.

1. Look at how the repository keeps its tests: the folders, the names of the packages, and
   the versions that they use. Follow what you find, also when a name below is
   different. With no convention, use the names below. With two, ask the person.
2. The specification project is in `specs/@@stack@@`. If that is not the
   folder `@@stack@@` in `specs`, a person gave it with `--folder`: keep it. If the tests of the repository are in another place, move the project
   to a folder that follows them, for example `backend/specs/core`. Do not use a folder
   with the name `bin`, `obj`, `dist`, `reports`, `test-results` or `node_modules`: emrys reads
   no specification there.
3. After a move, the same folder must be in each of these places:
   - `root`, and `folder`, which ends with `/test/specifications`, of @@stack@@ in `emrys.toml`;
   - the adapter, `specs/@@stack@@/test/emrys/adapter.gleam`;
   - the record, `docs/records/@@stack@@/0001-dream-test-specifications.md`;
   - the example: move its file;
   - the ignored folders below.

A convention does not change the form of the feature id, the form of a pending specification, or
the folder of the report in the project: the adapter needs them.

## What exists

- `specs/@@stack@@/test/emrys/adapter.gleam`: the adapter. emrys starts it in
  `specs/@@stack@@` with `gleam run --module emrys/adapter`.
- `specs/@@stack@@/test/emrys/spec.gleam`: the function `feature` of each specification file.
- `specs/@@stack@@/test/@@module@@_specs_test.gleam`: the main module of `gleam test`.
- `specs/@@stack@@/test/specifications/example_test.gleam`: one pending specification.
- `docs/records/@@stack@@/0001-dream-test-specifications.md`: the record of the stack.

## What you create

The versions below are the versions that emrys tested. Use them. Do not run `gleam new`:
the folder exists.

1. Gleam 1.19 or later and Erlang/OTP 27 or later must be on the computer: `gleam --version`
   and `erl -version`. If not, stop and tell the person. Do not install them.
2. `specs/@@stack@@/gleam.toml`. The name must be `@@module@@_specs`: `gleam test` runs the
   module `@@module@@_specs_test`.

   ```toml
   name = \"@@module@@_specs\"
   version = \"1.0.0\"
   target = \"erlang\"

   [dependencies]
   gleam_stdlib = \">= 1.0.0 and < 2.0.0\"

   [dev_dependencies]
   dream_test = \">= 3.0.0 and < 4.0.0\"
   argv = \">= 1.1.0 and < 2.0.0\"
   ```

   If the specifications call the code of a Gleam package of this repository, add it to
   `[dependencies]` by its path, for example `app = { path = \"../../app\" }`. That package
   must compile to Erlang.
3. `specs/@@stack@@/src/@@module@@_specs.gleam`. Gleam needs a folder `src`:

   ```gleam
   //// The specifications of the stack @@stack@@. Their code is in the folder test.

   pub fn main() -> Nil {
     Nil
   }
   ```

4. Make git ignore the folder `build/` of `specs/@@stack@@`. The adapter writes its reports
   in `specs/@@stack@@/build/reports`.

## Check

1. Run `emrys stack install @@stack@@`. It downloads the packages, and writes
   `specs/@@stack@@/manifest.toml`. Commit that file.
2. In `specs/@@stack@@`, run `gleam run --module emrys/adapter results example`. It prints
   `pending`, a tab, and the sentence of the example.
3. Run `emrys ready`. The line of the @@stack@@ adapter is ok.
4. Run `emrys check`. While `docs/feature-map.yml` has no feature, it warns that the example
   waits for the first feature. That is expected: do not add a feature for it. When the map has
   a feature, the example is a fault: ask the person which id it gets, or delete it.

Tell the person what you created, and which check did not pass.
",
  ),
]
