#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --mail-type=FAIL
#SBATCH  --output=results/preprocessing/logs/slurm-data-download-%j.out
set -euo pipefail

RAW_DIR="data/raw"
METADATA_DIR="data/metadata"

GSE="GSE117827"
BASE_URL="https://ftp.ncbi.nlm.nih.gov/geo/series/GSE117nnn/${GSE}/suppl"
METADATA_URL="https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=${GSE}&targ=gsm&view=full&form=text"

# Create directories if needed
mkdir -p "$RAW_DIR" "$METADATA_DIR"

# Download supplementary archive
echo "Downloading raw microarray data..."
wget -c "${BASE_URL}/${GSE}_RAW.tar" -O "${RAW_DIR}/${GSE}_RAW.tar"

# Download GEO series matrix metadata
echo "Downloading sample metadata..."

# Using curl and .soft because wget showed an error
curl -fL --retry 3 "$METADATA_URL" -o "${METADATA_DIR}/${GSE}_metadata.soft"

# Check donwloaded files
echo "Checking downloaded files"
ls -lh "$RAW_DIR" "$METADATA_DIR"

echo "Downloads completed"