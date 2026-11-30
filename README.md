# Microarray Analysis of Host Gene Expression During Respiratory Viral Infections

- Author: Stephanie Stamp Wberth
- Course: PLNTPTH 5006 — Practical Bioinformatics (Autumn 2026)
- Computing environment: Ohio Supercomputer Center (OSC), Pitzer cluster
- Dataset: [GSE117827](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE117827)

## Project Overview

This project aims to develop a reproducible workflow to analyze host gene expression during respiratory viral infections using the publicly available microarray dataset GSE117827 from NCBI GEO.

The dataset contains 50 microarray samples collected from 26 children, including nasal and blood samples. The analysis will focus on nasal samples and compare gene expression between children with respiratory syncytial virus (RSV) or symptomatic picornavirus infections and virus-negative controls.

## Repository Structure

```text
FP/
├── data/       # Raw data and sample metadata
├── doc/        # Proposal, progress report, and protocol
├── results/    # Analysis outputs and Slurm logs
├── scripts/    # Bash, R, and Quarto scripts
└── README.md
```

The `data/` and `results/` directories are excluded from Git because they contain large files or generated outputs.

## Workflow

The planned workflow consists of five steps:

1. **Data acquisition:** Download raw microarray data and metadata from NCBI GEO.
2. **Data extraction:** Extract CEL files from the raw data archive.
3. **Preprocessing:** Assess microarray quality and normalize gene expression data.
4. **Differential expression:** Identify differentially expressed genes using `limma` in R.
5. **Visualization and reporting:** Generate PCA plots, volcano plots, heatmaps, and a Quarto report.

The first two steps are implemented as Bash scripts submitted through Slurm on OSC. The remaining R analyses will be developed using Positron connected to OSC.

## Running the Workflow

The porject was developed on the Pitzer cluster at OSC.

To reproduce the completed workflow, navigate to the project directory and run:

```bash
sbatch scripts/01_download_data.sh
```

After the download job finishes successfully:

```bash
sbatch scripts/02_extract_data.sh
```

These scripts download GSE117827 and extract the 50 CEL files required for subsequent analysis.

Detailed instructions and expected outputs are available in [doc/protocol.md](doc/protocol.md).

## Project Documentation

- [Project proposal](doc/proposal.md)
- [FP2 progress report](doc/progress-report.md)
- [Analysis protocol](doc/protocol.md)

## Project Status

**FP2 — In progress (November 29, 2026)**

Completed:
- Downloaded raw microarray data and sample metadata.
- Extracted all 50 CEL files.
- Implemented and tested two Slurm jobs.

Planned:
- Microarray quality control and normalization.
- Differential expression analysis.
- Visualization and Quarto reporting.