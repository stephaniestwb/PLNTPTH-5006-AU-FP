# Final Project 2: Progress Report

- Author: Stephanie Stamp Wberth
- Date created: 11/29/2026
- Date last modified: 11/29/2026
- This was run at the Pitzer cluster of the Ohio Supercomputer Center (<https://www.osc.edu>)
- OSC working dir: /fs/ess/PAS3493/people/stampwberth2025/FP
- GitHub repository: https://github.com/stephaniestwb/PLNTPTH-5006-AU-FP
- Dataset: GSE117827

## 1. Project overview

For my final project, I am developing a reproducible workflow to analyze host gene expression during respiratory viral infections using the publicly available microarray dataset GSE117827.

The dataset contains 50 samples from 26 children, including nasal and blood samples. I plan to focus on nasal samples and compare gene expression between children with RSV or symptomatic picornavirus infections and virus-negative controls.

So far, I have downloaded the raw microarray data and sample metadata and extracted the CEL files needed for the analysis. Both steps were completed using Bash scripts submitted as Slurm jobs on OSC.

## 2. Overview of scripts

### 01_download_data.sh - Completed

This script downloads the raw microarray data and sample metadata form NCBI GEO.

- Downloads the raw data archive containing CEL and CHP files.
- Downloads sample metadata in GEO SOFT format.
- Checks that the downloaded files are present and contain data.
- Runs as a Slurm batch job on OSC.

The original download of the GEO Series Matrix file returned HTTP 403. I modified the script to download the metadata using NCBI's GEO SOFT endpoint instead.

The script successfully downloaded the raw archive (approximately 1.2 GB) and metadata file (approximately 180 MB). The metadata contains 50 sample records.

### 02_extract_data.sh - Completed

This script extracts the compressed CEL files from the raw GEO archive.

- Uses `tar` to extract only files ending in `.CEL.gz`.
- Saved the extracted files in `data/raw/CEL/`.
- Counts the extracted files to check that all the expected samples are present.
- Runs as a Slurm batch job on OSC.

The script successfully extracted all 50 CEL files.

### 03_preprocess.R - Planned

This script will import the raw CEL files, assess sample quality and normalize gene expression data using an RMA-based approach.

I will use Bioconductor packages compatible with the Affymetrix Human Clariom D platform. 

The R scripts will be developed and executed using Positron connected to OSC, rather than submitted as separate Slurm batch jobs.

### 04_differential_expression.R - Planned

This script will use the limma R package to identify differentially expressed genes between infection groups.

I plan to focus on nasal samples and perform two comparisons:

- RSV versus virus-negative controls.
- Symptomatic picornavirus versus virus-negative controls.

The results will be saved as tables containing gene expression changes and statistical measures.

### 05_report.qmd - Planned

This Quarto document will summarize the analysis and generate figures and tables. Planned visualizations include PCA plots, volcano plots and heatmaps. The report will also include a desciption of the workflow and a biological interpretation of the results.

The report will be developed and rendered using Quarto through Positron.

## 3. To-do list

- [x] Create and organize the GitHub repository.
- [x] Download the raw microarray data and sample metadata.
- [x] Extract all 50 CEL files.
- [x] Implement and test Slurm jobs.
- [x] Create the initial project protocol.
- [ ] Prepare a sample metadata table.
- [ ] Develop the preprocessing and normalization script.
- [ ] Perform differential expression analysis.
- [ ] Generate figures and summary tables.
- [ ] Create the final Quarto report.

## 4. Response to FP1 feedback

During the FP1 discussion, it was suggested that I incorporate Slurm jobs into the project.

to address this, I modified the workflow so that the data acquisition and extraction are performed using Bash scripts submitted though Slurm on OSC. Both jobs have been executed successfully.

Other than this suggestion, the instructors were satisfied with the proposed project, so I decided to keep the original dataset and overall analysis plan.

## 5. Remaining uncertainties
My main uncertainty is selecting the appropriate Bioconductor packages for preprocessing Affymetrix Human Clariom D microarrays.

I will also need to examine the sample metadata carefully to determine which samples belong to each infection group and whether any additional factors need to be considered in the differential expression analysis.