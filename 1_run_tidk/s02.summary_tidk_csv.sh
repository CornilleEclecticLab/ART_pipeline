#!/bin/bash
# By Xilong CHEN
# Create date: 2022-06-23
# Contact: chen_xilong@outlook.com



input="../output/s01.run_tidk"
output="../output/s02.summary_tidk_csv"

hap1=kara-1_19.bp.p_ctg

# For each haplotype
perl bin.tidk.summary.pl $input/${hap1}_telomeric_repeat_windows.csv \
$output/${hap1}.tidk_summary.txt

