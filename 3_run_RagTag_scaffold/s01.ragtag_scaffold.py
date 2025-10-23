#!/usr/bin/env python3
import os
import glob

# Define directories and input/output files
workdir = ".."
output = os.path.join(workdir, "output/s01.ragtag_scaffold")
input_dir = os.path.join(workdir, "input")
shdir = "s01.ragtag_scaffold"

# Get input and reference files
files = glob.glob(os.path.join(input_dir, "query", "*.fasta"))
references = glob.glob(os.path.join(input_dir, "ref", "*.gz"))

for f in files:
    name = os.path.basename(f)
    for ref in references:
        ref_name, ext = os.path.splitext(os.path.basename(ref))
        elist=f"{ref_name}_scaffold_list.txt"
        job = f"{name}{ref_name}_ragtag_scaffold"
        ref = ref.replace("\\", "/")
        f = f.replace("\\", "/")
        input_dir = input_dir.replace("\\", "/")
        output = output.replace("\\", "/")
        
        sh = f"""#!/bin/bash
#SBATCH --mem 30g
#SBATCH -J {job}
#SBATCH -o {job}.out
#SBATCH -e {job}.err
module purge


module load bioinfo/RagTag-v2.0.1
module load bioinfo/minimap2-2.24

mkdir {output}/{job}

ragtag_scaffold.py -e {input_dir}/ref/{elist} -o {output}/{job} {ref} {f}
"""

        with open(os.path.join(shdir, f"{job}.sh"), "w") as sh_file:
            sh_file.write(sh)
