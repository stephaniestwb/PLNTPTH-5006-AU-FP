# Microarray analysis of host gene expression during respiratory viral infections

- Author: Stephanie Stamp Wberth
- Date created: 11/29/2026
- Date last modified: 12/13/2026
- This was run at the Pitzer cluster of the Ohio Supercomputer Center (<https://www.osc.edu>)
- OSC working dir: /fs/ess/PAS3493/people/stampwberth2025/FP
- GitHub repository: https://github.com/stephaniestwb/PLNTPTH-5006-AU-FP
- Dataset: GSE117827

## Prerequisites

- **Input files**:
  - Raw microarray data and sample metadata are downloaded from MCBI GEO using `scripts/01_download_data.sh`
  - The raw archive contains CEL and CHP files from the Affymetrix Human Clariom D platform

- **Software**:
  - Bash
  - Slurm
  - R and Bioconductor packages (`oligo`, `pd.clariom.d.human`, `limma`, `ggplot2`, and `knitr`)
  - Quarto for generating the final HTML report

- Run all commands from the OSC working directory listed above.
- The data download and extraction scripts are submitted through Slurm. Their log files are stored in `results/preprocessing/logs/`.
- The remaining analyses were performed using R through Positron on OSC.
- Verify the expected output files after completing each step.

**Important:** Execute the scripts in numerical order. Wait for the data download and extraction Slurm jobs to finish successfully before proceeding to the R analyses.

## Step 1: Download raw microarray data and metadata

The raw microarray data and sample metadata are downloaded from NCBI GEO using a Bash script.

```bash
sbatch scripts/01_download_data.sh
```

The script downloads:

- `data/raw/GSE117827_RAW.tar`
- `data/metadata/GSE117827_metadata.soft`

The original GEO Series Matrix download returned HTTP 403. Therefore, sample metadata are downloaded using NCBI's GEO SOFT endpoint.

After the job finishes, verify the downloaded files:

```bash
ls -lh data/raw/ data/metadata/
```

Check that the metadata contain 50 GEO sample records:

```bash
grep -c '^\^SAMPLE = GSM' data/metadata/GSE117827_metadata.soft
```

**Expected result:** 50 samples.

## Step 2: Extract raw CEL files

The raw archive contains compressed CEL and CHP files. Only CEL files are extracted for subsequent preprocessing and normalization

```bash
sbatch scripts/02_extract_data.sh
```

The script extracts the CEL files into `data/raw/CEL/`.

After the job finishes, verify the extracted files:

```bash
ls data/raw/CEL/*.CEL.gz | wc -l
```

**Expected result:** 50 CEL files.

## Step 3: Microarray preprocessing and normalization

The raw CEL files were processed in R using the Bioconductor packages `oligo` and `pd.clariom.d.human`, which support Affymetrix Human Clariom D microarrays.

### 3.1 Prepare sample metadata

The GEO SOFT metadata file was parsed to identify sample type, viral infection status, and symptoms.

Run:

```bash
Rscript scripts/03_prepare_metadata.R
```

This script produces:

- `data/metadata/GSE117827_samples.csv` — Metadata for all 50 samples.
- `data/metadata/GSE117827_nasal_samples.csv` — Metadata for the 26 nasal samples.

The nasal samples were assigned to four groups:

| Infection group           | Samples |
|---------------------------|--------:|
| RSV                       |    6    |
| Symptomatic picornavirus  |    9    |
| Asymptomatic picornavirus |    5    |
| Virus-negative controls   |    6    |

### 3.2 Perform RMA normalization

Run:

```bash
Rscript scripts/04_preprocess.R
```

The script identifies the 26 nasal CEL files using their GEO accession numbers and imports them into R.

Robust Multi-array Average (RMA) preprocessing includes:

1. Background correction to reduce technical background signal.
2. Quantile normalization to make expression distributions comparable across arrays.
3. Summarization to calculate expression measurements for microarray features.

The normalized expression values are reported on the log2 scale.

The resulting expression matrix contains **138,745 features across 26 nasal samples**.

### 3.3 Verify preprocessing outputs

The preprocessing outputs are saved as:

- `results/preprocessing/GSE117827_nasal_normalized.rds`
- `results/preprocessing/GSE117827_nasal_expression.csv`

Confirm that the files exist:

```bash
ls -lh results/preprocessing/
```

### 3.4 Quality control and PCA

Run:

```bash
Rscript scripts/05_quality_control.R
```

Quality control included examining normalized expression distributions and performing principal component analysis (PCA).

PCA was performed using `prcomp()` with centered features and without scaling each feature to unit variance.

The first two principal components explained:

- PC1: 24.6%
- PC2: 10.7%
- Combined: 35.3%

The infection groups overlapped in the PCA projection.

The generated figures are:

- `results/figures/normalized_expression_boxplot.png`
- `results/figures/nasal_pca.png`

The normalized expression boxplot is useful for identifying unusually different sample distributions, although quantile normalization itself makes distributions similar.

## Step 4: Differential expression analysis

Differential expression analysis was performed using the Bioconductor package `limma` to identify microarray expression features associated with respiratory viral infection.

The analysis focused on two comparisons:

1. RSV versus virus-negative controls (6 vs. 6 samples).
2. Symptomatic picornavirus versus virus-negative controls (9 vs. 6 samples).

The five asymptomatic picornavirus samples were retained for exploratory analyses but were not included in the primary differential expression comparisons.

### 4.1 Run differential expression analysis

Run:

```bash
Rscript scripts/06_differential_expression.R
```

The script uses the RMA-normalized expression matrix and sample metadata generated during preprocessing.

### 4.2 Statistical methodology

Differential expression was assessed using `limma`, which fits linear models to the expression values for each microarray feature.

The analysis involved:

1. Constructing a design matrix based on the infection groups.
2. Defining contrasts comparing each symptomatic infection group against virus-negative controls.
3. Fitting linear models to the normalized expression data.
4. Applying empirical Bayes moderation to improve variance estimation across features.
5. Adjusting p-values for multiple testing using the Benjamini–Hochberg false discovery rate (FDR) method.

Statistical significance was defined as:

- Adjusted p-value (FDR) < 0.05.

Positive log2 fold changes indicate higher expression in the infection group relative to controls, while negative values indicate lower expression.

### 4.3 Differential expression results

The analysis identified the following significant microarray features:

| Comparison                            | Significant features | Upregulated | Downregulated |
|---------------------------------------|---------------------:|------------:|--------------:|
| RSV vs. controls                      |         2,671        |     409     |     2,262     |
| Symptomatic picornavirus vs. controls |         1,807        |     110     |     1,697     |

Both comparisons identified significant expression differences, with more downregulated than upregulated features.

These counts represent microarray expression features rather than necessarily unique genes.

### 4.4 Output files

The script generates three CSV files:

- `results/differential_expression/RSV_vs_control.csv`
- `results/differential_expression/Picornavirus_vs_control.csv`
- `results/differential_expression/DE_summary.csv`

The comparison-specific files contain differential expression statistics, including log2 fold changes, p-values, and adjusted p-values.

The summary file contains the numbers of significant, upregulated, and downregulated features for each comparison.

### 4.5 Verify the outputs

Check that the files were generated:

```bash
ls -lh results/differential_expression/
```

Inspect the summary table:

```bash
cat results/differential_expression/DE_summary.csv
```

### 4.6 Interpretation and limitations

The analysis identified infection-associated differences in nasal host gene expression. However, several limitations should be considered:

- Sample sizes were relatively small.
- The statistical models did not adjust for potential confounding variables such as age, sex, or technical effects.
- The symptomatic picornavirus group included multiple virus types.
- Microarray features were not comprehensively annotated to unique genes.

The results are exploratory and should not be interpreted as demonstrating causal effects of infection.

## Step 5: Visualization and reporting

The final analysis outputs were visualized using R and documented in a reproducible HTML report generated with Quarto.

Visualizations included volcano plots for the two differential expression comparisons and a heatmap of selected expression features. The quality-control plots and PCA were generated during Step 3.

### 5.1 Generate volcano plots

Run:

```bash
Rscript scripts/07_visualize_de.R
```

The script reads the differential expression results generated in Step 4 and produces a volcano plot for each comparison.

Volcano plots display:

- Log2 fold change on the x-axis.
- Negative log10 p-value on the y-axis.
- Differential expression significance according to the analysis criteria.

These plots help visualize the magnitude and statistical significance of expression differences between infected samples and virus-negative controls.

The resulting figures are:

- `results/figures/volcano_RSV.png`
- `results/figures/volcano_picornavirus.png`

### 5.2 Generate the expression heatmap

Run:

```bash
Rscript scripts/08_heatmap.R
```

The script generates a heatmap of selected expression features using the normalized microarray data.

The heatmap provides an overview of expression patterns across the 26 nasal samples, including all four infection groups.

The resulting figure is:

- `results/figures/heatmap_top_features.png`

The heatmap is intended for exploratory visualization rather than formal classification of infection groups.

### 5.3 Verify generated figures

Confirm that the five expected figures exist:

```bash
ls -lh results/figures/
```

Expected PNG files:

1. `normalized_expression_boxplot.png`
2. `nasal_pca.png`
3. `volcano_RSV.png`
4. `volcano_picornavirus.png`
5. `heatmap_top_features.png`

The first two figures were generated during quality control, while the remaining three were generated during visualization.

### 5.4 Generate the Quarto HTML report

The final report was written using Quarto to combine the methodology, analysis results, summary tables, and figures into a single document.

The Quarto source file is:

- `scripts/09_report.qmd`

Render the report from the project root:

```bash
quarto render scripts/09_report.qmd
```

The generated report is:

- `scripts/09_report.html`

The report includes:

1. Introduction and dataset description.
2. Sample groups and study comparisons.
3. Microarray preprocessing and quality control results.
4. Principal component analysis.
5. Differential expression results.
6. Volcano plots and expression heatmap.
7. Discussion, limitations, and conclusions.
8. Reproducibility information.

The report uses embedded resources, allowing the resulting HTML file to be viewed independently without downloading the original PNG figures.

### 5.5 Verify the final report

Confirm that the HTML report was generated:

```bash
ls -lh scripts/09_report.html
```

Open `scripts/09_report.html` in a web browser and verify that the tables, figures, and text display correctly.

### 5.6 Final outputs and reproducibility

The completed workflow produces:

- Processed metadata for all 50 GEO samples and the 26 nasal samples.
- RMA-normalized microarray expression data.
- Differential expression statistics for two infection comparisons.
- Five PNG figures.
- A self-contained Quarto HTML report.

The `data/` and `results/` directories are excluded from Git version control through `.gitignore`. The analysis scripts, documentation, and Quarto source file are retained in the project repository.

The analysis can be reproduced by obtaining the original GEO dataset and executing the scripts in numerical order using the required software dependencies.
