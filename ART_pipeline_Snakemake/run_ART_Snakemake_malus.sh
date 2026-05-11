#!/bin/bash
#SBATCH --job-name=ART_pipeline
#SBATCH --output=logs/ART_pipeline.out.%j.txt
#SBATCH --error=logs/ART_pipeline.err.%j.txt
#SBATCH --time=3:00:00
#SBATCH -p compute
#SBATCH -c 32
#SBATCH --mem=128G
#SBATCH --mail-type=ALL
#SBATCH --mail-user=ss20440@nyu.edu

mkdir -p logs

# Load env and modules
module load miniconda

# Activate env
source /share/apps/NYUAD5/miniconda/3-4.11.0/bin/activate
conda activate snakemake

# Launch Snakemake pipeline
snakemake -s Snakefile_ART.smk --use-conda \
          --cores 32 \
          --configfile config/config_ART_malus.yaml \
          --verbose \
          --rerun-incomplete \
          -p #print shell commands which were launched
