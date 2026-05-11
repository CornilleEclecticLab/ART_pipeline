#!/usr/bin/env python3

import sys
from pathlib import Path
from collections import defaultdict

# -----------------------------------------------------------------------------
# Read alignment file
# -----------------------------------------------------------------------------

def read_alignment_file(filepath):
    """
    Read .mapvsrag1.re.txt file and extract valid contigs.

    Ignore:
    - header lines starting with chr
    - conflicting lines containing *=
    - lines starting with '-' (missing contigs)
    """

    alignments = []

    with open(filepath) as f:

        for line in f:

            line = line.strip()

            if (
                not line
                or line.startswith("chr")
                or "*=" in line
                or line.startswith("-")
            ):
                continue

            contig_block = line.split("\t")[0]
            contig_name = contig_block.split("-")[0]

            alignments.append(contig_name)

    return alignments

# -----------------------------------------------------------------------------
# Read AGP files
# -----------------------------------------------------------------------------

def read_agp_files(agp_files):
    """
    Read AGP files and extract contig orientations.

    Keep only:
    - chromosome entries
    - non-gap entries

    If a contig has inconsistent orientations across files,
    assign '?'.
    """

    contig_orientations = defaultdict(list)

    for agp_file in agp_files:

        with open(agp_file) as f:

            for line in f:

                if line.startswith("#"):
                    continue

                parts = line.strip().split("\t")

                if len(parts) < 9:
                    continue

                if not parts[0].startswith("chr"):
                    continue

                if parts[4] == "U":
                    continue

                contig_name = parts[5]
                orientation = parts[8]

                contig_orientations[contig_name].append(orientation)

    # keep only unique orientations
    final_orientations = {}

    for contig, orients in contig_orientations.items():

        uniq_orients = set(orients)

        if len(uniq_orients) == 1:
            final_orientations[contig] = orients[0]

        else:
            final_orientations[contig] = "?"

    return final_orientations

# -----------------------------------------------------------------------------
# Read TIDK telomere summary
# -----------------------------------------------------------------------------

def read_telomere_file(filepath):
    """
    Read TIDK telomere summary file.

    Return:
        {contig: (start_telomere, end_telomere)}
    """

    telomeres = {}

    with open(filepath) as f:

        for line in f:

            parts = line.strip().split("\t")

            if len(parts) >= 3:

                contig = parts[0]
                start = parts[1]
                end = parts[2]

                telomeres[contig] = (start, end)

    return telomeres

# -----------------------------------------------------------------------------
# Main
# -----------------------------------------------------------------------------

def main():

    if len(sys.argv) != 7:

        print(
            f"Usage: python {sys.argv[0]} "
            "<sample> <chr> <alignment.re.txt> "
            "<ALLMAPS.agp> <RagTag.agp> <tidk_summary.txt>"
        )

        sys.exit(1)

    sample = sys.argv[1]
    chrom = sys.argv[2]

    alignment_path = Path(sys.argv[3])

    allmaps_agp = Path(sys.argv[4])
    ragtag_agp = Path(sys.argv[5])

    tidk_summary = Path(sys.argv[6])

    # extract valid contigs from alignment
    contigs = read_alignment_file(alignment_path)

    # empty chromosome
    if len(contigs) == 0:

        print(f"{chrom}\t")
        print(f"{chrom}\t")
        print(f"{chrom}\t")
        print("####")

        return

    # extract orientations
    orientations = read_agp_files([allmaps_agp, ragtag_agp])

    # extract telomere summary
    telomeres = read_telomere_file(tidk_summary)

    # -------------------------------------------------------------------------
    # Output lines
    # -------------------------------------------------------------------------

    # contig order
    contig_line = f"{chrom}\t" + "=".join(contigs)

    # orientation track
    orientation_line = (
        f"{chrom}\t"
        + "=".join(
            [orientations.get(c, "?") * 11 for c in contigs]
        )
    )

    # telomere orientation track
    telomere_line = (
        f"{chrom}\t"
        + "=".join(
            [
                (
                    f"{telomeres[c][1]}-{telomeres[c][0]}"
                    if orientations.get(c, "?") == "-"
                    else f"{telomeres[c][0]}-{telomeres[c][1]}"
                )
                for c in contigs
            ]
        )
    )

    print(contig_line)
    print(orientation_line)
    print(telomere_line)
    print("####")

# -----------------------------------------------------------------------------

if __name__ == "__main__":
    main()