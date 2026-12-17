# Create the Bobcat specification project of the stack @@stack@@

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
   { "test": { "runner": "Microsoft.Testing.Platform" } }
   ```

3. The project `specs/@@stack@@/Specifications.csproj`. It must be the only project file in
   `specs/@@stack@@`:

   ```xml
   <Project Sdk="Microsoft.NET.Sdk">
     <PropertyGroup>
       <TargetFramework>net10.0</TargetFramework>
       <OutputType>Exe</OutputType>
       <Nullable>enable</Nullable>
       <ImplicitUsings>enable</ImplicitUsings>
       <UseMicrosoftTestingPlatformRunner>true</UseMicrosoftTestingPlatformRunner>
       <BobcatVersion>1.3.8</BobcatVersion>
     </PropertyGroup>
     <ItemGroup>
       <PackageReference Include="xunit.v3" Version="4.0.2" />
       <PackageReference Include="Microsoft.NET.Test.Sdk" Version="17.14.1" />
       <PackageReference Include="xunit.runner.visualstudio" Version="4.0.1" />
       <PackageReference Include="Bobcat" Version="$(BobcatVersion)" />
       <PackageReference Include="Bobcat.Generators" Version="$(BobcatVersion)" PrivateAssets="all" />
       <PackageReference Include="Bobcat.Xunit" Version="$(BobcatVersion)" />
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
