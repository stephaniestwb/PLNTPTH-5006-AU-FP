library(ggplot2)

# Load differential expression results
rsv_results <- read.csv(
  "results/differential_expression/RSV_vs_control.csv"
)

picornavirus_results <- read.csv(
  "results/differential_expression/Picornavirus_vs_control.csv"
)

# Function to create a volcano plot
make_volcano <- function(results, title, filename) {

  # Classify expression features
  results$regulation <- "Not significant"

  results$regulation[
    results$adj.P.Val < 0.05 & results$logFC > 0
  ] <- "Upregulated"

  results$regulation[
    results$adj.P.Val < 0.05 & results$logFC < 0
  ] <- "Downregulated"

  # Create volcano plot
  p <- ggplot(
    results,
    aes(
      x = logFC,
      y = -log10(adj.P.Val),
      color = regulation
    )
  ) +
    geom_point(alpha = 0.5, size = 0.8) +
    scale_color_manual(
      values = c(
        "Downregulated" = "#3B82F6",
        "Not significant" = "gray75",
        "Upregulated" = "#DC2626"
      )
    ) +
    geom_hline(
      yintercept = -log10(0.05),
      linetype = "dashed"
    ) +
    labs(
      title = title,
      x = "Log2 Fold Change",
      y = "-Log10 Adjusted P-value",
      color = "Expression"
    ) +
    theme_bw()

  # Display plot
  print(p)

  # Save plot
  ggsave(
    filename,
    plot = p,
    width = 8,
    height = 6,
    dpi = 300
  )
}

# Create output directory
dir.create(
  "results/figures",
  recursive = TRUE,
  showWarnings = FALSE
)

# RSV comparison
make_volcano(
  rsv_results,
  "RSV vs. Virus-Negative Controls",
  "results/figures/volcano_RSV.png"
)

# Symptomatic picornavirus comparison
make_volcano(
  picornavirus_results,
  "Symptomatic Picornavirus vs. Virus-Negative Controls",
  "results/figures/volcano_picornavirus.png"
)

table(
  RSV = ifelse(
    rsv_results$adj.P.Val < 0.05,
    ifelse(rsv_results$logFC > 0, "Up", "Down"),
    "Not significant"
  )
)

table(
  Picornavirus = ifelse(
    picornavirus_results$adj.P.Val < 0.05,
    ifelse(picornavirus_results$logFC > 0, "Up", "Down"),
    "Not significant"
  )
)

# Summarize differential expression results
summarize_de <- function(results) {
  c(
    Upregulated = sum(
      results$adj.P.Val < 0.05 & results$logFC > 0,
      na.rm = TRUE
    ),
    Downregulated = sum(
      results$adj.P.Val < 0.05 & results$logFC < 0,
      na.rm = TRUE
    ),
    Not_significant = sum(
      results$adj.P.Val >= 0.05,
      na.rm = TRUE
    )
  )
}

de_summary <- data.frame(
  Comparison = c("RSV", "Symptomatic_picornavirus"),
  rbind(
    summarize_de(rsv_results),
    summarize_de(picornavirus_results)
  ),
  row.names = NULL
)

print(de_summary)

write.csv(
  de_summary,
  "results/differential_expression/DE_summary.csv",
  row.names = FALSE
)