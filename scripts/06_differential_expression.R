library(limma)

# Load normalized expression data
normalized_data <- readRDS(
  "results/preprocessing/GSE117827_nasal_normalized.rds"
)

expression_matrix <- Biobase::exprs(normalized_data)

# Load nasal sample metadata
metadata <- read.csv(
  "data/metadata/GSE117827_nasal_samples.csv"
)

# Verify that samples are in the correct order
expression_ids <- sub("_.*", "", colnames(expression_matrix))

stopifnot(
  identical(expression_ids, metadata$geo_accession),
  !any(is.na(metadata$infection_group))
)

# Define infection groups
metadata$infection_group <- factor(
  metadata$infection_group,
  levels = c(
    "Virus_negative",
    "RSV",
    "Symptomatic_picornavirus",
    "Asymptomatic_picornavirus"
  )
)

# Create design matrix
design <- model.matrix(
  ~ 0 + infection_group,
  data = metadata
)

colnames(design) <- levels(metadata$infection_group)

# Define comparisons
contrasts <- makeContrasts(
  RSV_vs_control = RSV - Virus_negative,
  Picornavirus_vs_control =
    Symptomatic_picornavirus - Virus_negative,
  levels = design
)

# Fit linear models
fit <- lmFit(expression_matrix, design)
fit <- contrasts.fit(fit, contrasts)
fit <- eBayes(fit)

# Extract differential expression results
rsv_results <- topTable(
  fit,
  coef = "RSV_vs_control",
  number = Inf,
  adjust.method = "BH"
)

picornavirus_results <- topTable(
  fit,
  coef = "Picornavirus_vs_control",
  number = Inf,
  adjust.method = "BH"
)

# Create output directory
dir.create(
  "results/differential_expression",
  recursive = TRUE,
  showWarnings = FALSE
)

# Save results
write.csv(
  rsv_results,
  "results/differential_expression/RSV_vs_control.csv"
)

write.csv(
  picornavirus_results,
  "results/differential_expression/Picornavirus_vs_control.csv"
)

# Count statistically significant features (FDR < 0.05)
cat(
  "RSV significant features:",
  sum(rsv_results$adj.P.Val < 0.05, na.rm = TRUE),
  "\n"
)

cat(
  "Picornavirus significant features:",
  sum(picornavirus_results$adj.P.Val < 0.05, na.rm = TRUE),
  "\n"
)