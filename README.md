# What Will the Agents Leave Behind? An Empirical Study of AI-Induced Legacy Code in Established Projects
Replication package for the paper based on the works of:
>Yue Liu, Ratnadira Widyasari, Yanjie Zhao, Ivana Clairine Irsan, Junkai Chen, and David Lo. Debt> Behind the AI Boom: A Large-Scale Empirical Study of AI-Generated Code in the Wild, April 2026. arXiv:2603.28592 [cs.SE]. URL: http://arxiv.org/ abs/2603.28592, doi:10.48550/arXiv.2603.28592.

# Repoduce

Run the following steps:

## Collection part

1. Set up the collection with the following commands (<1 min)
```bash
python3 -m venv venv
source venv/bin/activate
cd collection
echo GITHUB_TOKEN="YourTokenHere" > .env
```
2. Run the following command to scan discover repositories (~7 hours)
```bash
python3 main.py top-scan --languages "C#,Java" --min-stars 100 --since 2025-10-01 --created-before 2023-11-01 --max-pages 300
```
Execute this from the collection folder or change main.py to collection/main.py.
You can use "`--limit 1`" to test if the flow works.
This command can be stopped of half way and the analysis part will resume where it left off on restart, This will not work for the first part where it collects data from github part.

## Analysis part



# Citation

```bibtex
@article{Franciszok2027agentlegacy,
  title         = {What Will the Agents Leave Behind? An Empirical Study of AI-Induced Legacy Code in Established Projects},
  author        = {Franciszok, Evan},
  year          = {2027}
}
```
