import sys
import subprocess
from src.cli import main as cli_main

COLLECTION_COMMANDS = {
    "top-scan",
    "discover",
    "scan",
    "batch-scan",
    "metadata",
    "dedupe-forks"
}

SCRIPT_MAP = {
    "batch-analyze": "scripts/batch_analyze.py",
    "filter-repos": "scripts/filter_repos.py",
    "regenerate-issue-survival": "scripts/regenerate_issue_survival.py",
    "run-pipeline": "scripts/run_pipeline.py",
}

if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] in COLLECTION_COMMANDS:
        from collection.main import main as collection_main

        collection_main()
    elif len(sys.argv) > 1 and sys.argv[1] in SCRIPT_MAP:
            script = SCRIPT_MAP[sys.argv[1]]
            raise SystemExit(subprocess.run(
                [sys.executable, script, *sys.argv[2:]]
            ).returncode)
    else:
        raise SystemExit(cli_main())
