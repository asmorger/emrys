# Test adapters

A test adapter is the one part of emrys that you write for your stack. It
is a command that runs the specifications of a stack, and answers five
questions about them. [Test adapters](/guide/adapters) in the guide
explains the idea. These tutorials make one, for four stacks.

## The same five steps for each stack

1. **Choose the form of a specification.** A specification is a test of
   your own test tool, with a sentence as its name. Choose how a test
   carries the feature id of the map, and how a pending specification,
   a stub, is written.
2. **Write the record of the stack.** One record in
   `docs/records/<stack>` states the form of step 1. An agent reads it
   before it writes a stub, and `emrys ready` asks for it.
3. **Write the adapter.** It answers the five questions below. Most
   adapters run the tests once, read a report of the test tool, and
   print lines.
4. **Name it in the settings.** A table of `emrys.toml` gives the folder of
   the stack, the pattern of its file names, the form of the feature
   id, and the command of the adapter.
5. **Check it with emrys.** `emrys ready`, `emrys spec check`, `emrys
   spec list <feature>`, `emrys spec list <feature> --pending` and
   `emrys report tests <feature>`.

## The five questions

| emrys runs | The adapter prints |
| --- | --- |
| `<adapter> results <feature>` | One line for each specification of the feature: `passed`, `failed` or `pending`, a tab, and its sentence |
| `<adapter> render <feature> pending` | The pending specifications of the feature, as Markdown |
| `<adapter> render <feature> all` | All the specifications of the feature, as Markdown |
| `<adapter> render <feature> tests` | The tests of the feature that are not specifications: `## <group>` headings, and `- <name>` lines |
| `<adapter> report [feature]` | Runs the tests and makes the report of the test tool that a person reads. One line: `feature` when the report holds only the feature, or `all` for the whole run, then a tab, then a path from the root or a URL. A path can end with `#...` or `?...`. With no feature, only `all`. Nothing when the tool makes no such report. Keep the reports in a folder that git ignores |

A page of Markdown has a `## <heading>` for each group of
specifications, and a `- <sentence>` line for each one. emrys starts the
command from the root of the repository with no shell, so a word of the
command cannot have a space in it. See [Settings](/reference/settings).

## Choose a tutorial

| Language | What it shows |
| --- | --- |
| [C#](./csharp) | Bobcat, on xUnit v3. Its own report leaves out the pending specifications, so the adapter reads the xUnit report and the source |
| [Gleam](./gleam) | dream_test. The adapter of emrys itself. The test tool writes a JSON report, and the feature id is a tag |
| [Go](./go) | No framework. The adapter reads the sentences from the source with `go/ast`, and runs `go test -json` |
| [TypeScript](./typescript) | Serenity/JS, for a React client, with specifications in the words of its users |
