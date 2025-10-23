#!/usr/bin/perl
use warnings;
use strict;
use Data::Dumper;
use File::Basename;
use Getopt::Long;

# By Xilong CHEN
# Create date: 2022-07-01
# Contact: chen_xilong@outlook.com

my @genomes = qw/
  kara.hap1 kara.hap2 kara.primaryhap
  Khan.hap1 Khan.hap2 Khan.primaryhap
  P1908.hap1 P1908.hap2 P1908.primaryhap
  S5397.hap1 S5397.hap2 S5397.primaryhap
  /;
my $agp_prefix = "map4K.agp";

# print Dumper \@genomes;
# print Dumper \@chrs;

my $input = "../output/s02.agp.auto.correct";
my $output = "../output/s03.get_finalagp_files";

for my $g (@genomes) {
        `perl bin.correct.re2agp.pl $g $input/$g.correct.re.txt $agp_prefix > $output/$g.final.agp`;
}