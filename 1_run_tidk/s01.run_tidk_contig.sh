#!/bin/bash
# By Xilong CHEN
# Create date: 2022-06-23
# Contact: chen_xilong@outlook.com
#SBATCH -J run_tidk_contig
#SBATCH -o run_tidk_contig.out
#SBATCH -e run_tidk_contig.err

echo "conda activate tidk"

module purge

module load system/Miniconda3
module load bioinfo/tidk-v0.2.1

input="../input"
output="../output/s01.run_tidk"

# -window : window size to calculate telomeric repeat counts in (default = 10000)
# -c : clade of the organism

window=10000
hap1=kara-1_19.bp.p_ctg

# For each haplotype
tidk find -c Rosales -f $input/${hap1}.fasta -d $output -o ${hap1} -w $window
tidk plot -c $output/${hap1}_telomeric_repeat_windows.csv -o $output/${hap1}
