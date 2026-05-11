# ART Pipeline - Chromosome-scale scaffolding and AGP refinement

## Overview

ART is a Snakemake pipeline designed to generate chromosome-scale genome assemblies by integrating:

- genetic map scaffolding (ALLMAPS)
- reference-guided scaffolding (RagTag)
- telomere detection (TIDK)
- AGP structure comparison and refinement

---

# Pipeline summary

```text
Input contigs
    │
    ├── TIDK
    │     telomere detection
    │
    ├── ALLMAPS
    │     genetic map scaffolding
    │
    ├── RagTag
    │     reference-guided scaffolding
    │
    ├── AGP comparison
    │     compare ALLMAPS vs RagTag
    │
    ├── Auto-order refinement
    │     orientation / telomere-aware correction
    │
    ├── AGP reconstruction
    │     generate final AGP
    │
    └── Final FASTA assembly
          chromosome-scale sequences
```

---

# Main dependencies

- Snakemake
- Python >= 3.11
- Perl
- jcvi
- RagTag
- BLAST+
- TIDK
- bio_agptools

---

# Installation

Clone repository:

```bash
git clone <repo>
cd ART_pipeline_Snakemake
```

Create environments automatically through Snakemake:

```bash
snakemake --use-conda
```

---

# Configuration and input files

## Multiple reference support

The pipeline supports multiple RagTag_ref_fasta entries. When several references are provided, the workflow automatically runs RagTag scaffolding and AGP comparison independently for each reference (e.g. sample_vs_ref1, sample_vs_ref2).

Only one Map_GD file is supported at a time. If needed, users can concatenate multiple maps into a single input file before running the pipeline.

## Main configuration file

```text
config/config_ART_malus.yaml
```

Example:

```yaml
samples:
  malus_example_hap1: "data/malus_example.hap1.fa"
  malus_example_hap2: "data/malus_example.hap2.fa"
  
probeSeq: /path/to/probeSeq.fa

Map_GD: /path/to/GD_toChr.txt

RagTag_ref_fasta:
  ref_genome1: /path/to/reference1.fa
  ref_genome2: /path/to/reference2.fa
  
results_dir: ART_pipeline_results

chrs:
  - chr1
  - chr2
  - chr3
  - chr4
  - chr5
  - chr6
  - chr7
  - chr8
  - chr9
  - chr10
  - chr11
  - chr12
  - chr13
  - chr14
  - chr15
  - chr16
  - chr17
```

---

# Requirements

1.1. Chromosome identifiers must remain consistent across:
  - genetic maps
  - ALLMAPS outputs
  - RagTag scaffolds
  - reference assemblies

1.2. And the users must explicitly define chromosome names in the configuration file (`config.yaml`).

Example:

```yaml
chrs:
  - chr1
  - chr2
  - chr3
```

2. RagTag scaffolding requires a scaffold exclusion list file containing scaffolds that should not be considered during rescaffolding. The file must follow the naming convention:

```text
<FASTA filename>_scaffold_list.txt
```

Example:

```text
Fda_hap1.fa_scaffold_list.txt
```

---

# Pipeline steps

## 1. TIDK

Detect telomeric repeats.

Outputs:
- telomere windows
- plots
- telomere summary

Directory:

```text
1_run_tidk/
```

---

## 2. ALLMAPS

### prepare_ALLMAPS

- build BLAST database
- align SNP probes
- generate ALLMAPS CSV

### run_ALLMAPS

Generate chromosome-scale AGP scaffolds using the genetic map.

Outputs:
- BED
- AGP
- FASTA

Directory:

```text
2_run_ALLMAPS/
```

---

## 3. RagTag scaffolding

Reference-guided rescaffolding using RagTag.

Outputs:
- ragtag.scaffold.agp
- ragtag.scaffold.fasta

Directory:

```text
3_RagTag_scaffold/
```

---

## 4. AGP comparison and refinement

### s01.agp.tidk

Compare:
- ALLMAPS AGP
- RagTag AGP
- telomere orientation

Scripts:
- Align_AGP_file.pl
- Find_direction_telo_tidk.pl

Outputs:
- chromosome alignment files
- orientation reports

---

### s02.agp.auto

Automatic chromosome refinement.

Script:
- auto_order_combined.py

Outputs:
- chromosome-wise `.auto.re.txt`

---

### merge_AGP_comparison_s02_agp_auto

Merge all chromosome refinement files into:

```text
sample.auto.re.txt
```

---

### s03.get_finalagp_files

Convert refined chromosome structure into final AGP.

Script:
- correct.re2agp.pl

Outputs:
- final chromosome-scale AGP

---

### s04.agp_contig_table

Generate QC table summarizing:
- total contigs
- contigs per chromosome
- comparison between ALLMAPS / RagTag / Final AGP

---

### s05.agptools_final_fasta

Generate final chromosome-scale FASTA assembly from:
- original contigs
- final AGP

Tool:
- agptools assemble

Outputs:
- final chromosome FASTA

---

# Running the pipeline

Run locally:

```bash
snakemake -s Snakefile_ART.smk --use-conda \
          --cores 16 \
          --configfile config/config_ART_malus.yaml \
          --verbose \
          --rerun-incomplete \
          -p
```

Run on SLURM:

```bash
snakemake -s Snakefile_ART.smk --use-conda \
          --cores 16 \
          --configfile config/config_ART_malus.yaml \
          --verbose \
          --rerun-incomplete \
          -p \
          --jobs 100 \
          --cluster "sbatch -p compute -c 16 --mem=64G -t 24:00:00"
```

---

# DAG visualization

Compact rule graph:

```bash
snakemake --rulegraph | dot -Tpng > rulegraph.png
```

![Pipeline rule graph](rulegraph.png)


Full DAG:

```bash
snakemake --dag | dot -Tpng > dag.png
```

---

# Output structure

```text
ART_pipeline_results/

├── 1_run_tidk/
├── 2_run_ALLMAPS/
├── 3_RagTag_scaffold/
├── 4_run_AGP_comparison/
│   ├── s01.agp.tidk/
│   ├── s02.agp.auto/
│   ├── s03.get_finalagp_files/
│   ├── s04.agp_contig_table/
│   └── s05.agptools_final_fasta/
└── logs/
```

---

# Authors

Original workflow:
- Xilong Chen

Tester:
- Aurélie Mesnil

Snakemake adaptation:
- Somia Saidi