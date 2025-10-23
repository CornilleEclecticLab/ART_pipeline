# #!/usr/bin/perl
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
my ( $shdir ) = fileparse ($0, qr{\.pl});
# print "creat $shdir\n";
# `rm -rf $shdir`;
# `mkdir $shdir`;
my $input   = "$workdir/input";
my $output  = "$workdir/output";

# print "creat $shdir\n\n";
# `rm -rf $shdir`;
# `mkdir $shdir`;

my @files = glob "$input/Final_fasta/*.fasta";

for my $f (@files) {
    my $inf  = $f;
    my $name = basename $f;
    my $ouf  = "$output/$shdir/$name.idx";
    my $job  = "$name.$shdir";
    my $sh   = << "SH_END";
#!/bin/bash
#SBATCH -J $job
#SBATCH -o $job.out
#SBATCH -e $job.err

module purge
module load system/Python-3.7.4

python $bin/index.py -i $inf -n $name -o $ouf

SH_END

    open my $ou, ">", "$shdir/$job.sh";

    print $ou $sh;
}
