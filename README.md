# Evaluating, Isolating, and Calibrating Artificial Intelligence Roles in Psychological Research: Code and Outputs

This repository contains the code, cached simulation outputs, and diagnostic tables for:

Wang, Z. (2026). *Evaluating, isolating, and calibrating artificial intelligence roles in psychological research: A practical diagnostic framework*. PsyArXiv. https://doi.org/10.31234/osf.io/pze25_v1

It reproduces two parts of the article:

- **Box 1**, a self-contained R tutorial that simulates its own data and runs the checks for Gates 1 to 3, human-anchored calibration expressed in respondent equivalents, and a comparison of artificial intelligence (AI) item-correlation priors with non-AI shrinkage.
- **Supplement S1**, a Monte Carlo case study of AI item-correlation priors on two public Big Five datasets (`bfi` and `IPIP-50`), including a two-level training-data audit of SurveyBot3000.

## Contents

| Path | What it is |
| :--- | :--- |
| `code/box1_simulated_tutorial.R` | The Box 1 tutorial (base R plus `MASS`): the code printed in the article, preceded by a header comment. |
| `code/supplement_s1_case_study.qmd` | The Supplement S1 case study as a Quarto document: data download, training-data audit, simulations, tables, figures, and prediction verdicts. |
| `code/supplement_s1_case_study.html` | The rendered case study (self-contained HTML). |
| `outputs/case_study/cache/` | Cached results of every expensive step, each stored with a fingerprint of its settings and inputs: text embeddings and natural language inference (NLI) scores, SurveyBot3000 item embeddings, the training-corpus audit summary, reference factor solutions, the R = 500 simulation results, and the R = 20 Bayesian structural equation modeling (BSEM) demonstration. |
| `outputs/case_study/tables/` | The 12 diagnostic tables written by the case study (CSV). |
| `outputs/case_study/figures/` | Factor-recovery and item-pair similarity figures (PNG and PDF). |

`data/` is created on the first render and is not tracked by Git.
The processed `IPIP-50` responses (`outputs/case_study/cache/ipip50_complete_1to5.rds`) are not redistributed either; the first render rebuilds them from `data/`.

## Requirements

- R 4.6.0 was used.
  R 4.5 or later is recommended because the downloaded archive is verified with `tools::sha256sum()`; older versions run this check with the `digest` package if it is installed.
  The extracted data file is always checked against its MD5 checksum.
- Quarto 1.4 or later (1.9.38 was used).
- R packages from CRAN:

```r
install.packages(c("psych", "semanticfa", "GPArotation", "Matrix", "corpcor", "data.table",
                   "ggplot2", "patchwork", "rlang", "knitr", "rmarkdown", "RhpcBLASctl"))
```

Recomputing the cached steps from scratch additionally requires `callr`, `reticulate`, and `blavaan` (with `rstan`), a Python environment that `semanticfa` provisions automatically through `reticulate`, enough memory and disk for Qwen3-Embedding-8B, and access to the gated SurveyBot3000 repository on Hugging Face (see below).
The archived run computed the Python steps on Apple silicon through Metal Performance Shaders (MPS).
The SurveyBot3000 step requests the MPS device, so recomputing it on other hardware requires changing `device = "mps"` in the `surveybot-embeddings` chunk.

## Reproducing Supplement S1

From the repository root:

```sh
quarto render code/supplement_s1_case_study.qmd
```

On the first render, the document downloads `IPIP-FFM-data-8Nov2018.zip` (151 MB) from the Open-Source Psychometrics Project ([https://openpsychometrics.org/_rawdata/](https://openpsychometrics.org/_rawdata/)), checks its SHA-256 checksum (`d19ca933d974c371a48896c7dce61c005780953c21fe88bb9a95382d8ef22904`), and extracts `data-final.csv` and `codebook.txt` into `data/case_study/IPIP-FFM-data-8Nov2018/`.
To use a copy that you already downloaded, set `IPIP_FFM_ZIP=/path/to/IPIP-FFM-data-8Nov2018.zip`.

Every expensive step is cached in `outputs/case_study/cache/` with a fingerprint of its settings and inputs.
With the archived caches, a render takes a few minutes, needs neither Python nor access to the gated model, and rewrites the tables and figures in `outputs/case_study/` with identical values.
Three environment variables control the caches:

| Variable | Effect |
| :--- | :--- |
| `CASE_STUDY_STRICT_CACHE=1` | Stop with an error, instead of silently recomputing, if an archived cache no longer matches its inputs (for example, after a package update changes the random rotation starts). Recommended when checking reproducibility. |
| `CASE_STUDY_RECOMPUTE=1` | Recompute every cached step from scratch: roughly 40 to 50 CPU-minutes per worker for each dataset, plus about 3 hours for the BSEM demonstration. |
| `CASE_STUDY_WORKERS` | Number of parallel workers when recomputing (default 5). Replications are seeded individually, so results do not depend on it. |

For example:

```sh
CASE_STUDY_STRICT_CACHE=1 quarto render code/supplement_s1_case_study.qmd
```

### SurveyBot3000 (gated model)

SurveyBot3000 (Hommel & Arslan, 2025; [https://huggingface.co/magnolia-psychometrics/surveybot3000](https://huggingface.co/magnolia-psychometrics/surveybot3000), revision `be19bebe121334e33af677f225b02d5ff9e26d12`) is distributed under CC BY-NC 4.0 behind an access agreement.
This repository includes only the model's embeddings of the 75 items (the cosine similarity of two item embeddings is the predicted correlation) and summary counts from the audit of its item-pair corpus, so rendering does not require access.
To recompute the predictions or the audit, accept the access conditions on Hugging Face and set the `HF_TOKEN` environment variable (a token saved by the Hugging Face command-line login also works); the document then downloads the model and `data.training.csv` from the pinned revision.

## Reproducing Box 1

```sh
Rscript code/box1_simulated_tutorial.R
```

Expected output (R 4.6.0):

```
Gate 1 verbatim overlap proportion: 0
Gate 2 TOST p-value: 0.503 | Mean AI - human: 0.22 | 90% CI: 0.14 0.31 | Bounds (0.20 SD): +/- 0.22
Full-sample human effect: 0.35 | Unadjusted AI effect: 0.68 | Anchored effect: 0.4 | Respondent equivalents gained: 131.3
Gate 3 variance ratios: 0.35 0.27 0.41 0.24 0.32 | Cross-validated classifier AUC: 0.87
Off-diagonal RMSE | Unsigned AI: 0.189 | Raw pilot: 0.169 | No-AI shrinkage: 0.125 | Signed AI: 0.123
```

## How the outputs map to the article

The case study uses archived arm codes; Supplement S1 numbers the same estimators as Conditions 1 to 13.

| Arm code  | 0 | 1a | 1b | 1c | 2 | 3 | 4 | 5 | 5b | 5c | 5d | 6a | 6b |
| :-------- | - | -- | -- | -- | - | - | - | - | -- | -- | -- | -- | -- |
| Condition | 1 | 2  | 3  | 4  | 5 | 6 | 7 | 8 | 9  | 10 | 11 | 12 | 13 |

| Article content | Source in `outputs/case_study/` |
| :--- | :--- |
| Main-text summary of Supplement S1 (respondent equivalents lost or saved) | `tables/respondent_equivalents_and_premium.csv` (rule `CV`) |
| Table S1 (respondent equivalents and net AI premiums) | `tables/respondent_equivalents_and_premium.csv` (rule `CV`; rule `oracle` gives the oracle-λ premiums cited in the text) and `tables/summary_by_arm_n.csv` |
| Table S2 (SurveyBot3000 accuracy by partition status) | `tables/surveybot3000_accuracy_by_pair_status.csv`, `tables/surveybot3000_leakage_items.csv` |
| Source datasets and case counts in the SurveyBot3000 corpus (Gate 1, Level 1) | `tables/surveybot3000_leakage_datasets.csv` |
| Item-pair cosine and NLI diagnostics | `tables/pair_type_diagnostics.csv`; the shares of negative NLI signs by pair type are printed in the rendered HTML (chunk `similarity`) |
| Targets alone at λ = 1 | `tables/target_only_diagnostics.csv` |
| Reproduction of `semanticfa`'s published congruence | `tables/semanticfa_congruence_reproduction.csv` |
| Heywood cases and estimation diagnostics | `tables/arm0_estimation_diagnostics.csv`, `tables/summary_by_arm_n.csv` |
| Affine maps and positive-definite repair rates | `tables/affine_maps_and_projection_rates.csv` |
| BSEM demonstration (Conditions 12 and 13) | `tables/bsem_demonstration_bfi.csv` |
| Predictions P1 to P4 and post hoc checks | `tables/prediction_verdicts.csv` |
| Factor-congruence and item-pair similarity plots (cited in the Table S1 note) | `figures/case_study_phi_and_similarity.pdf` (also as PNG and per-dataset versions) |

## Data and model sources

- `bfi`: 25 International Personality Item Pool (IPIP) items from the Synthetic Aperture Personality Assessment (SAPA) project (Revelle et al., 2010), distributed with the R package `psych` (Revelle, 2026).
- `IPIP-50`: answers to the IPIP Big-Five Factor Markers (Goldberg, 1992), release of 8 November 2018 (Open-Source Psychometrics Project, 2018), downloaded at render time and not redistributed here.
- `semanticfa` (Yanitski & Westbury, 2026): the `IPIP-50` item text and scoring key, bundled Qwen3-Embedding-8B embeddings of the `IPIP-50` items, and the embedding and NLI scoring functions.
- Qwen3-Embedding-8B (Zhang et al., 2025; revision `1d8ad4ca9b3dd8059ad90a75d4983776a23d44af`) and `cross-encoder/nli-deberta-v3-base` (revision `6c749ce3425cd33b46d187e45b92bbf96ee12ec7`), run locally through `semanticfa`.
- SurveyBot3000 (Hommel & Arslan, 2025), as described above.

## Citation

Please cite the article above.
To cite the code and outputs, use `CITATION.cff` or:

Wang, Z. (2026). *ai-roles: Code and outputs for "Evaluating, isolating, and calibrating artificial intelligence roles in psychological research"* (Version 1.0.0) [Computer software]. Zenodo. https://doi.org/10.5281/zenodo.24738377

## License

The code is released under the MIT License (see `LICENSE`).
The cached SurveyBot3000 embeddings, and the results derived from them, were generated with a model licensed under CC BY-NC 4.0; reuse them in line with its non-commercial terms.

## Use of AI tools

The author used Google Gemini (Gemini 4 Carbon) and Anthropic Claude Code (Claude Opus 5.5) to generate and refactor the R and Quarto code.
The author ran all analyses locally and verified all outputs; see the article's Artificial Intelligence Disclosure for details.

## References

Goldberg, L. R. (1992). The development of markers for the Big-Five factor structure. *Psychological Assessment*, *4*(1), 26–42. https://doi.org/10.1037/1040-3590.4.1.26

Hommel, B. E., & Arslan, R. C. (2025). Language models accurately infer correlations between psychological items and scales from text alone. *Advances in Methods and Practices in Psychological Science*, *8*(4), Article 25152459251377093. https://doi.org/10.1177/25152459251377093

Open-Source Psychometrics Project. (2018). *Answers to the IPIP Big Five Factor Markers* [Data set]. https://openpsychometrics.org/_rawdata/IPIP-FFM-data-8Nov2018.zip

Revelle, W. (2026). *psych: Procedures for psychological, psychometric, and personality research* (Version 2.6.5) [R package]. Comprehensive R Archive Network. https://CRAN.R-project.org/package=psych

Revelle, W., Wilt, J., & Rosenthal, A. (2010). Individual differences in cognition: New methods for examining the personality-cognition link. In A. Gruszka, G. Matthews, & B. Szymura (Eds.), *Handbook of individual differences in cognition: Attention, memory, and executive control* (pp. 27–49). Springer. https://doi.org/10.1007/978-1-4419-1210-7_2

Yanitski, D., & Westbury, C. (2026). *semanticfa: An R package for response-free semantic factor analysis of psychometric scales*. arXiv. https://doi.org/10.48550/arXiv.2610.37494

Zhang, Y., Li, M., Long, D., Zhang, X., Lin, H., Yang, B., Xie, P., Yang, A., Liu, D., Lin, J., Huang, F., & Zhou, J. (2025). *Qwen3 Embedding: Advancing text embedding and reranking through foundation models*. arXiv. https://doi.org/10.48550/arXiv.2506.05176
