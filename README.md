# England migration

This project models and forecasts migration between the nine regions of
England, by age, sex and year, using Bayesian hierarchical models fitted with
the R package [`bage`](https://bayesiandemography.github.io/bage/). It produces
the figures and tables for the paper:

> Zhang, J. L. and Bryant, J. Bayesian Estimation and Forecasting of Internal
> Migration Rates: An Application to England. Under review.

```text
ukmig                               database of cleaned ONS statistics
  └─> england-migration-extraction  selects, aggregates, packages the data
        └─> england-migration       (this project) models, checks, forecasts
```

The input data were prepared by
[`england-migration-extraction`](https://github.com/bayesiandemography/england-migration-extraction).
This project uses only the ZIP that it produced, which is stored here.

## The data

| File | What it is |
| --- | --- |
| `data/england-region-migration-2026-12-03.zip` | Moves between the nine regions for years ending 30 June 2012–2024, by single year of age 0–89 and `90+`, and sex, with the person-years of exposure in the origin region. 170,352 rows. Stored with Git LFS |
| `data/Regions_December_2024_Boundaries_EN_BUC_.../` | Boundaries of the English regions, December 2024, from the ONS Open Geography Portal. Used only for the map |

The ZIP's `README.md` is its data dictionary: columns, age and time
definitions, how exposure is calculated, and sources. Its provenance is
recorded in the extraction project (release `release-2026-12-03`; SHA-256 of
`data.csv` `c9e8204efd34ea992d4573218d4d3ebc7b2c981a4637b684b5633eb16414ab56`).

## The models

All models treat the number of moves as Poisson with the origin's exposure,
with extra variation between cells (bage's `mod_pois()`). The age main effect
has a second-order random walk prior (`RW2()`), and the time main effect has a
local trend prior with autoregressive errors (`Lin_AR()`). Other terms use
bage's default priors.

| Name in paper | Code | Terms |
| --- | --- | --- |
| Main effects | `naive` | origin + destination + age + sex + time |
| Initial | `0` | all two-way interactions of origin, destination, age and time, plus age × sex |
| First expanded | `1` | Initial, plus origin × destination × age |
| Second expanded | `2` | First expanded, plus origin × destination × age × sex and origin × destination × age × time |

The Second expanded model is used for the forecasts (2025–2030) and the
sensitivity analysis. The main effects model is used only as a baseline for
WAIC and the held-back forecasts.

## Reproducing the results

Requirements: R 4.6.1, Git LFS and GNU Make. The full run takes several
hours, and the larger models need about 10 GiB of memory.

1. Clone the project and fetch the data:

   ```sh
   git clone https://github.com/bayesiandemography/england-migration.git
   cd england-migration
   git lfs pull
   ```

2. Restore the R packages recorded in `renv.lock`:

   ```r
   renv::restore()
   ```

3. Run the analysis:

   ```sh
   make
   ```

Outputs go to `out/`. `make clean` empties it.

Results depend on random draws, so scripts take the seed from `config.yaml`.
Small differences between machines and package versions are still expected.

The timings in `tab_resources_all.tex` are measured by refitting each model,
and are only meaningful if nothing else runs at the same time: don't use
`make -j`. On macOS the timed fits run under `caffeinate`, so the computer
does not sleep. To redo the timings, delete `out/resources_*.rds` and
`out/tab_resources_all.tex`, then run `make`.

## Outputs

| Output | What it shows | Made by |
| --- | --- | --- |
| `fig_map_england.pdf` | Map of the nine regions | `src/fig_map_england.R` |
| `fig_direct_age_2016.pdf`, `fig_direct_age_2021.pdf` | Observed migration rates by age, for flows among four regions | `src/fig_direct_age.R` |
| `fig_direct_time.pdf` | Observed migration rates over time, for the same flows | `src/fig_direct_time.R` |
| `tab_resources_all.tex` | Time and memory used to fit each model | `src/resources.R`, `src/tab_resources_all.R` |
| `tab_waic_all.tex` | WAIC for each model | `src/waic.R`, `src/tab_waic_all.R` |
| `tab_ppc_all.tex` | Posterior predictive checks: percent of p-values outside 0.05–0.95 | `src/replicate.R`, `src/ppc.R`, `src/tab_ppc_all.R` |
| `fig_heldback.pdf` | Accuracy of forecasts for held-back years (2017–2019, 2020–2024, 2022–2024): interval coverage and width, and RMSE | `src/heldback.R`, `src/vals_heldback.R`, `src/vals_heldback_all.R`, `src/fig_heldback.R` |
| `fig_forecast_london_se.pdf`, `fig_forecast_se_london.pdf`, `fig_forecast_london_ne.pdf` | Estimated and forecast rates by age for three flows | `src/vals_forecast.R`, `src/fig_forecast.R` |
| `tab_tmr_all.tex` | Total migration rates for the same three flows, 2024, 2027 and 2030 | `src/vals_tmr.R`, `src/tab_tmr_all.R` |
| `tab_hyper_all.tex` | Estimates of hyper-parameters | `src/hyper.R`, `src/tab_hyper_all.R` |
| `fig_forecast_od_female.pdf`, `fig_forecast_od_male.pdf` | Forecast rates by age for all origin–destination pairs, 2030 | `src/fig_forecast_od.R` |
| `fig_sensitivity_all_female.pdf`, `fig_sensitivity_all_male.pdf` | London to South East forecasts with prior scales of 0.1, 0.5 and 1 | `src/sensitivity.R`, `src/vals_sensitivity.R`, `src/fig_sensitivity_all.R` |

## How it works

Each script in `src/` writes one file to `out/`, and the `Makefile` connects
them. Scripts get their inputs and outputs from the command line through the
[`command`](https://bayesiandemography.github.io/command/) package: the
`cmd_assign()` call at the top of each script lists them, with defaults for
running the script interactively.

The main steps, for each model:

| Script | What it does | Output |
| --- | --- | --- |
| `src/data.R` | Reads the data from the ZIP | `data.rds` |
| `src/mod.R` | Specifies the model | `mod_<model>.rds` |
| `src/fit.R` | Fits the model | `fit_<model>.rds` |
| `src/aug.R` | Draws fitted rates for every cell | `aug_<model>.rds` |
| `src/disp.R` | Draws the dispersion parameter | `disp_<model>.rds` |
| `src/replicate.R` | Simulates replicate data for posterior predictive checks | `replicate_<model>.rds` |

The settings in `config.yaml`:

| Setting | Meaning |
| --- | --- |
| `seed` | Random seed |
| `fit_method` | Fitting method passed to bage's `fit()` |
| `ppc_lower`, `ppc_upper` | Range of posterior predictive p-values counted as acceptable |
| `heldback_width_inner`, `heldback_width_outer` | Widths of the credible intervals in the held-back checks; the outer width is also used for the intervals in the tables |
| `forecast_label_from`, `forecast_label_to` | First and last forecast years |

## Licence

The code is released under the MIT licence; see [LICENSE](LICENSE).

The migration data are adapted from Office for National Statistics data,
licensed under the
[Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
The region boundaries are also ONS data under the Open Government Licence
v3.0: Source: Office for National Statistics licensed under the Open
Government Licence v.3.0. Contains OS data © Crown copyright and database
right 2024.
