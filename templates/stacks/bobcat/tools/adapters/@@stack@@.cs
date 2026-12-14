// The test adapter of emrys for the stack @@stack@@: Bobcat specifications on xUnit v3, in
// specs/@@stack@@. emrys wrote it from the template bobcat. It belongs to the team now: emrys does
// not update it. It is a .NET file-based app, and emrys starts it from the repository root:
//   dotnet run tools/adapters/@@stack@@.cs -- results <feature>
//     One line for each specification of the feature: passed, failed or pending, a tab, and its
//     sentence. xUnit skips a stub (Skip = "pending") and a failing Acceptance specification of
//     Bobcat: both are pending, because no code makes them pass yet.
//   dotnet run tools/adapters/@@stack@@.cs -- render <feature> pending|all|tests
//     The pending specifications, or all of them, as Markdown. "tests" prints nothing: this stack
//     has only specifications.
//   dotnet run tools/adapters/@@stack@@.cs -- report [feature]
//     Runs the specifications, writes the HTML page of Bobcat, and prints "feature" or "all", a
//     tab, and its path.
//   dotnet run tools/adapters/@@stack@@.cs -- install
//     Restores the tools of the manifest (dotnet tool restore) and the packages of the project.
// A specification carries its feature id as the trait [Trait("feature", "<id>")]. The adapter
// runs only the specifications of the feature, and reads the CTRF report of xUnit.
// Exit 0 when the specifications ran, whatever their results. Exit 1 when they could not run.
using System.Diagnostics;
using System.Text.Json;

const string Project = "specs/@@stack@@";
const string Folder = "specs/@@stack@@/TestResults/emrys";

var words = args;
if (words.Length == 0) Stop(2, Use());
switch (words[0])
{
    case "install":
        Install();
        return 0;
    case "results" when words.Length == 2:
        foreach (var spec in Run(words[1]))
            Console.WriteLine($"{spec.Result}\t{spec.Sentence}");
        return 0;
    case "render" when words.Length == 3 && words[2] is "pending" or "all" or "tests":
        if (words[2] != "tests") Render(Run(words[1]), words[2] == "all");
        return 0;
    case "report" when words.Length <= 2:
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
    var ctrf = Path.GetFullPath(Path.Combine(Folder, "ctrf.json"));
    if (File.Exists(ctrf)) File.Delete(ctrf);
    var arguments = new List<string> { "test", "--project", Project };
    if (feature != null) arguments.AddRange(["--filter-trait", $"feature={feature}"]);
    arguments.AddRange([
        "--report-xunit-ctrf", "--report-xunit-ctrf-filename", "ctrf.json",
        "--results-directory", Path.GetFullPath(Folder),
    ]);
    var environment = new Dictionary<string, string>();
    if (bobcat != null) environment["BOBCAT_RESULTS"] = Path.GetFullPath(bobcat);
    // A failing specification or a run with no specification ends with a code that is not 0: the
    // report says that the specifications ran.
    Start("dotnet", arguments, environment);
    if (!File.Exists(ctrf)) Stop(1, "@@stack@@ adapter: the specifications did not run. Try: dotnet test --project specs/@@stack@@");
    using var report = JsonDocument.Parse(File.ReadAllText(ctrf));
    var specs = new List<Spec>();
    foreach (var test in report.RootElement.GetProperty("results").GetProperty("tests").EnumerateArray())
    {
        var status = test.GetProperty("status").GetString();
        var result = status switch { "passed" => "passed", "skipped" or "pending" => "pending", _ => "failed" };
        var name = test.GetProperty("name").GetString() ?? "";
        var type = Extra(test, "type");
        var method = Extra(test, "method");
        // With no DisplayName, xUnit names a test by its class and method.
        var sentence = name == $"{type}.{method}" ? method.Replace('_', ' ') : name;
        var group = type.Contains('.') ? type[(type.LastIndexOf('.') + 1)..] : type;
        var line = test.TryGetProperty("line", out var at) ? at.GetInt32() : 0;
        specs.Add(new Spec(result, sentence, group, line));
    }
    // xUnit runs the classes at the same time: the order of the file is the order of the answer.
    return specs.OrderBy(s => s.Group, StringComparer.Ordinal).ThenBy(s => s.Line).ToList();
}

static string Extra(JsonElement test, string name) =>
    test.TryGetProperty("extra", out var extra) && extra.TryGetProperty(name, out var value)
        ? value.GetString() ?? ""
        : "";

static void Render(List<Spec> specs, bool all)
{
    foreach (var group in specs.Where(s => all || s.Result == "pending").GroupBy(s => s.Group))
    {
        Console.WriteLine($"## @@stack@@: {group.Key}\n");
        foreach (var spec in group)
            Console.WriteLine($"- {spec.Sentence}{(all && spec.Result == "pending" ? " (pending)" : "")}");
        Console.WriteLine();
    }
}

// The HTML page of Bobcat for the run. The folder TestResults is ignored by git.
static void Report(string? feature)
{
    var bobcat = Path.Combine(Folder, "bobcat");
    if (Directory.Exists(bobcat)) Directory.Delete(bobcat, true);
    var page = Path.Combine(Folder, $"{feature ?? "all"}.html");
    if (File.Exists(page)) File.Delete(page);
    Run(feature, bobcat);
    Start("dotnet", ["bobcat", "results-html", Path.GetFullPath(bobcat), "--out", Path.GetFullPath(page)], []);
    if (!File.Exists(page)) Stop(1, "@@stack@@ adapter: Bobcat wrote no page. Try: dotnet tool restore");
    Console.WriteLine($"{(feature == null ? "all" : "feature")}\t{page.Replace('\\', '/')}");
}

static void Install()
{
    if (Start("dotnet", ["tool", "restore"], []) != 0) Stop(1, "@@stack@@ adapter: dotnet tool restore failed.");
    if (Start("dotnet", ["restore", Project], []) != 0)
        Stop(1, "@@stack@@ adapter: dotnet restore specs/@@stack@@ failed. Does the project exist? See tools/adapters/@@stack@@.md.");
    Console.WriteLine("The tools and the packages of @@stack@@ are installed.");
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
    "Use: dotnet run tools/adapters/@@stack@@.cs -- results <feature> | render <feature> pending|all|tests | report [feature] | install";

static void Stop(int code, string text)
{
    Console.Error.WriteLine(text);
    Environment.Exit(code);
}

record Spec(string Result, string Sentence, string Group, int Line);
