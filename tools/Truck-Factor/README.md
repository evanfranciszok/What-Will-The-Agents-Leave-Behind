# Truck-Factor

This is a tool for estimating the Truck Factor of GitHub projects, using information from commit history. Truck Factor (also known as Bus Factor or Lottery Number) is the minimal number of developers that have to be hit by a truck (or leave) before a project is incapacitated.

## Environment 

The scripts for extract commit information from git repositories are implemented using Shell and AWK. So, the execution environment must support those script languages.  Optionally, the Ruby interpreter is required if you decide to use the Linguist library to automatically discard files like documentation and third-party libraries. See the specific Linguist requirements in [linguist page](https://github.com/github/linguist).

## Usage

Get the last version of the [truckfactor-tool](https://github.com/mtov/Truck-Factor/releases)

To run the tool to perform these steps:

1. Clone the repository to be analysed.
	- example: ```git clone https://github.com/mtov/Truck-Factor.git```

2. Build the necessary Java code.
	- command: ```cd Truck-Factor/gittruckfactor; mvn package```
  - docker (from the project root): ```docker compose run --rm jar```

3. Set `PROJ` to the repository directory to scan. The directory must contain a `.git` directory. For Docker Compose, export `PROJ` and `OUT` before running services. For example:
   ```dotenv
   PROJ=/path/to/repository
   OUT=/path/to/output
   ```
   The Docker Compose runner uses the repository directory's name as the repository name.

4. Execute the scripts to extract information from the git repository to be analyzed:
    1. Extract commit and file information. 
        - command: ```./scripts/commit_log_script.sh  <git_repository_path>```
        - docker: ```docker compose run --rm commit_info```
	
	
    2. Extract files to be discard using Linguist library (Optional)
        - command: ```./scripts/linguist_script.sh <git_repository_path>```
        - example: ```./scripts/linguist_script.sh git/Truck-Factor```
        - docker: ```docker compose run --rm linguist```
	
5. Execute the gittruckfactor tool.
    - command: ```java –jar gittruckfactor-1.0.jar <git_repository_path> <git_repository_fullname>```
    - example: ```java –jar gittruckfactor-1.0.jar git/Truck-Factor aserg-ufmg/Truck-Factor```
    - docker (after extracting commit information): ```docker compose run --rm execute```

## Docker from another directory

The Compose file requires `PROJ` as the repository to scan and `OUT` as the host directory for the result; it no longer reads `REPO_DIR` or `REPO_NAME`. The repository must contain a `.git` directory. Set `TRUCK_FACTOR_DIR` to the location of this tool, then run:

```sh
PROJ="/path/to/repository"
OUT="/path/to/output"
TRUCK_FACTOR_DIR="/path/to/Truck-Factor"
LOCAL_UID="$(id -u)"
LOCAL_GID="$(id -g)"
export PROJ OUT LOCAL_UID LOCAL_GID
mkdir -p "$OUT"

# Build the executable JAR (once, and again after changing Java code or resources).
PROJ="$PROJ" OUT="$OUT" docker compose -f "$TRUCK_FACTOR_DIR/compose.yml" run --rm jar

# Extract repository history; Linguist filtering is optional.
PROJ="$PROJ" OUT="$OUT" docker compose -f "$TRUCK_FACTOR_DIR/compose.yml" run --rm commit_info
PROJ="$PROJ" OUT="$OUT" docker compose -f "$TRUCK_FACTOR_DIR/compose.yml" run --rm linguist

# Print the result and save the complete output (including logs) to OUT.
PROJ="$PROJ" OUT="$OUT" docker compose -f "$TRUCK_FACTOR_DIR/compose.yml" run --rm execute
```

For example, with the variables in the shell already set, use the absolute path to the Compose file:

```sh
PROJ="$PROJ" OUT="$OUT" docker compose -f "/path/to/Truck-Factor/compose.yml" run --rm jar
PROJ="$PROJ" OUT="$OUT" docker compose -f "/path/to/Truck-Factor/compose.yml" run --rm commit_info
PROJ="$PROJ" OUT="$OUT" docker compose -f "/path/to/Truck-Factor/compose.yml" run --rm execute
```

`commit_info` writes its extraction files (`commitinfo.log`, `commitfileinfo.log`, and `filelist.log`) into `PROJ`. `execute` writes its output to `"$OUT/truck-factor-output.txt"` and also prints it to the terminal.

The report includes the existing pruned integer TF, the preliminary TF before pruning, and a fractional TF index interpolated across the greedy coverage step that crosses the 50% threshold. The fractional index is an additional comparison metric; it does not change the existing TF calculation.

To build and run the JAR directly from another working directory, Maven and Java must be installed. After extracting repository history as above, use:

```sh
(cd "$TRUCK_FACTOR_DIR/gittruckfactor" && mvn package)
(
  cd "$TRUCK_FACTOR_DIR/gittruckfactor" || exit
  java -jar target/gittruckfactor-1.0.jar "$PROJ" "$(basename "$PROJ")" \
    > "$OUT/truck-factor-output.txt" 2>&1
  result=$?
  cat "$OUT/truck-factor-output.txt"
  exit "$result"
)
```

The resulting JAR is `gittruckfactor/target/gittruckfactor-1.0.jar`.

## Optional Settings

Repository specifc information can be provided using the files in the folder `repo_info`, which  can improve the TF calculation results. The additional information supported are:

* Filtered files (`filtered-files.txt`): set files that must be discard before start the TF calculation. 
  * Info pattern: `<git_repository_fullname>;<file_path>;<filter_info>`
* Aliases (`alias.txt`): set developers aliases.
  * Info pattern: `<git_repository_fullname>;<developer_alias1>;<developer_alias2>`
* Modules (`modules.txt`): map files to modules. 
  * Info pattern: `<git_repository_fullname>;<file_path>;<module_name>`
  * * Module calculation not implemented yet.

### Run-time settings
Algorithm's variables can be set by modifying the `config.properties `file.

## Example

Here are the TF values as estimated by this tool for some popular GitHub projects (using data from November, 2016):

* FreeCodeCamp: 1
* Bootstrap: 3
* D3: 1
* React: 4
* AngularJS: 6
* Font-Awesome: 1
* jquery: 4
* electron: 1
* tensorflow: 2
* docker: 13
* meteor: 5
* swift: 5
* vue: 1
* rails: 11
* atom: 4

## More Info

Guilherme Avelino, Leonardo Passos, Andre Hora, Marco Tulio Valente. [A Novel Approach for Estimating Truck Factors](https://arxiv.org/abs/1604.06766). In 24th International Conference on Program Comprehension (ICPC), pages 1-10, 2016.
