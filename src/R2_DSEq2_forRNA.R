# Required packages
library(DESeq2)


# 1. Import gene count data --------------------------------

# Read the featureCounts output
fc <- read.delim(
  "galgal6_gene_counts.txt",
  comment.char = "#",
  check.names = FALSE
)

# Construct the gene count matrix
count_mat <- fc[, 7:16]
rownames(count_mat) <- fc$Geneid

colnames(count_mat) <- c(
  "BTK1", "BTK2", "BTK3", "BTK4", "BTK5",
  "NBTK1", "NBTK2", "NBTK3", "NBTK4", "NBTK5"
)

count_mat <- as.matrix(count_mat)
storage.mode(count_mat) <- "integer"

# Define sample groups
coldata <- data.frame(
  row.names = colnames(count_mat),
  group = factor(
    c(rep("BTK", 5), rep("NBTK", 5)),
    levels = c("NBTK", "BTK")
  )
)

# Check the count matrix and sample metadata
dim(count_mat)
colnames(count_mat)
coldata

identical(colnames(count_mat), rownames(coldata))
storage.mode(count_mat)
all(count_mat >= 0)
all(count_mat == round(count_mat))


# 2. Construct the DESeq2 dataset --------------------------

dds <- DESeqDataSetFromMatrix(
  countData = count_mat,
  colData = coldata,
  design = ~ group
)

dds


# 3. Filter low-count genes --------------------------------

# Retain genes with at least 10 counts in at least 5 samples
keep <- rowSums(counts(dds) >= 10) >= 5

table(keep)

dds <- dds[keep, ]

# Check the dimensions of the filtered dataset
dim(dds)


# 4. Differential expression analysis ---------------------

# Perform differential expression analysis using all
# 10 samples (5 BTK and 5 NBTK)
dds_all <- DESeq(dds)

# Obtain results for the BTK versus NBTK comparison
# Positive log2 fold changes indicate higher expression
# in the BTK group
res_all <- results(
  dds_all,
  contrast = c("group", "BTK", "NBTK")
)

summary(res_all)

# Sort results by nominal p-value
res_all_df <- as.data.frame(res_all)
res_all_df$Geneid <- rownames(res_all_df)

res_all_df <- res_all_df[
  order(res_all_df$pvalue),
]

res_all_df <- res_all_df[, c(
  "Geneid",
  "baseMean",
  "log2FoldChange",
  "lfcSE",
  "stat",
  "pvalue",
  "padj"
)]

head(res_all_df)


# 5. Identify differentially expressed genes --------------

# Select genes with an adjusted p-value below 0.05
sig_all_df <- res_all_df[
  !is.na(res_all_df$padj) &
    res_all_df$padj < 0.05,
]

# Number of significant genes
nrow(sig_all_df)

# Number of genes with higher expression in each group
sum(sig_all_df$log2FoldChange > 0)
sum(sig_all_df$log2FoldChange < 0)

# Count significant genes with different effect sizes
sum(abs(sig_all_df$log2FoldChange) >= 0.5)
sum(abs(sig_all_df$log2FoldChange) >= 1)


# 6. Assign differential expression status ---------------

res_all_df$DE_status <- ifelse(
  is.na(res_all_df$padj) | res_all_df$padj >= 0.05,
  "Not significant",
  ifelse(
    res_all_df$log2FoldChange > 0,
    "Higher in BTK",
    "Higher in NBTK"
  )
)

table(res_all_df$DE_status)


# 7. Add gene annotations --------------------------------

# Import gene annotations derived from the same GTF file
# used for featureCounts
gene_annotation <- read.delim(
  "galgal6_gene_annotation.tsv",
  header = TRUE,
  sep = "\t",
  stringsAsFactors = FALSE,
  check.names = FALSE
)

# Check for duplicated gene identifiers
sum(duplicated(gene_annotation$Geneid))

# Match gene annotations to the DESeq2 results
annotation_index <- match(
  res_all_df$Geneid,
  gene_annotation$Geneid
)

res_all_df$gene_name <- gene_annotation$gene_name[
  annotation_index
]

res_all_df$gene_biotype <- gene_annotation$gene_biotype[
  annotation_index
]

# Reorder columns
res_all_df <- res_all_df[, c(
  "Geneid",
  "gene_name",
  "gene_biotype",
  "baseMean",
  "log2FoldChange",
  "lfcSE",
  "stat",
  "pvalue",
  "padj",
  "DE_status"
)]

# Check gene annotation coverage
sum(
  !is.na(res_all_df$gene_name) &
    res_all_df$gene_name != ""
)

mean(
  !is.na(res_all_df$gene_name) &
    res_all_df$gene_name != ""
) * 100


# 8. Generate the annotated DEG table ---------------------

sig_all_annotated <- res_all_df[
  !is.na(res_all_df$padj) &
    res_all_df$padj < 0.05,
]

nrow(sig_all_annotated)
head(sig_all_annotated, 20)

# Summarize log2 fold changes
summary(sig_all_annotated$log2FoldChange)
summary(abs(sig_all_annotated$log2FoldChange))


# 9. Export results ---------------------------------------

# Create the output directory if necessary
dir.create(
  "../results",
  recursive = TRUE,
  showWarnings = FALSE
)

# Results for all analyzed genes
write.csv(
  res_all_df,
  file = "../results/DESeq2_BTK_vs_NBTK_all_genes_annotated_check_261204.csv",
  row.names = FALSE
)

# Results for differentially expressed genes
write.csv(
  sig_all_annotated,
  file = "../results/DESeq2_BTK_vs_NBTK_FDR005_annotated_check_261204.csv",
  row.names = FALSE
)
