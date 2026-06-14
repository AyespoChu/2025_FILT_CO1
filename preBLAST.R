library(DECIPHER)
library(dada2); packageVersion("dada2")
library(ggplot2)
library(ggrepel)
library(tidyverse)
library(dplyr)
library(flextable)
library(officer)
library(beepr)
library(patchwork)
library(devtools)
library(svglite)
library(phyloseq); packageVersion("phyloseq")
library(seqinr)

packages_used <- c("devtools", "dplyr", "dada2","DECIPHER", "ggplot2", "grid",
                   "gridExtra", "kableExtra", "iNEXT", "vegan",
                   "cowplot", "purrr", "tidyverse", "dada2", "ggResidpanel",
                   "data.table", "plyr", "ggpubr", "decontam", "viridisLite",
                   "phyloseq", "microViz", "FSA", "lubridate", "ggrepel",
                   "phyloseqCompanion", "ape", "car", "tidyr", "tidyselect",
                   "funfuns", "nnet", "insight", "rBLAST", "taxonomizr",
                   "viridis", "indicspecies", "beepr","patchwork", "tibble",
                   "tidylog", "phangorn", "officer", "flextable", "ggsci", "scales") 

path <- "C:/Users/malaw/OneDrive - UvA/PhD Remon/GitHub/2025_FILT_CO1/Sequences/"
list.files(path)

setwd("C:/Users/malaw/OneDrive - UvA/PhD Remon/GitHub/2025_FILT_CO1/")

#---------------------------------------------Shorten file names---------------------------------------------

sequences <- "Sequences/"
files <- list.files(sequences)
strings_to_remove <- c("_eDNA", "_RM100", "_H8")
file.rename(
  from = file.path(sequences, files),
  to   = file.path(sequences, new_names)
)

new_names <- files
new_names <- substring(new_names, 13) # Also remove the first 12 characters

for (s in strings_to_remove) {
  new_names <- gsub(s, "", new_names, fixed = TRUE)
}

# Preview changes
data.frame(
  old_name = files,
  new_name = new_names,
  changed = files != new_names
)

# Change names
idx <- files != new_names
file.rename(
  from = file.path(sequences, files[idx]),
  to   = file.path(sequences, new_names[idx])
)

# I manually changed the names for: Extraction control batch 1: "EC1", and PCR1 batch 2: "PC2"

#---------------------------------------------------------

## 1. Reads check

#--------{r dada2-QualityPlots-filter-trim-LearnErrors}
# Raw data location:
path <- "Sequences/" 

# Check: 39 samples
length(list.files(path))/2

# Forward and reverse fastq filenames have format: SAMPLENAME_R1_001_L9DYW.filt.fastq.gz and SAMPLENAME_R2_001_L9DYW.filt.fastq.gz
# Remember to change "pattern" to match the ending of YOUR files!
fnFs <- sort(list.files(path, pattern="_R1.fastq.gz", full.names = TRUE))
fnRs <- sort(list.files(path, pattern="_R2.fastq.gz", full.names = TRUE))

# Check: They should both have the same length --> Yes
length(fnFs) 
length(fnRs)

# How many reads are there in the raw data? (takes long)
library(R.utils)

count_reads <- function(f)
  countLines(f) / 4         # GPT says fastq stores each sequence in 4 lines, check this later

sapply(fnFs, count_reads)
sapply(fnRs, count_reads)

# Extract sample names:
# Check with ChatGTP the gsub pattern that you need. (regex code)
sample.names <- gsub(".*/([^/_]*_[^/_]*_[^/_]*).*", "\\1", fnFs)
length(sample.names)
