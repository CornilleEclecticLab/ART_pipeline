#!/usr/bin/env python3

import sys
import os
import re
from Bio import AlignIO

# By Xilong CHEN
# Create date: 2022-06-15
# Contact: chen_xilong@outlook.com

if len(sys.argv) != 4:
    print(f"Usage: python {sys.argv[0]} <AGP file 1> <AGP file 2> <chr name>")
    sys.exit(1)

agp_fa = sys.argv[1]
agp_fb = sys.argv[2]
chr = sys.argv[3]

fa = os.path.basename(agp_fa)
fb = os.path.basename(agp_fb)

print(f"{chr} {fa} {fb}")

# AGP file
agp_fa_hash = {}
with open(agp_fa, "r") as infa:
    for line in infa:
        line = line.strip()
        if line.startswith("#") or not line.startswith("chr"):
            continue
        arr = line.split("\t")
        if arr[4] == "U":
            continue
        chrom_match = re.search("(chr\d+)", arr[0])
        if chrom_match:
            chrom = chrom_match.group(1)
            if chrom not in agp_fa_hash:
                agp_fa_hash[chrom] = []
            agp_fa_hash[chrom].append(arr[5])

agp_fb_hash = {}
with open(agp_fb, "r") as infb:
    for line in infb:
        line = line.strip()
        if line.startswith("#") or not line.startswith("chr"):
            continue
        arr = line.split("\t")
        if arr[4] == "U":
            continue
        chrom_match = re.search("(chr\d+)", arr[0])
        if chrom_match:
            chrom = chrom_match.group(1)
            if chrom not in agp_fb_hash:
                agp_fb_hash[chrom] = []
            agp_fb_hash[chrom].append(arr[5])

a = agp_fa_hash[chr]
b = agp_fb_hash[chr]

# Use the BioPython library to perform the Needleman-Wunsch algorithm and obtain the alignment
alignments = pairwise2.align.globalms(a, b, 1, -1, -1, -1)

for a, b, score, begin, end in alignments:
    print(pairwise2.format_alignment(a, b, score, begin, end))
