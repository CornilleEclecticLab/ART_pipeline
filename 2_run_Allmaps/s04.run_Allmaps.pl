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
my $shdir   = "s04.run_Allmaps";
print "Creat folder $shdir\nuse 4 cpu\n";
`rm -rf $shdir`;
`mkdir $shdir`;

my @files = glob "$output/s03.getGDcsv/*.csv";

for my $f (@files) {
    my $name = basename $f;
    my $fasta_name = $name;
    $fasta_name =~ s/Peach_Rosebreed_4K_2019_map\.txt\.csv/fasta/;
    my $job  = "$name.$shdir";
    my $dir = "$workdir/output/$shdir/$name";
    `mkdir $dir`;
    my $bed = "$name.bed";
    $name =~ s/map\.csv/fasta/;
    my $sca = "$input/query/$fasta_name";

    my $sh   = << "SH_END";
#!/bin/bash
#SBATCH -J $job
#SBATCH -o $job.out
#SBATCH -e $job.err
module purge
module load bioinfo/jcvi-1.1.17

cd $dir
python -m jcvi.assembly.allmaps merge \\
$f \\
-o $bed

python -m jcvi.assembly.allmaps path \\
-w weights.txt \\
--cpus=4 $bed \\
$sca


SH_END

    open my $ou, ">", "$shdir/$job.sh";

    print $ou $sh;
}
