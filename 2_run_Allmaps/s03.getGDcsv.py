#!/usr/bin/env python
import os
import glob
from os.path import basename

workdir = ".."
output = os.path.join(workdir, "output")
input_dir = os.path.join(workdir, "input")
shdir = "s03.getGDcsv"
script = os.path.join(workdir, "bin", "bin.filter_getGD.pl")

gd_files = glob.glob(os.path.join(input_dir, "Map", "*map.txt"))
files = glob.glob(os.path.join(output, "s02.blastn_probe", "*.txt"))

for f in files:
    suffix = ".fasta.s02.blastn_probe.m6.txt"
    name = os.path.basename(f).replace(suffix, "")
    for gd in gd_files:
        job = f"{name}.{os.path.basename(gd)}.{shdir}"
        out = os.path.join(output, shdir, f"{name}.{os.path.basename(gd)}.csv")
        sh = f"""#!/bin/bash
#SBATCH -J {job}
#SBATCH -o {job}.out
#SBATCH -e {job}.err
module purge

perl {script} {f} {out} {gd}
"""

        with open(os.path.join(shdir, f"{job}.sh"), "w") as ou:
            ou.write(sh.replace('\\', '/'))
