# Preprocess microarray nasal data

library(oligo)
library(pd.clariom.d.human)

# Load nasal sample metadata
metadata <- read.csv("data/metadata/GSE117827_nasal_samples.csv")

# Identify compressed CEL files
cel_files <- list.files(
  "data/raw/CEL",
  pattern = "\\.CEL\\.gz$",
  full.names = TRUE
)

# Extract GEO accession from each CEL filename
cel_ids <- sub("_.*", "", basename(cel_files))

# Match metadata accessions to CEL filenames
nasal_files <- cel_files[
  match(metadata$geo_accession, cel_ids)
]

# Verify that every nasal sample has a CEL file
stopifnot(
  length(nasal_files) == 26,
  !any(is.na(nasal_files))
)

cat("Nasal CEL files:", length(nasal_files), "\n")

# Import raw CEL files
raw_data <- read.celfiles(nasal_files)

# Check imported data
raw_data
dim(raw_data)

# RMA normalization at the gene level
normalized_data <- rma(raw_data, target = "core")

# Examine normalized expression data
normalized_data

# Extract expression matrix
expression_matrix <- exprs(normalized_data)

# Check dimensions
dim(expression_matrix)

# Save normalized expression data
saveRDS(
  normalized_data,
  "results/preprocessing/GSE117827_nasal_normalized.rds"
)

write.csv(
  expression_matrix,
  "results/preprocessing/GSE117827_nasal_expression.csv"
)
