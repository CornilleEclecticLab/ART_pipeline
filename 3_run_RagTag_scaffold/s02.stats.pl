#!/usr/bin/perl
use warnings;
use strict;
use Data::Dumper;
use File::Basename;
use Getopt::Long;

# By Xilong CHEN
# Create date: 2022-05-17
# Contact: chen_xilong@outlook.com

my @fastas = glob "../output/s01.ragtag_scaffold/*/ragtag.scaffold.fasta";
print Dumper \@fastas;

for my $f (@fastas) {
    my $dirname = dirname($f);
    $f =~ /output\/(.+)\/ragtag/;
    my $name = $1;
    $name =~ s/\//\./g;
    $name =~ s/s01/s02/g;
    my $jobname = "$name.stat";
    print $jobname;
    my $out_1   = "$dirname/seqkit_fx2tab.txt";
    my $out_2   = "$dirname/gaas_stat.txt";
    my $job     = $jobname;
    my $sh      = << "SH_END";
#!/bin/bash
#SBATCH -J $job
#SBATCH -o $job.out
#SBATCH -e $job.err
module purge
  
module load system/Miniconda3-4.7.10
module load bioinfo/GAAS-v1.2.0
module load bioinfo/seqkit-v0.16.0

seqkit fx2tab -lgniH $f > $out_1
gaas_fasta_statistics.pl --f=$f > $out_2


SH_END

    open my $ou, ">", "$job.sh";

    print $ou $sh;
}
