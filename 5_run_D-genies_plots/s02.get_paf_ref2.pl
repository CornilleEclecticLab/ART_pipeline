#!/usr/bin/perl
use warnings;
use strict;
use Data::Dumper;
use File::Basename;
use Getopt::Long;

# By Xilong CHEN
# Create date: 2022-06-16
# Contact: chen_xilong@outlook.com

my $bin = `pwd`;
chomp $bin;
my $workdir = dirname $bin;
my ($shdir) = fileparse( $0, qr{\.pl} );
print "creat $shdir\nuse 4cpus 30G\n";
`rm -rf $shdir`;
`mkdir $shdir`;
my $input  = "$workdir/input";
my $output = "$workdir/output";

# my @genomes = qw/
#  kara.hap1
#  kara.hap2 
#  Khan.hap1
#  Khan.hap2
#  P1908.hap1
#  P1908.hap2
#  S5397.hap1
#  S5397.hap2
#  /;

my @genomes = qw/
  kara.primaryhap
  Khan.primaryhap
  P1908.primaryhap
  S5397.primaryhap
  /;

for my $genome (@genomes) {
    my $genome1 = "$input/Final_fasta/$genome.chr.fasta";
    my $genome2 = "$input/Final_fasta/Prunus_persica_v2.0.a1.scaffolds.fasta";

    my $name = $genome."_refLovellv2";

    my $job = "$name.$shdir";
    my $sh  = << "SH_END";
#!/bin/bash
#SBATCH --mem=20g
#SBATCH -J $job
#SBATCH -o $job.out
#SBATCH -e $job.err
module purge
  
module load bioinfo/minimap2-2.24

minimap2 -x asm5 -t 4 $genome1 $genome2 > $output/$shdir/$name.paf 2> $output/$shdir/$name.log

SH_END

    open my $ou, ">", "$shdir/$job.sh";

    print $ou $sh;

}
