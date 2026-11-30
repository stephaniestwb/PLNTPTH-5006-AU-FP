#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --job-name=extract-cel
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --time=01:00:00
#SBATCH --mail-type=FAIL
#SBATCH --output=results/preprocessing/logs/slurm-extract-%j.out

set -euo pipefail

GSE="GSE117827"
ARCHIVE="data/raw/${GSE}_RAW.tar"
CEL_DIR="data/raw/CEL"

# Create output directory
mkdir -p "$CEL_DIR"

# Extract compressed CEL files only
echo "Extracting CEL files..."

tar -xf "$ARCHIVE" -C "$CEL_DIR" --wildcards '*.CEL.gz'

# Count extracted files
CEL_COUNT=$(ls "$CEL_DIR"/*.CEL.gz | wc -l)

echo "Extracted ${CEL_COUNT} CEL files."

echo "Extraction completed successfully."