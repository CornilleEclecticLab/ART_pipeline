#!/usr/bin/perl
use warnings;
use strict;
use Data::Dumper;
use File::Basename;
use Getopt::Long;

# By Xilong CHEN
# Create date: 2022-06-15
# Contact: chen_xilong@outlook.com

my $workdir = "..";
my $output  = "$workdir/output";
my $input   = "$workdir/input";
my $shdir   = "s02.blastn_probe";
print "Creat folder $shdir\n";
`rm -rf $shdir`;
`mkdir $shdir`;

my $que = "$input/SNP_probeSeq/probeSeq.fa";

my @files = glob "$input/query/*.fasta";

for my $f (@files) {
    my $name = basename $f;
    my $job  = "$name.$shdir";
    my $out  = "$output/s02.blastn_probe/$job.m6.txt";
    my $sh   = << "SH_END";
#!/bin/bash
#SBATCH -J $job
#SBATCH -o $job.out
#SBATCH -e $job.err
module purge
module load bioinfo/ncbi-blast-2.13.0+

blastn -task blastn \\
-num_threads 4 \\
-query $que \\
-db $f \\
-out $out \\
-evalue 1e-12 \\
-outfmt "6 std qcovs"

SH_END

    open my $ou, ">", "$shdir/$job.sh";

    print $ou $sh;
}
