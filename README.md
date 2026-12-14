# What Will the Agents Leave Behind? An Empirical Study of AI-Induced Legacy Code in Established Projects
Replication package for the paper based on the works of:
>Yue Liu, Ratnadira Widyasari, Yanjie Zhao, Ivana Clairine Irsan, Junkai Chen, and David Lo. Debt> Behind the AI Boom: A Large-Scale Empirical Study of AI-Generated Code in the Wild, April 2026. arXiv:2603.28592 [cs.SE]. URL: http://arxiv.org/ abs/2603.28592, doi:10.48550/arXiv.2603.28592.

# Repoduce results

Run the following steps:

## 1. Setup

Set up the collection with the following commands (<1 min)
```bash
python3 -m venv venv
source venv/bin/activate
echo GITHUB_TOKEN="YourTokenHere" > .env
```

## 2. Collection
Run the following command to scan discover repositories (~7 hours)
```bash
python3 main.py top-scan \ 
        --languages "C#,Java" \ 
        --min-stars 100 \ 
        --since 2025-10-01 \ 
        --created-before 2023-11-01 \ 
        --max-pages 300 \ 
        --output-dir results/top-scan
```
Execute this from the collection folder or change main.py to collection/main.py.
You can use "`--limit 1`" to test if the flow works.
This command can be stopped of half way and the analysis part will resume where it left off on restart, This will not work for the first part where it collects data from github part.

## 3. Analysis

```bash
python3 batch-analyze \
        --input collection/result/top-scan/info/top_scan_summary.json \
        --out-dir results/batchDebug/out \
        --repo-cache results/batchDebug/cache \
        --workers 2 \
        --limit-repos 4 \
        --limit-commits 20 \
        --log-level DEBUG \
        --cleanup \
        --parallel 2 \
        --deep-scan
```
# Tool structure

All programs can be run from the [main.py](main.py) in the root directory.
This requires you to [setup](#1-setup) the python environment first.
The structure of the project looks like this:
```
tech-debt-ai-coding/
├── collection/         For: Collection — discover and label AI-authored commits on GitHub
├── src/                For: Analysis — static analysis, lifecycle tracking, reporting
├── scripts/            CLI scripts (run_pipeline.py, batch_analyze.py, regenerate_issue_survival.py)
├── data/               Inputs retrieved from Collection — validation labels, commit lists
├── results/out/        Outputs: per-repo metrics + aggregate_summary.json
├── main.py             Interactive menu, scripts and collection
└── README.md           You are here
```

To run any of the collection commands you can either call [main.py](main.py) or [collection/main.py](collection/main.py) with the same parameters. The different functions for the collection are:
- `top-scan`
- `discover`
- `scan`
- `batch-scan`
- `metadata`
- `dedupe-forks`

for further information use: `main.py {function-name} -h`

To run any of the scripts in `./scripts/` you can also use [main.py](main.py) using the script name (`batch-analyze`, `filter-repos`, `regenerate-issue-survival` or `run-pipeline`) in the command
```bash
python3 main.py {script name here} --params here ...
```

# Citation

```bibtex
@article{Franciszok2027agentlegacy,
  title         = {What Will the Agents Leave Behind? An Empirical Study of AI-Induced Legacy Code in Established Projects},
  author        = {Franciszok, Evan},
  year          = {2027}
}
```
