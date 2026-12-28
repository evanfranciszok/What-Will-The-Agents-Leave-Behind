# Technical Lag Calculator

This CLI tool calculates a project's libyear[1] score. The libyear score describes the age of a 
software's dependencies by measuring the difference between the release date of the newest version
and the currently used version. Further, we calculate additional information like the release distance, 
number of missed releases, release frequency, and more. \
Our tool uses the ORT[2] to get a list of all used dependencies in the analyzed project and deps.dev to 
retrieve further information about the analyzed dependencies. Therefore,
we theoretically support all ecosystems currently implemented in the ORT and deps.dev. 

# usage

## docker

Build like this from the directory of the tool
```bash
docker build -t technical-lag-calc .
```

example to build graph
```bash
docker run --rm \
  -v /home/evanf/testRepo/jellyfin:/data/jellyfin \
  -v /home/evanf/testRepo/lag-output:/data/lag-output \
  technical-lag-calc:latest \
  create-dependency-graph \
  --projects-dir=/data/jellyfin \
  --output-path=/data/lag-output
```

example to calculate the lag
```bash
docker run --rm \
  -v /home/evanf/testRepo/jellyfin:/data/jellyfin \
  -v /home/evanf/testRepo/lag-output:/data/lag-output \
  tachnical-lag:latest \
  calculate-technical-lag \
  --dependency-graph-dirs=/data/lag-output \
  --output-path=/data/lag-output
```

### Persistent deps.dev cache

Graph creation fetches release metadata from deps.dev. The tool stores HTTP-cacheable
responses on disk and honors the server's cache headers: fresh responses are reused,
while expired responses are revalidated or fetched again. This keeps the cached data
consistent with normal HTTP caching and leaves the generated graph format unchanged.

The default cache directory is `~/.cache/technical-lag-calculator/deps-dev` for the
current OS user. In Docker, the image redirects deps.dev, ORT, Gradle, Maven, and NuGet
caches under `/cache`. Mount one host directory there to preserve them across container
removal. Keeping or removing `--rm` alone does not share files between separate
`docker run` invocations.

```bash
CACHE="$HOME/.cache/technical-lag-calculator"
mkdir -p "$CACHE"

docker run --rm \
  -v "$CACHE:/cache" \
  -v /home/evanf/testRepo/jellyfin:/data/jellyfin \
  -v /home/evanf/testRepo/lag-output:/data/lag-output \
  technical-lag-calc:latest \
  create-dependency-graph \
  --projects-dir=/data/jellyfin \
  --output-path=/data/lag-output
```

The deps.dev cache uses normal HTTP freshness and validation rules, so stale entries
are not treated as permanently valid. ORT still analyzes each commit; the package-manager
caches only avoid repeating eligible downloads.

New dependency-graph results include the analyzed commit's committer timestamp.
Technical lag is calculated using only releases published at or before that timestamp.
For older graph JSON files without commit metadata, pass `--as-of` as an ISO-8601
timestamp or UTC date (`YYYY-MM-DD`, interpreted through the end of that day):

```bash
calculate-technical-lag \
  --dependency-graph-dirs=/data/lag-output \
  --output-path=/data/lag-output \
  --as-of=2024-03-15
```

An explicit `--as-of` value overrides the timestamp stored in every input graph file.

## native

Import the project to IntelliJ as a gradle project and add a custom run configuration.

For manual use run `./gradlew run` to get a list of all available commands. Run `./gradlew run --args "{{COMMAND_NAME}} --help"` to 
get usage instructions.

To run the technical lag calculator you can either use the included `Dockerfile` or build it using 
`./gradlew installDist` and then run the resulting artifact with `./build/install/libyear-ort/bin/technical-lag-calculator`.
### Display results

The tool results are created in the provided output folder. The results contain a visualization of the output in the 
form of an HTML report. To display the report locally you need to start a local webserver (e.g. by running `python3 -m http.server`) in the folder containing the 
files and access the URL (e.g., `localhost:8000/htmlReport.html`).

### Architecture overview

![architecture](doc/workflow.png)

### Maintainer
* Jan-Niclas Strüwer

---
[1] J. Cox, E. Bouwers, M. van Eekelen and J. Visser, Measuring Dependency Freshness in Software
Systems. In Proceedings of the 37th International Conference on Software Engineering (ICSE 2015),
May 2015 https://ericbouwers.github.io/papers/icse15.pdf \
[2] https://github.com/oss-review-toolkit/ort
