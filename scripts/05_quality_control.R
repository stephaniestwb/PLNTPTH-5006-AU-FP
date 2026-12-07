# Quality control of normalized nasal microarray data

library(oligo)
library(ggplot2)

# Load normalized expression data
normalized_data <- readRDS("results/preprocessing/GSE117827_nasal_normalized.rds")

# Extract expression matrix
expression_matrix <- exprs(normalized_data)

# Load nasal sample metadata
metadata <- read.csv("data/metadata/GSE117827_nasal_samples.csv")

# Check dimensions
dim(expression_matrix)
nrow(metadata)

# Extract GEO accessions from expression matrix column names
expression_ids <- sub("_.*", "", colnames(expression_matrix))

# Verify that expression data and metadata are aligned
stopifnot(
  identical(expression_ids, metadata$geo_accession)
)

cat("Expression data and metadata are aligned.\n")

# Boxplot of normalized expression distributions
png(
  "results/figures/normalized_expression_boxplot.png",
  width = 1400,
  height = 700,
  res = 120
)

par(mar = c(12, 4, 4, 2))

boxplot(
  expression_matrix,
  outline = FALSE,
  names = metadata$geo_accession,
  las = 2,
  cex.axis = 0.7,
  main = "Normalized Expression Across Nasal Samples",
  xlab = "",
  ylab = "Log2 Expression"
)

dev.off()

# Principal Component Analysis (PCA)
# Perform PCA using samples as rows and expression features as columns
pca <- prcomp(
  t(expression_matrix),
  center = TRUE,
  scale. = FALSE
)

# Calculate the percentage of variance explained
variance <- 100 * pca$sdev^2 / sum(pca$sdev^2)

# Create a data frame for plotting
pca_data <- data.frame(
  PC1 = pca$x[, 1],
  PC2 = pca$x[, 2],
  infection_group = metadata$infection_group
)

# Generate PCA plot
pca_plot <- ggplot(
  pca_data,
  aes(x = PC1, y = PC2, color = infection_group)
) +
  geom_point(size = 3) +
  labs(
    title = "PCA of Nasal Gene Expression",
    x = paste0("PC1 (", round(variance[1], 1), "%)"),
    y = paste0("PC2 (", round(variance[2], 1), "%)"),
    color = "Infection Group"
  ) +
  scale_color_discrete(
    labels = c(
      "Asymptomatic picornavirus",
      "RSV",
      "Symptomatic picornavirus",
      "Virus-negative"
    )
  ) +
  theme_bw()

print(pca_plot)

# Save plot
ggsave(
  "results/figures/nasal_pca.png",
  plot = pca_plot,
  width = 9,
  height = 6,
  dpi = 300
)

