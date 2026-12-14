# Microarray Analysis of Host Gene Expression During Respiratory Viral Infections

- **Author:** Stephanie Stamp Wberth
- **Course:** PLNTPTH 5006 — Practical Bioinformatics (Autumn 2026)
- **Computing environment:** Ohio Supercomputer Center (OSC), Pitzer cluster
- **Dataset:** [GSE117827](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE117827)

## Project Overview

This project develops a reproducible workflow to analyze host gene expression during respiratory viral infections using the publicly available microarray dataset GSE117827 from NCBI GEO.

The dataset contains 50 microarray samples collected from 26 children, including nasal and blood samples. The analysis focuses on nasal samples and compare gene expression between children with respiratory syncytial virus (RSV) or symptomatic picornavirus infections and virus-negative controls.

## Sample Groups

The 26 nasal samples from GSE117827 were classified into four infection groups using the GEO sample metadata.

| Infection group           | Samples |
|---------------------------|--------:|
| RSV                       |    6    |
| Symptomatic picornavirus  |    9    |
| Asymptomatic picornavirus |    5    |
| Virus-negative controls   |    6    |
| **Total**                 | **26**  |

### Primary Comparisons

Differential expression analysis focused on two comparisons:

1. **RSV vs. virus-negative controls** (6 vs. 6 samples)
2. **Symptomatic picornavirus vs. virus-negative controls** (9 vs. 6 samples)

The asymptomatic picornavirus samples were retained for exploratory analyses, including principal component analysis (PCA) and heatmap visualization, but were not included in the primary differential expression contrasts.

The symptomatic picornavirus group includes multiple picornavirus types, so the results should not be interpreted as specific to a single virus.

## Analysis Workflow

The analysis was performed using Bash, R, Bioconductor, and Quarto on the Ohio Supercomputer Center (OSC).

The workflow consisted of the following steps:

1. **Data acquisition:** Downloaded the raw GSE117827 microarray files and GEO sample metadata using a Bash script submitted through Slurm.
2. **Metadata preparation:** Extracted sample information from GEO SOFT metadata and selected the 26 nasal samples.
3. **Preprocessing:** Imported the raw CEL files using `oligo` and performed Robust Multi-array Average (RMA) background correction, quantile normalization, and expression summarization.
4. **Quality control:** Examined normalized expression distributions and assessed sample-level variation using principal component analysis (PCA).
5. **Differential expression:** Used `limma` linear models with empirical Bayes moderation to compare the two symptomatic infection groups against virus-negative controls.
6. **Visualization:** Generated volcano plots and a heatmap of selected differentially expressed features.
7. **Reporting:** Created a reproducible HTML report using Quarto.


## Summary of Results

### Microarray Preprocessing

RMA preprocessing produced a normalized expression matrix containing **138,745 microarray expression features across 26 nasal samples**.

The normalized expression distributions were similar across samples, as expected following quantile normalization.

### Principal Component Analysis

PCA was performed to examine variation in gene expression across the nasal samples.

- PC1 explained 24.6% of total expression variation.
- PC2 explained 10.7% of total expression variation.
- Together, the first two principal components explained 35.3% of the variation.

The infection groups overlapped in the PCA projection, indicating that the largest axes of expression variation did not clearly separate samples by infection group.

### Differential Expression Analysis

Differential expression analysis was performed using `limma`. Statistical significance was defined using a Benjamini–Hochberg adjusted p-value (FDR) < 0.05.

| Comparison | Significant features | Upregulated | Downregulated |
|---|---:|---:|---:|
| RSV vs. virus-negative controls | 2,671 | 409 | 2,262 |
| Symptomatic picornavirus vs. virus-negative controls | 1,807 | 110 | 1,697 |

Both comparisons identified significant expression differences, with more downregulated than upregulated features.

These results represent **microarray expression features rather than necessarily unique genes**.

### Limitations

The analysis was exploratory and had several limitations:

- Small sample sizes, particularly for RSV and virus-negative controls.
- No adjustment for potential confounding variables such as age, sex, or technical effects.
- Multiple picornavirus types combined within the symptomatic picornavirus group.
- Microarray feature identifiers were not comprehensively mapped to unique genes.

Consequently, the results should not be interpreted as evidence of specific causal mechanisms.

## Repository Structure

```text
FP/
├── README.md
├── _quarto.yml
├── data/
│   ├── raw/
│   │   └── CEL/
│   └── metadata/
│       └── GSE117827_nasal_samples.csv
├── doc/
│   ├── proposal.md
│   ├── progress-report.md
│   └── protocol.md
├── results/
│   ├── preprocessing/
│   ├── differential_expression/
│   └── figures/
└── scripts/
    ├── 01_download_data.sh
    ├── 02_extract_data.sh
    ├── 03_prepare_metadata.R
    ├── 04_preprocess.R
    ├── 05_quality_control.R
    ├── 06_differential_expression.R
    ├── 07_visualize_de.R
    ├── 08_heatmap.R
    ├── 09_report.qmd
    └── 09_report.html
```

### Data and Generated Results

The `data/` and `results/` directories are excluded from version control through `.gitignore` because they contain large input files and generated analysis outputs.

These directories exist in the working project on OSC but are not included in the GitHub repository.

The analysis scripts, documentation, and Quarto source file are maintained in GitHub. The excluded data and results can be recreated by following the instructions in `doc/protocol.md`.

### Directory Descriptions

- **`data/raw/`** — Downloaded GEO files and extracted CEL files.
- **`data/metadata/`** — Processed sample metadata used in the analysis.
- **`doc/`** — Project proposal, progress report, and reproducibility protocol.
- **`results/preprocessing/`** — Saved normalized expression data and preprocessing outputs.
- **`results/differential_expression/`** — Differential expression results for the primary comparisons.
- **`results/figures/`** — Quality-control plots, PCA, volcano plots, and heatmap.
- **`scripts/`** — Bash and R scripts, along with the Quarto report.

## Reproducing the Analysis

The analysis was developed and executed on the Ohio Supercomputer Center (OSC) Pitzer cluster using Bash, Slurm, R, and Bioconductor.

For detailed instructions, see [doc/protocol.md](doc/protocol.md).

### 1. Clone the Repository

```bash
git clone https://github.com/stephaniestwb/PLNTPTH-5006-AU-FP.git
cd PLNTPTH-5006-AU-FP
```

### 2. Download and Extract the Data

Download the GEO dataset using the Slurm-enabled Bash script:

```bash
sbatch scripts/01_download_data.sh
```

After the download job finishes successfully, extract the CEL files:

```bash
bash scripts/02_extract_data.sh
```

The raw data are not included in the GitHub repository because of their size.

### 3. Prepare the Sample Metadata

```bash
Rscript scripts/03_prepare_metadata.R
```

This script creates the metadata table for the 26 nasal samples.

### 4. Preprocess the Microarray Data

```bash
Rscript scripts/04_preprocess.R
```

This step imports the nasal CEL files and performs RMA normalization.

### 5. Run the Statistical Analyses

Run the remaining R scripts in numerical order:

```bash
Rscript scripts/05_quality_control.R
Rscript scripts/06_differential_expression.R
Rscript scripts/07_visualize_de.R
Rscript scripts/08_heatmap.R
```

These scripts generate the PCA, differential expression results, volcano plots, and heatmap.

### 6. Generate the HTML Report

The final report is created using Quarto:

```bash
quarto render scripts/09_report.qmd
```

The resulting file is:

```text
scripts/09_report.html
```

The HTML report contains the analysis summaries, tables, and five embedded figures. It can be opened in a web browser without separately downloading the PNG files.

## Analysis Outputs

The workflow generates processed metadata, normalized expression data, differential expression results, figures, and a final HTML report.

### Processed Data

| File                                                   | Description                                         |
|--------------------------------------------------------|-----------------------------------------------------|
| `data/metadata/GSE117827_samples.csv`                  | Metadata for all 50 GEO samples                     |
| `data/metadata/GSE117827_nasal_samples.csv`            | Metadata for the 26 nasal samples                   |
| `results/preprocessing/GSE117827_nasal_normalized.rds` | RMA-normalized microarray data saved as an R object |
| `results/preprocessing/GSE117827_nasal_expression.csv` | Normalized expression matrix exported as CSV        |

### Differential Expression Results

| File                                                          | Description                                                               |
|---------------------------------------------------------------|---------------------------------------------------------------------------|
| `results/differential_expression/RSV_vs_control.csv`          | Differential expression statistics for RSV versus virus-negative controls |
| `results/differential_expression/Picornavirus_vs_control.csv` | Differential expression statistics for symptomatic picornavirus versus virus-negative controls |
| `results/differential_expression/DE_summary.csv`              | Summary of significant expression features for both comparisons           |

### Figures

The workflow produces five PNG figures:

1. `normalized_expression_boxplot.png` — Distribution of normalized expression values across nasal samples.
2. `nasal_pca.png` — Principal component analysis colored by infection group.
3. `volcano_RSV.png` — Differential expression results for RSV versus controls.
4. `volcano_picornavirus.png` — Differential expression results for symptomatic picornavirus versus controls.
5. `heatmap_top_features.png` — Heatmap of selected expression features across the 26 nasal samples.

All five figures are saved in `results/figures/`.

The directory also contains `nasal_sample_summary.csv`, a sample-group summary.

### Final Report

The final report was generated using Quarto from `scripts/09_report.qmd`.

The resulting [`scripts/09_report.html`](scripts/09_report.html) includes the analysis descriptions, summary tables, and five embedded figures. It can be opened independently in a web browser without the original PNG files.

Instructions for rendering the report are provided in the Reproducing the analysis section.

## Software and Dependencies

The workflow was developed on the Ohio Supercomputer Center (OSC) Pitzer cluster.

### Computing Environment

- **Operating system:** Linux (Red Hat Enterprise Linux 9)
- **Job scheduler:** Slurm
- **Programming languages:** Bash and R
- **R version:** 4.6.1
- **Reporting:** Quarto 1.8.25
- **Development environment:** Positron and OSC

### R Packages

The main R and Bioconductor packages used in the analysis include:

| Package | Purpose |
|---|---|
| `oligo` | Import and preprocess Affymetrix microarray CEL files |
| `pd.clariom.d.human` | Platform-design information for Human Clariom D arrays |
| `limma` | Differential expression analysis using linear models and empirical Bayes moderation |
| `ggplot2` | Data visualization |
| `knitr` | Tables and report generation |

Additional packages may be required by individual scripts.

## Data Availability

The analysis uses publicly available microarray data from NCBI Gene Expression Omnibus (GEO).

- **GEO accession:** [GSE117827](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE117827)
- **Platform:** Affymetrix Human Clariom D
- **Original dataset:** 50 samples
- **Samples analyzed:** 26 nasal samples

The original data can be obtained from GEO. Raw data and generated analysis results are not stored in this GitHub repository.

## Project Documentation

Additional information is available in the `doc/` directory:

- [Project proposal](doc/proposal.md)
- [FP2 progress report](doc/progress-report.md)
- [Analysis protocol](doc/protocol.md)

The final Quarto report is available at [`scripts/09_report.html`](scripts/09_report.html).

## AI Use Statement

No AI was used for the completion of this project. All analyses, code, and documentation were developed by the author without the assistance of AI tools.