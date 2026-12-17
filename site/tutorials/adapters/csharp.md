# C#

This adapter is for a C# engine whose specifications are written with
[Bobcat](https://www.nuget.org/packages/Bobcat), on xUnit v3. The example is an API for
checklists, with its specifications in `api/tests/Engine.Specs`.

What it shows: a test tool whose **own report leaves out the pending
specifications**. The adapter takes the results from the xUnit report
instead, and reads the sentences and the example tables from the
source.

It uses these versions: .NET SDK 11.0.100, Bobcat,
Bobcat.Generators and Bobcat.Xunit 1.2.6, xunit.v3 4.0.3, and Shouldly
4.3.0.

## 1. The form of a specification

A specification is a method with `[BobcatSpec]`, or `[BobcatTheory]`
with a table of examples. The sentence is the name of the method, with
`_` for each space. The feature id is the xUnit trait
`[Trait("Feature", "<id>")]`, on the class or on the method. A stub has
`Pending = true`, and its body is only the steps, as comments:

```csharp
[BobcatFeature("Checklist progress")]
[Trait("Feature", "checklist-progress")]
public sealed class ChecklistProgressSpecs
{
    [BobcatTheory(Pending = true)]
    [BobcatExamples("""
        | items | ticked | progress |
        | 3     | 1      | 33.3%    |
        | 3     | 2      | 66.7%    |
        | 8     | 1      | 12.5%    |
        """)]
    public void the_progress_of_a_checklist_is_its_ticked_items_as_a_percentage_with_one_decimal(
        int items, int ticked, string progress)
    {
        // Given a checklist with {items} items, of which {ticked} are ticked
        // When a person looks at its progress
        // Then the progress is {progress}, rounded half up to one decimal
    }

    [BobcatSpec(Pending = true)]
    public void a_checklist_with_no_items_has_no_progress()
    {
        // Given a checklist with no items
        // When a person looks at its progress
        // Then there is no progress, with the reason checklist.no-items
    }
}
```

When the code exists, remove `Pending = true`, and keep each comment
above the code of its step:

```csharp
// Given a checklist with {items} items, of which {ticked} are ticked
var checklist = A.Checklist.WithNumberedItems(items, ticked).Build();
// When a person looks at its progress
var actual = checklist.Progress;
// Then the progress is {progress}, rounded half up to one decimal
actual.Percentage.ShouldBe(PercentageOf(progress));
```

The table is the part that the Product Owner judges, row by row. It is
in the source, so the page shows it before any code exists.

## 2. The record of the stack

`docs/records/engine/0001-specifications-feature-id-and-pending.md`
states the form above. A second record,
`0002-xunit-v3-for-all-test-projects.md`, gives the reason for xUnit:
`Pending = true` works with xUnit, and not with TUnit.

## 3. The project of the specifications

`Engine.Specs.csproj` has two settings:

```xml
<BobcatProjectAssertions>true</BobcatProjectAssertions>
<NoWarn>$(NoWarn);xUnit1026</NoWarn>
```

The first makes each Shouldly statement a step of the report. The
second is needed by the stubs: the columns of a table are parameters
that the body does not use yet, and with warnings as errors the analyzer
xUnit1026 stops the build.

`GlobalUsings.cs` imports both namespaces of Bobcat, because the
attributes for a pending specification are in `Bobcat.Xunit`:

```csharp
global using Bobcat;
global using Bobcat.Xunit;
global using Shouldly;
global using Xunit;
```

`global.json` sets `"test": { "runner": "Microsoft.Testing.Platform" }`,
so `dotnet test` runs from the folder of that file.

## 4. The adapter

The adapter is a bash script, `tools/adapters/engine`.

### results

It builds the project, and runs the xUnit v3 test program directly,
with a filter on the trait and a CTRF report in JSON:

```sh
dotnet build "$SPECS" --nologo -v quiet
"$EXE" --filter-trait "Feature=$feature" \
  --report-xunit-ctrf --report-xunit-ctrf-filename specs.json \
  --results-directory "$out" --progress off || true
```

`$EXE` is the built program,
`api/tests/Engine.Specs/bin/Debug/net11.0/Engine.Specs`. The `|| true`
keeps a failed specification from stopping the adapter: a failure is an
answer. A short Node script then reads `results.tests` of the report:

| In the CTRF report | The adapter prints |
| --- | --- |
| status `skipped`, and a message that starts with `Pending:` | `pending` |
| status `passed` | `passed` |
| each other case | `failed` |

It removes the prefix `Engine.Specs.` from the name of each test.

### render

`tools/adapters/lib/render-engine.js` reads the source, and runs
nothing. It is a scanner of lines: it collects the attributes above each
class and each method, and keeps a method when it, or its class, carries
the trait of the feature. From each one it takes:

- the heading, from `[BobcatFeature("...")]`;
- the sentence, from the name of the method, with a space for each `_`;
- the steps, from the comments `// Given`, `When`, `Then`, `And`, `But`;
- the table, from `[BobcatExamples("""...""")]`, as a Markdown table.

With `pending`, it keeps only the methods with `Pending = true`.

### render tests

emrys asks `render <feature> tests` of the first stack, or of the stack
that `TESTS_STACK` names. If the developer tests, for example in
`Engine.Tests`, carry the same trait, list them under a `## Tests:`
heading. Otherwise, print nothing: emrys then says that no test carries
the id.

### report

`emrys report tests <feature>` asks for the report that a person
reads (engine record 0031). Bobcat's own report leaves out the pending
specifications, so the adapter asks xUnit v3 for its HTML report, with
the same filter on the trait:

```sh
dir=reports/engine
rm -f "$dir/$feature.html"
"$EXE" --filter-trait "Feature=$feature" \
  --report-xunit-html --report-xunit-html-filename "$feature.html" \
  --results-directory "$dir" --progress off >/dev/null || true
[ -f "$dir/$feature.html" ] || { echo "engine adapter: the tests wrote no report" >&2; exit 1; }
printf 'feature\t%s\n' "$dir/$feature.html"
```

The name of the file must have no folder in it: the folder is
`--results-directory`. The adapter deletes the old file first, so emrys
never names a report of an earlier run. With no feature, it runs with no
filter, writes `reports/engine.html`, and prints `all`. Add `reports/`
to `.gitignore`: emrys warns about a report that git does not ignore.

## 5. The settings

```toml
[[stacks]]
name = "engine"
folder = "api/tests/Engine.Specs"
spec_files = "*Specs.cs"
feature_id = '[Trait("Feature", "{id}")'
adapter = "bash tools/adapters/engine"
```

The text `[Trait("Feature", "checklist-progress")` is what emrys looks
for in a file, with the id in place of `{id}`. The closing quote keeps
the id `checklist` from matching `checklist-progress`.

## 6. Check it

```sh
emrys ready
emrys spec check
emrys spec list checklist-progress --pending
emrys spec list checklist-progress
emrys report tests checklist-progress
```

In the gate, `dotnet test --solution Api.slnx --no-build` runs the
specifications. A pending one is skipped, so a stub does not fail the
gate.

## What to know

- **Bobcat's own report leaves out the pending specifications**, in
  `run --results` and in `--html`. `bobcat preview` prints the
  sentences, but with the placeholders not filled, with no rows, and
  with no pending mark. So the adapter reads the xUnit report and the
  source.
- **A pending theory is one skipped test**, not one for each row.
- **`[BobcatTheory]` has no `Lifecycle` property** in 1.2.6.
- **A Shouldly statement can fail to compile in a step.**
  `Items.ShouldBeEmpty()` on an `IReadOnlyList<T>` gives CS9159. Write
  `Items.Count.ShouldBe(0)`.
- **Each specification file needs a feature id.** A file with none is
  in the context of no feature, and its sentence can go out of date while
  its rows still pass. `emrys spec check` stops it.
