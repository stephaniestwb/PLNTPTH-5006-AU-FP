# Microarray analysis of host gene expression during respiratory viral infections

- Author: Stephanie Stamp Wberth
- Date created: 11/29/2026
- Date last modified: 11/29/2026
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
  - R and Bioconductor packages (planned for subsequent analysis)
- Run all commands from the OSC working directory listed above.
- Each script writes a Slurm log file to `results/preprocesing/logs`. Check the logs after each job finishes to confirm successful execution.

**Important:** Run the scripts in the order listed below. Wait for each Slurm job to finish successfully before submitting the next job.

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

*Not yet implemented*

The CEL files will be imported into R, assessed for quality and normalized using RMA-based approach with Bioconductor packages compatible with the Affymetrix Human Clariom D platform.

The preprocessing script will be executed through Slurm.

## Step 4: Differential expression analysis

*Not yet implemented*

Differential expression analysis will be performed using `limma` in R, focusing on nasal samples.

The planned comparisons are:

- RSV versus virus-negative controls.
- Symptomatic picornavirus versus virus-negative controls.

## Step 5: Visualization and reporting

*Not yet implemented*

The analysis will generate PCA plots, volcano plots, heatmaps and summary tables. Results will be documented in a Quarto report.