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
my $shdir   = "s03.getGDcsv";

my $script = "$workdir/bin/bin.filter_getGD.pl";
my @gd_files = glob "$input/Map/*map.txt";

my @files = glob "$output/s02.blastn_probe/*.txt";

for my $f (@files) { 
    my @suffixs = (".fasta.s02.blastn_probe.m6.txt");
    my $name = basename ($f, @suffixs);
    for my $gd (@gd_files) {
        my $job  = "$name.$gd.$shdir";
        my $out  = "$output/$shdir/$name.$gd.csv";
        my $sh   = << "SH_END";
#!/bin/bash
#SBATCH -J $job
#SBATCH -o $job.out
#SBATCH -e $job.err
module purge

perl $script $f $out $gd

SH_END

        open my $ou, ">", "$shdir/$job.sh";

        print $ou $sh;
    }
}
