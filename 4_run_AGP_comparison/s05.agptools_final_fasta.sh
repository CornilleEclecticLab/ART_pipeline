#!/bin/bash
# By Xilong CHEN
# Create date: 2022-07-01
# Contact: chen_xilong@outlook.com
#SBATCH -J s05.agptools
#SBATCH -o s05.agptools.out
#SBATCH -e s05.agptools.err

module purge
module load system/Python-3.7.4

# 
# agptools assemble \
# ../input/query/kara-1_19.bp.hap1.p_ctg.fasta \
# ../output/s03.get_finalagp_files/kara.hap1.final.agp \
# > ../output/s05.agptools_final_fasta/kara.hap1.chr.fasta && \
# agptools assemble \
# ../input/query/kara-1_19.bp.hap2.p_ctg.fasta \
# ../output/s03.get_finalagp_files/kara.hap2.final.agp \
# > ../output/s05.agptools_final_fasta/kara.hap2.chr.fasta && \
# agptools assemble \
# ../input/query/Khan.bp.hap1.p_ctg.fasta \
# ../output/s03.get_finalagp_files/Khan.hap1.final.agp \
# > ../output/s05.agptools_final_fasta/Khan.hap1.chr.fasta && \
# agptools assemble \
# ../input/query/Khan.bp.hap2.p_ctg.fasta \
# ../output/s03.get_finalagp_files/Khan.hap2.final.agp \
# > ../output/s05.agptools_final_fasta/Khan.hap2.chr.fasta && \
# agptools assemble \
# ../input/query/P1908.bp.hap1.p_ctg.fasta \
# ../output/s03.get_finalagp_files/P1908.hap1.final.agp \
# > ../output/s05.agptools_final_fasta/P1908.hap1.chr.fasta && \
# agptools assemble \
# ../input/query/P1908.bp.hap2.p_ctg.fasta \
# ../output/s03.get_finalagp_files/P1908.hap2.final.agp \
# > ../output/s05.agptools_final_fasta/P1908.hap2.chr.fasta && \
# agptools assemble \
# ../input/query/S5397.bp.hap1.p_ctg.fasta \
# ../output/s03.get_finalagp_files/S5397.hap1.final.agp \
# > ../output/s05.agptools_final_fasta/S5397.hap1.chr.fasta && \
# agptools assemble \
# ../input/query/S5397.bp.hap2.p_ctg.fasta \
# ../output/s03.get_finalagp_files/S5397.hap2.final.agp \
# > ../output/s05.agptools_final_fasta/S5397.hap2.chr.fasta
agptools assemble \
../input/query/kara-1_19.bp.p_ctg.fasta \
../output/s03.get_finalagp_files/kara.primaryhap.final.agp \
> ../output/s05.agptools_final_fasta/kara.primaryhap.chr.fasta
agptools assemble \
../input/query/Khan.bp.p_ctg.fasta \
../output/s03.get_finalagp_files/Khan.primaryhap.final.agp \
> ../output/s05.agptools_final_fasta/Khan.primaryhap.chr.fasta
agptools assemble \
../input/query/P1908.bp.p_ctg.fasta \
../output/s03.get_finalagp_files/P1908.primaryhap.final.agp \
> ../output/s05.agptools_final_fasta/P1908.primaryhap.chr.fasta
agptools assemble \
../input/query/S5397.bp.p_ctg.fasta \
../output/s03.get_finalagp_files/S5397.primaryhap.final.agp \
> ../output/s05.agptools_final_fasta/S5397.primaryhap.chr.fasta
