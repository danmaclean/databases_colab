# databases_colab

Tool setup for the Google Colab notebook that accompanies
[Finding and Using Biological Databases](https://danmaclean.github.io/database_skills/).

## The setup cell

The notebook needs one setup cell:

```
#@title Set up the tools
!curl -fsSL https://raw.githubusercontent.com/danmaclean/databases_colab/main/setup.sh | bash
```

It can be re-run safely; if the tools are already there it only refreshes the commands.

## What it installs

| Command | What it is |
|---|---|
| `kallisto`, `prokka`, `busco`, `seqfu` | The real tools, installed into their own environment at `/opt/dbskills` |
| `fastq-dump` | A course stand-in. Fetches ready-made fastq files for the three course runs from ENA and prints the spot counts |
| `spades.py` | A course stand-in. Prints a SPAdes log and fetches the pre-computed assembly in `test_assembly/` |

The real tools are installed with [micromamba](https://mamba.readthedocs.io/) from
`dbskills-linux-64.lock`, a list of exact package files. Nothing is solved at install time, so
every run gets the same versions, and Colab's own Python is left alone (no kernel restart).

## Changing a tool or version

1. Edit `environment.yml`.
2. Run `./make-lock.sh` (needs `mamba` or `micromamba` v2; works on any OS).
3. Commit both files, then test in a fresh Colab before merging to `main` — the notebook
   installs from `main`.

To try a branch in Colab before merging:

```
!curl -fsSL https://raw.githubusercontent.com/danmaclean/databases_colab/BRANCH/setup.sh | DBSKILLS_REF=BRANCH bash
```
