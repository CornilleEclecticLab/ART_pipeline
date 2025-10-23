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
my $shdir   = "s01.blast_index";
print "Creat folder $shdir\n";
`rm -rf $shdir`;
`mkdir $shdir`;

my @files = glob "$input/query/*.fasta";

for my $f (@files) {
    # my @suffixs = (".fasta");
    my $name = basename $f;
    my $job = "$name.index";
    my $sh  = << "SH_END";
#!/bin/bash
#SBATCH -J $job
#SBATCH -o $job.out
#SBATCH -e $job.err
module purge
  
module load bioinfo/ncbi-blast-2.13.0+

makeblastdb -in $f \\
-parse_seqids \\
-hash_index \\
-dbtype nucl

SH_END

    open my $ou, ">", "$shdir/$job.sh";

    print $ou $sh;
}

