################
# ART pipeline #
################

configfile: "config/config_ART_malus.yaml"

import os

# -----------------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------------

SAMPLE_FASTA = config.get("samples", {})
if not SAMPLE_FASTA:
    raise ValueError("No samples defined in config under 'samples'")

SAMPLES = list(SAMPLE_FASTA.keys())

#THREADS = int(os.environ.get("SLURM_CPUS_PER_TASK", config.get("threads", 1)))
#CORES = config.get("cores", THREADS)
#MEM_MB = config.get("mem_mb", 256000)

CLADE = config.get("clade", "")

PROBE_SEQ = config.get("probeSeq", "")
MAP_GD = config.get("Map_GD", "")

RAGTAG_REF_FASTA = config.get("RagTag_ref_fasta", {})
RAGTAG_REF_NAMES = list(RAGTAG_REF_FASTA.keys())

RESULTS_DIR = config.get("results_dir", "ART_results")

BLASTDB_SUFFIXES = [
    "ndb","nhr","nin","njs","not",
    "nsq","ntf","nto"
] #"nhi","nog","nos","nhd"

CHRS_LIST = config.get("chrs", ['chr1', 'chr2', 'chr3', 'chr4', 'chr5', 'chr6', 'chr7', 'chr8', 'chr9', 'chr10', 'chr11', 'chr12', 'chr13'])

# -----------------------------------------------------------------------------
# Helpers
# -----------------------------------------------------------------------------

def get_sample_fasta(wc):
    return SAMPLE_FASTA[wc.sample]

def get_ragtag_ref_fasta(wc):
    return RAGTAG_REF_FASTA[wc.RagTag_refname]

def get_ragtag_scaffold_list(wc):
    return RAGTAG_REF_FASTA[wc.RagTag_refname] + "_scaffold_list.txt"

# -----------------------------------------------------------------------------
# Rule all
# -----------------------------------------------------------------------------

rule all:
    input:
        expand(f"{RESULTS_DIR}/1_run_tidk/{{sample}}.svg", sample=SAMPLES),
        expand(f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.fa.blastn_probe.m6.txt", sample=SAMPLES),
        expand(
            f"{RESULTS_DIR}/3_RagTag_scaffold/{{sample}}_vs_{{RagTag_refname}}/ragtag.scaffold.fasta",
            sample=SAMPLES,
            RagTag_refname=RAGTAG_REF_NAMES
        ),
        expand(
            f"{RESULTS_DIR}/4_run_AGP_comparison/s01.agp.tidk/{{sample}}_vs_{{RagTag_refname}}/{{chr}}.align.txt",
            sample=SAMPLES,
            RagTag_refname=RAGTAG_REF_NAMES,
            chr=CHRS_LIST
        ),
        expand(
            f"{RESULTS_DIR}/4_run_AGP_comparison/s01.agp.tidk/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.{{chr}}.mapvsrag1.re.txt",
            sample=SAMPLES,
            RagTag_refname=RAGTAG_REF_NAMES,
            chr=CHRS_LIST
        ),
        expand(
            f"{RESULTS_DIR}/4_run_AGP_comparison/s02.agp.auto/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.{{chr}}.auto.re.txt",
            sample=SAMPLES,
            RagTag_refname=RAGTAG_REF_NAMES,
            chr=CHRS_LIST
        ),
        expand(
            f"{RESULTS_DIR}/4_run_AGP_comparison/s03.get_finalagp_files/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.final.agp",
            sample=SAMPLES,
            RagTag_refname=RAGTAG_REF_NAMES
        ),
        expand(
            f"{RESULTS_DIR}/4_run_AGP_comparison/s04.agp_contig_table/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.agp_contig_table.tsv",
            sample=SAMPLES,
            RagTag_refname=RAGTAG_REF_NAMES
        ),
        expand(
            f"{RESULTS_DIR}/4_run_AGP_comparison/s05.agptools_final_fasta/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.chr.fasta",
            sample=SAMPLES,
            RagTag_refname=RAGTAG_REF_NAMES
        )
        
# -----------------------------------------------------------------------------
# 1. TIDK
# -----------------------------------------------------------------------------

rule run_tidk:
    input:
        fasta=get_sample_fasta
    output:
        tsv=f"{RESULTS_DIR}/1_run_tidk/{{sample}}_telomeric_repeat_windows.tsv",
        svg=f"{RESULTS_DIR}/1_run_tidk/{{sample}}.svg",
        summary=f"{RESULTS_DIR}/1_run_tidk/{{sample}}.tidk_summary.txt"
    log:
        f"{RESULTS_DIR}/logs/1_tidk/{{sample}}.log"
    params:
        outdir=f"{RESULTS_DIR}/1_run_tidk",
        clade=CLADE,
        window=1000
    conda:
        "envs/tidk-env.yaml"
    shell:
        r"""
        mkdir -p {params.outdir} {RESULTS_DIR}/logs/1_tidk

        tidk find -c {params.clade} -d {params.outdir} -o {wildcards.sample} -w {params.window} {input.fasta} &> {log}
        tidk plot -o {params.outdir}/{wildcards.sample} --tsv {output.tsv}
        perl scripts/bin.tidk.summary.pl {output.tsv} {output.summary}
        """

# -----------------------------------------------------------------------------
# 2. ALLMAPS
# -----------------------------------------------------------------------------

rule prepare_ALLMAPS:
    input:
        fasta=get_sample_fasta,
        probe=PROBE_SEQ,
        map=MAP_GD
    output:
        fasta=f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.fa",
        blast=[
            f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.fa.{suffix}"
            for suffix in BLASTDB_SUFFIXES
        ],
        blastn=f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.fa.blastn_probe.m6.txt",
        csv=f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.fa.blastn_probe.m6.txt.GD.txt.csv"
    log:
        f"{RESULTS_DIR}/logs/2_prepare_ALLMAPS/{{sample}}.log"
    conda:
        "envs/prepare_ALLMAPS-env.yaml"
    shell:
        r"""
        mkdir -p {RESULTS_DIR}/2_run_ALLMAPS/{wildcards.sample} {RESULTS_DIR}/logs/2_prepare_ALLMAPS

        ln -sf $(realpath {input.fasta}) {output.fasta}

        makeblastdb -in {output.fasta} -dbtype nucl &> {log}

        blastn -query {input.probe} -db {output.fasta} -out {output.blastn} -outfmt "6 std qcovs"

        export LC_ALL=C
        export LANG=C
        perl scripts/bin.filter_getGD.pl {output.blastn} {output.csv} {input.map}
        """

rule run_ALLMAPS:
    input:
        fasta=f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.fa",
        csv=f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.fa.blastn_probe.m6.txt.GD.txt.csv"
    output:
        bed=f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.bed",
        agp=f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.agp",
        fasta=f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.fasta"
    log:
        f"{RESULTS_DIR}/logs/2_run_ALLMAPS/{{sample}}.log"
    params:
        outdir=f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}"
    conda:
        "envs/run_ALLMAPS-env.yaml"
    shell:
        r"""
        mkdir -p {params.outdir} {RESULTS_DIR}/logs/2_run_ALLMAPS &&
        cd {params.outdir} &&
        python -m jcvi.assembly.allmaps merge {input.csv} -o {output.bed} &> {log} &&
        python -m jcvi.assembly.allmaps path -w weights.txt {output.bed} {input.fasta} >> {log} 2>&1
        """

# -----------------------------------------------------------------------------
# 3. RagTag
# -----------------------------------------------------------------------------

rule run_RagTag:
    input:
        query=f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.fasta",
        ref=get_ragtag_ref_fasta,
        scaffold=get_ragtag_scaffold_list
    output:
        fasta=f"{RESULTS_DIR}/3_RagTag_scaffold/{{sample}}_vs_{{RagTag_refname}}/ragtag.scaffold.fasta",
        agp=f"{RESULTS_DIR}/3_RagTag_scaffold/{{sample}}_vs_{{RagTag_refname}}/ragtag.scaffold.agp"
    log:
        f"{RESULTS_DIR}/logs/3_RagTag_scaffold/{{sample}}_vs_{{RagTag_refname}}.log"
    threads:
        32
    conda:
        "envs/run_RagTag-env.yaml"
    shell:
        r"""
        mkdir -p {RESULTS_DIR}/3_RagTag_scaffold/{wildcards.sample}_vs_{wildcards.RagTag_refname} {RESULTS_DIR}/logs/3_RagTag_scaffold &&
        ragtag_scaffold.py -u -t {threads} -e {input.scaffold} -o {RESULTS_DIR}/3_RagTag_scaffold/{wildcards.sample}_vs_{wildcards.RagTag_refname} {input.ref} {input.query} &> {log}
        """
        
rule run_RagTag_stats:
    input:
        fasta = f"{RESULTS_DIR}/3_RagTag_scaffold/{{sample}}_vs_{{RagTag_refname}}_ragtag_scaffold/ragtag.scaffold.fasta"
    output:
        seqkit = f"{RESULTS_DIR}/3_RagTag_scaffold/{{sample}}_vs_{{RagTag_refname}}_ragtag_scaffold/seqkit_fx2tab.txt"
        #gaas_stat = "f"{RESULTS_DIR}/3_RagTag_scaffold/{{sample}}_vs_{{RagTag_refname}}_ragtag_scaffold/gaas_stat.txt" #TODO
    conda:
        "envs/run_RagTag_stats-env.yaml"
    shell:
        '''
        seqkit fx2tab -lgniH {input.fasta} > {output.seqkit}
        #gaas_fasta_statistics.pl --f={input.fasta} > {output.gaas_stat} #TODO
        '''

# -----------------------------------------------------------------------------
# 4. AGP comparison
# -----------------------------------------------------------------------------

rule run_AGP_comparison_s01_agp_tidk:
    '''
        Step 1: s01.agp.tidk.pl
    '''
    input:
        ALLMAPS=f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.agp",
        RagTag=f"{RESULTS_DIR}/3_RagTag_scaffold/{{sample}}_vs_{{RagTag_refname}}/ragtag.scaffold.agp"
    output:
        align=f"{RESULTS_DIR}/4_run_AGP_comparison/s01.agp.tidk/{{sample}}_vs_{{RagTag_refname}}/{{chr}}.align.txt",
        result=f"{RESULTS_DIR}/4_run_AGP_comparison/s01.agp.tidk/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.{{chr}}.mapvsrag1.re.txt"
    log:
        f"{RESULTS_DIR}/logs/4_AGP_comparison/s01.agp.tidk/{{sample}}_vs_{{RagTag_refname}}.{{chr}}.log"
    conda:
        "envs/run_AGP_comparison.yaml"
    shell:
        r"""
        
        # GM vs rag1
        mkdir -p {RESULTS_DIR}/4_run_AGP_comparison/s01.agp.tidk/{wildcards.sample}_vs_{wildcards.RagTag_refname} {RESULTS_DIR}/logs/4_AGP_comparison/s01.agp.tidk &&
        (perl -MAlgorithm::NeedlemanWunsch -e 1 2>/dev/null || cpanm -n Algorithm::NeedlemanWunsch) &> {log} &&
        export LC_ALL=C
        export LANG=C
        perl scripts/bin.Align_AGP_file.pl {input.ALLMAPS} {input.RagTag} {wildcards.chr} > {output.align} 2> {log} &&
        perl scripts/bin.Find_direction_telo_tidk.pl {wildcards.sample} {input.ALLMAPS} {input.RagTag} {output.align} > {output.result} 2> {log}
        """

rule run_AGP_comparison_s02_agp_auto:
    '''
        Step 2: s02.agp.auto.pl
    '''
    input:
        direction=f"{RESULTS_DIR}/4_run_AGP_comparison/s01.agp.tidk/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.{{chr}}.mapvsrag1.re.txt",
        ALLMAPS=f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.agp",
        RagTag=f"{RESULTS_DIR}/3_RagTag_scaffold/{{sample}}_vs_{{RagTag_refname}}/ragtag.scaffold.agp",
        tidk=f"{RESULTS_DIR}/1_run_tidk/{{sample}}.tidk_summary.txt"
    output:
        result=f"{RESULTS_DIR}/4_run_AGP_comparison/s02.agp.auto/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.{{chr}}.auto.re.txt"
    log:
        f"{RESULTS_DIR}/logs/4_run_AGP_comparison/s02.agp.auto/{{sample}}_vs_{{RagTag_refname}}.{{chr}}.log"
    shell:
        r"""
        mkdir -p {RESULTS_DIR}/4_run_AGP_comparison/s02.agp.auto/{wildcards.sample}_vs_{wildcards.RagTag_refname} {RESULTS_DIR}/logs/4_run_AGP_comparison/s02.agp.auto/ &&
        python scripts/bin.auto_order_combined.py {wildcards.sample} {wildcards.chr} {input.direction} {input.ALLMAPS} {input.RagTag} {input.tidk} > {output.result} 2> {log}
        """

rule merge_AGP_comparison_s02_agp_auto:
    '''
        Merge all chromosome auto.re.txt files
    '''
    input:
        expand(
            f"{RESULTS_DIR}/4_run_AGP_comparison/s02.agp.auto/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.{{chr}}.auto.re.txt",
            chr=CHRS_LIST,
            sample="{sample}",
            RagTag_refname="{RagTag_refname}"
        )
    output:
        merged=f"{RESULTS_DIR}/4_run_AGP_comparison/s02.agp.auto/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.auto.re.txt"
    log:
        f"{RESULTS_DIR}/logs/4_run_AGP_comparison/s02.agp.auto/{{sample}}_vs_{{RagTag_refname}}.merge.log"
    shell:
        r"""
        cat {input} > {output.merged} 2> {log}
        """
        
rule run_AGP_comparison_get_finalagp_files:
    '''
        Step 3: s03.get_finalagp_files.pl
    '''
    input:
        auto=f"{RESULTS_DIR}/4_run_AGP_comparison/s02.agp.auto/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.auto.re.txt",
        source_agp=f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.agp" #add after
    output:
        final_agp=f"{RESULTS_DIR}/4_run_AGP_comparison/s03.get_finalagp_files/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.final.agp"
    log:
        f"{RESULTS_DIR}/logs/4_run_AGP_comparison/s03.get_finalagp_files/{{sample}}_vs_{{RagTag_refname}}.log"
    params:
        agp_prefix="agp"
    conda:
        "envs/perl.yaml"
    shell:
        r"""
        mkdir -p {RESULTS_DIR}/4_run_AGP_comparison/s03.get_finalagp_files/{wildcards.sample}_vs_{wildcards.RagTag_refname} {RESULTS_DIR}/logs/4_run_AGP_comparison/s03.get_finalagp_files &&
        export LC_ALL=C
        export LANG=C
        #perl scripts/bin.correct.re2agp.pl {wildcards.sample} {input.auto} {params.agp_prefix} > {output.final_agp} 2> {log}
        perl scripts/bin.correct.re2agp.pl {wildcards.sample} {input.auto} {input.source_agp} > {output.final_agp} 2> {log}
        """
        
rule run_AGP_comparison_s04_agp_contig_table:
    '''
        Step 4: s04.agp_contig_table.pl
    '''
    input:
        ALLMAPS=f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.agp",
        RagTag=f"{RESULTS_DIR}/3_RagTag_scaffold/{{sample}}_vs_{{RagTag_refname}}/ragtag.scaffold.agp",
        final_agp=f"{RESULTS_DIR}/4_run_AGP_comparison/s03.get_finalagp_files/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.final.agp"
    output:
        table=f"{RESULTS_DIR}/4_run_AGP_comparison/s04.agp_contig_table/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.agp_contig_table.tsv"
    log:
        f"{RESULTS_DIR}/logs/4_run_AGP_comparison/s04.agp_contig_table/{{sample}}_vs_{{RagTag_refname}}.log"
    params:
        chrs=lambda wc: " ".join(CHRS_LIST)
    conda:
        "envs/perl.yaml"
    shell:
        r"""
        mkdir -p {RESULTS_DIR}/4_run_AGP_comparison/s04.agp_contig_table/{wildcards.sample}_vs_{wildcards.RagTag_refname} {RESULTS_DIR}/logs/4_run_AGP_comparison/s04.agp_contig_table &&
        perl scripts/bin.agp_contig_table.pl {wildcards.sample} {input.ALLMAPS} {input.RagTag} {input.final_agp} "{params.chrs}" > {output.table} 2> {log}
        """
        
rule run_AGP_comparison_s05_agptools_final_fasta:
    '''
        Step 5: s05.agptools_final_fasta.sh
    '''
    input:
        fasta=f"{RESULTS_DIR}/2_run_ALLMAPS/{{sample}}/{{sample}}.fa",
        agp=f"{RESULTS_DIR}/4_run_AGP_comparison/s03.get_finalagp_files/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.final.agp"
    output:
        fasta=f"{RESULTS_DIR}/4_run_AGP_comparison/s05.agptools_final_fasta/{{sample}}_vs_{{RagTag_refname}}/{{sample}}.chr.fasta"
    log:
        f"{RESULTS_DIR}/logs/4_run_AGP_comparison/s05.agptools_final_fasta/{{sample}}_vs_{{RagTag_refname}}.log"
    conda:
        "envs/agptools.yaml"
    shell:
        r"""
        mkdir -p {RESULTS_DIR}/4_run_AGP_comparison/s05.agptools_final_fasta/{wildcards.sample}_vs_{wildcards.RagTag_refname} {RESULTS_DIR}/logs/4_run_AGP_comparison/s05.agptools_final_fasta &&
        agptools assemble {input.fasta} {input.agp} > {output.fasta} 2> {log}
        """


