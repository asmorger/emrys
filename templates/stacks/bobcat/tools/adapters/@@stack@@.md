# Create the Bobcat specification project of the stack @@stack@@

You are an agent. emrys wrote the adapter of the stack @@stack@@, its record and one example
specification. Create the specification project that they need. Do not change
`tools/adapters/@@stack@@.cs`, and do not change the settings of @@stack@@ in
`tools/settings.env`.

Read `docs/records/@@stack@@/0001-bobcat-specifications.md` first. It says how a
specification carries its feature id, and how a pending specification is written.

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

Tell the person what you created, and which check did not pass.
