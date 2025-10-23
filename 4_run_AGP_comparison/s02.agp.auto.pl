#!/usr/bin/perl
use warnings;
use strict;
use Data::Dumper;
use File::Basename;
use Getopt::Long;

# By Xilong CHEN
# Create date: 2022-06-27
# Contact: chen_xilong@outlook.com

my @genomes = qw/
  kara.hap1 kara.hap2 kara.primaryhap
  Khan.hap1 Khan.hap2 Khan.primaryhap
  P1908.hap1 P1908.hap2 P1908.primaryhap
  S5397.hap1 S5397.hap2 S5397.primaryhap
  /;

my @chrs = qw/
  chr1 chr2 chr3 chr4 chr5 chr6 chr7 chr8
  /;

# print Dumper \@genomes;
# print Dumper \@chrs;

my $output = "../output";
`mkdir $output/s02.agp.auto`;
for my $g (@genomes) {
    unlink "$output/s02.agp.auto/$g.auto.re.txt";
    for my $chr (@chrs) {
        `perl bin.auto_order_step1.pl $g $chr > $output/temp.align.txt`;
        `perl bin.auto_order_step2.pl $g $chr $output/temp.align.txt >> $output/s02.agp.auto/$g.auto.re.txt`;
        `echo '####' >> $output/s02.agp.auto/$g.auto.re.txt`;
    }
}