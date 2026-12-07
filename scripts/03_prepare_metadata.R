# Read meatadata SOFT file
soft <- readLines("data/metadata/GSE117827_metadata.soft")

# Identify beginning of each sample
sample_start <- grep("^\\^SAMPLE = GSM", soft)

# Function to extract a metadata field
get_field <- function(record, field) {
  line <- grep(
    paste0("^", field),
    record,
    value = TRUE
  )
  if (length(line) == 0) {
    return(NA_character_)
  }
  sub("^[^=]+ = ", "", line[1])
}

# Extract metadata for each sample
metadata_list <- lapply(seq_along(sample_start), function(i) {
  start <- sample_start[i]
  if (i < length(sample_start)) {
    end <- sample_start[i + 1] - 1
  } else {
    end <- length(soft)
  }

  record <- soft[start:end]

  characteristics <- grep(
    "^!Sample_characteristics_ch1",
    record,
    value = TRUE
  )

  
get_characteristic <- function(field) {
  line <- grep(
    paste0("= ", field, ": "),
    characteristics,
    value = TRUE,
    fixed = TRUE
  )
  if (length(line) == 0) {
    return(NA_character_)
  }
  sub(".*: ", "", line[1])
}


  data.frame(
    geo_accession = get_field(record, "!Sample_geo_accession"),
    sample_title = get_field(record, "!Sample_title"),
    source = get_field(record, "!Sample_source_name_ch1"),
    gender = get_characteristic("gender"),
    age_months = get_characteristic("age (months)"),
    infection = get_characteristic("infection"),
    symptomatic = get_characteristic("symptomatic"),
    stringsAsFactors = FALSE
  )
})

# Combine into one table
metadata <- do.call(rbind, metadata_list)

# Identify specimen type
metadata$specimen <- ifelse(
  grepl("^nasal_", metadata$source),
  "nasal",
  "blood"
)

# Save complete metadata
write.csv(
  metadata,
  "data/metadata/GSE117827_samples.csv",
  row.names = FALSE
)

# Keep only nasal samples
nasal_metadata <- subset(metadata, specimen == "nasal")


# Classify nasal samples into infection groups
nasal_metadata$infection_group <- NA_character_

nasal_metadata$infection_group[
  nasal_metadata$infection == "respiratory syncytial virus"
] <- "RSV"

nasal_metadata$infection_group[
  grepl("^picornavirus", nasal_metadata$infection) &
    nasal_metadata$symptomatic == "Yes"
] <- "Symptomatic_picornavirus"

nasal_metadata$infection_group[
  grepl("^picornavirus", nasal_metadata$infection) &
    nasal_metadata$symptomatic == "No"
] <- "Asymptomatic_picornavirus"

nasal_metadata$infection_group[
  nasal_metadata$infection == "none"
] <- "Virus_negative"


# Save nasal samples metadata
write.csv(
  nasal_metadata,
  "data/metadata/GSE117827_nasal_samples.csv",
  row.names = FALSE
)

# Display summaries
cat("Total samples:", nrow(metadata), "\n")
cat("Nasal samples:", nrow(nasal_metadata), "\n")
cat("Blood samples:", sum(metadata$specimen == "blood"), "\n")

print(table(nasal_metadata$infection, nasal_metadata$symptomatic))
print(table(nasal_metadata$infection_group))


# Create a summary of nasal samples by infection group
group_summary <- as.data.frame(
  table(nasal_metadata$infection_group)
)

# Rename columns
colnames(group_summary) <- c("infection_group", "sample_count")

# Save summary table
write.csv(
  group_summary,
  "results/figures/nasal_sample_summary.csv",
  row.names = FALSE
)
