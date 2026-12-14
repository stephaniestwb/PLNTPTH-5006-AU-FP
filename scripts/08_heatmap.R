library(oligo)
library(pheatmap)

# Load normalized expression data
normalized_data <- readRDS(
  "results/preprocessing/GSE117827_nasal_normalized.rds"
)

expression_matrix <- Biobase::exprs(normalized_data)

 # Load metadata
 metadata <- read.csv(
   "data/metadata/GSE117827_nasal_samples.csv"
 )

# Load differential expression results
rsv_results <- read.csv(
  "results/differential_expression/RSV_vs_control.csv"
)

picornavirus_results <- read.csv(
  "results/differential_expression/Picornavirus_vs_control.csv"
)

# The first column contains feature IDs from the row names
colnames(rsv_results)[1] <- "feature_id"
colnames(picornavirus_results)[1] <- "feature_id"

# Select top significant features from each comparison
top_rsv <- rsv_results[
  order(rsv_results$adj.P.Val),
  ][1:25, "feature_id"]

top_picornavirus <- picornavirus_results[
  order(picornavirus_results$adj.P.Val),
  ][1:25, "feature_id"]

# Combine and keep unique features
top_features <- unique(c(top_rsv, top_picornavirus))

# Subset expression matrix
heatmap_matrix <- expression_matrix[top_features, ]

# Z-score by feature (row)
heatmap_matrix_scaled <- t(scale(t(heatmap_matrix)))

# Remove rows with NA values after scaling
heatmap_matrix_scaled <- heatmap_matrix_scaled[
  complete.cases(heatmap_matrix_scaled),
  ]

# Build column annotation
annotation_col <- data.frame(
  Infection_Group = metadata$infection_group
)

rownames(annotation_col) <- colnames(heatmap_matrix_scaled)

# Use shorter GEO accession numbers as sample labels
colnames(heatmap_matrix_scaled) <- sub(
  "_.*",
  "",
  colnames(heatmap_matrix_scaled)
)

# Update annotation row names to match
rownames(annotation_col) <- colnames(heatmap_matrix_scaled)

# Create output directory if needed
dir.create("results/figures", recursive = TRUE, showWarnings = FALSE)

# Save heatmap
# Save heatmap using ragg
ragg::agg_png(
  filename = "results/figures/heatmap_top_features.png",
  width = 1800,
  height = 1400,
  res = 200
)

pheatmap(
  heatmap_matrix_scaled,
  annotation_col = annotation_col,
  show_rownames = FALSE,
  fontsize_col = 8,
  main = "Top Differentially Expressed Features Across Nasal Samples",
  clustering_method = "complete",
  scale = "none"
)

dev.off()