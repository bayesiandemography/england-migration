# Notes for AI coding agents

Read `README.md` first: it describes the data, models, outputs and pipeline.
This file adds what an agent needs to change the project safely.

## Running things

- Use the R packages in `renv.lock`: start R in the project root, so
  `.Rprofile` activates renv. Don't install or update packages without being
  asked; if a package must change, update its record in `renv.lock` and say
  so. `renv::snapshot(packages = ...)` rewrites the whole lockfile to only
  those packages: don't use it.
- Model fits are slow (up to about 25 minutes each, about 10 GiB of memory)
  and the full pipeline takes hours. Don't run `make` for the whole project,
  or scripts that fit models, unless asked. To check a change, use `make -n`
  to see what would rerun, and run single cheap targets.
- Don't use `make -j`: the timings in `tab_resources_all.tex` assume nothing
  else runs at the same time.
- `.SECONDARY:` in the `Makefile` means a missing intermediate file is not
  rebuilt while the files that depend on it are up to date. To force a step
  to rerun, delete its output and the final output that depends on it (e.g.
  `out/resources_*.rds` and `out/tab_resources_all.tex`).

## Code conventions

- One script per output. Each script in `src/` starts with `cmd_assign()` (or
  `cmd_assign_collect()` when it takes a variable number of files) from the
  `command` package. The `Makefile` passes inputs and outputs on the command
  line (`Rscript $^ $@`); the defaults in `cmd_assign()` are only for running
  the script interactively. When you add or change an input, change both the
  `Makefile` rule and the `cmd_assign()` call.
- Arguments starting with `.` are file paths; others are values (e.g.
  `version`, `orig`, `sex`).
- Settings shared by several scripts go in `config.yaml`, not in the scripts.
- Scripts that draw random numbers call `set.seed(config$seed)`.
- The model formulas appear in three places: `src/mod.R`, `src/heldback.R`
  and (Second expanded only) `src/sensitivity.R`. Keep them in step.
- Model codes (`naive`, `0`, `1`, `2`) map to the names used in the paper in
  `src/names_models.R`; `naive` ("Main effects") is added separately in the
  scripts that use it.
- Base R pipes (`|>`) and tidyverse style, as in the existing scripts.

## Files not to edit

- `data/`: the inputs. The ZIP is produced by `england-migration-extraction`
  and stored with Git LFS; a new version of the data is a new ZIP with a new
  date in its name, not an edit.
- `out/`: generated, and not tracked by git.
- `renv/activate.R`: managed by renv.

## The paper

The paper is a separate repository. It copies figures and tables from
`out/` with its own `Makefile`. This project should not refer to the paper or
copy files into it. Output file names in `out/` are used by the paper, so
renaming one breaks the paper's build: say so if a change renames an output.
