# xNose-next Docker image

From the repository root, build the image:

```bash
docker build -t tool-xnose -f 'tools/testsmells/xnose_C#/Dockerfile' 'tools/testsmells/xnose_C#'
```

Mount the C# repository at `/repo` and the desired report directory at `/out`:

```bash
PROJ="/path/to/repository"
OUT="/path/to/output"
mkdir -p "$OUT"
docker run --rm -v "$PROJ:/repo" -v "$OUT:/out" tool-xnose
```

Without an explicit input, the container searches for solution files (`.slnx`
or `.sln`) and selects the one closest to the repository root. If multiple
solutions are at the same depth, it selects the first path in lexicographic
order. The selected path is printed when multiple solutions are found. If no
solution is found, it falls back to a single `.csproj`.

Pass a specific file to override automatic selection:

```bash
docker run --rm -v "$PROJ:/repo" -v "$OUT:/out" tool-xnose /repo/path/to/project.slnx
```

The report is written to `$OUT/xnose-next-report.json`.

The image keeps .NET 10 as its default SDK and includes .NET 11 side-by-side.
This lets xNose load repositories that pin .NET 11 in `global.json` without
changing that repository's files or changing SDK selection for .NET 10 projects.
