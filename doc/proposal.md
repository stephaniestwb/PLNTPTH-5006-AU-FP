# Final Project Proposal

## 1. Project description

For my final project, I plan to develop a reproducible worflow to analyze host gene expression during respiratory viral infections. I will use the publicly available dataset GSE117827 from the NCBI Gene Expression Omnibus (GEO).

The dataset contains 50 human microarray samples collected from 26 children, including nasal and blood samples. The children were classified into four groups: respiratory syncytial virus (RSV) infection, symptomatic picornavirus infection, asymptomatic picornavirus infection and virus-negative controls. Gene expression was measured using the Affymetrix Human Clariom D microarray platform. The raw data are available as CEL files, with a total supplementary archive size of approximately 1.2 GB.

I plan to focus mainly on the nasal samples and compare gene expression between children with symptomatic respiratory viral infection and virus-negative controls.

The expected outputs include quality-control summaries, normalized gene expression data, tables of differentially expressed genes and visualizations such as PCA plots, volcano plots and heatmaps. I will document the workflow so that the analysis can be reproduced on OSC.

**Dataset:** https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE117827

## 2. Proposed technical workflow

1. **Data acquisiton:** Download the GSE117827 raw data and sample metadata from GEO using a shell script on OSC.

2. **Data organization:** Extract and organize the microarray files and create a metadata table that contains sample IDs. specimen types and infection groups.

3. **Quality control and normalization:** Use R and the appropriate Bioconductor packages to examine microarray quality and perform or verify RMA normalization. I plan to run the computational processing through OSC using Positron.

4. **Differential gene expression:** Use the R package `limma` to compare gene expression between RSV-infected and virus-negative children. 

5. **Visualization:** Use R and ggplot2 to generate PCA plots, volcano plots, heatmaps and summary tables.

6. **Reporting:** Create a Quarto document containing the analysis methods, results, figures and interpretation of the findings.

I will organize the project into separate directories for data, scripts, documentation and results. All analysis steps will be documented and the scripts will be tracked using Git and GitHub. the workflow will run on OSC using Slurm and available software models or contianers.

## 3. Uncertainties and potential challenges

One uncertainty is determining the most appropriate approach for procesing the raw Affymetrix microarray files. I have more experience working with sequencing data than microarray data, so I will need to familizarize myself with the relevant R and Bioconductor packages.

Another challenge may be selecting the appropriate sample groups and matching sample metadata to the expression files. The dataset contains a relatively small number of subjects in each infection group, which may limit the number of statistically significant genes identified.

I am also still learning how to integrate R and Quarto into a reproducible workflow on OSC. I plan to prioritize a complete, relatively simple analysis rather than making an unecessarily complex analysis to get the most out of the learning experience.

## 4. Motivation

I chose this project because I am interested in virology and understanding how viral infections affect host gene expression. Although my current research focuses mainly on viral genomics and metagenomics, I want to gain more experience analyzing host transcriptomic responses to infection.

This project will also allow me to practice several skills that were covered in this couse,  such as shell scripting, Slurm batch jobs, Git version control, R and Quarto. My main goal is to improve my ability to organize and execute reproducible bioinformatics workflows that I can apply to future research projects.