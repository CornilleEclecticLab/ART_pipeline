#!/usr/bin/perl
use warnings;
use strict;
use Data::Dumper;
use File::Basename;
use Getopt::Long;

# By Xilong CHEN
# Create date: 2022-06-22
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

my $output = "../output/s01.agp.tidk";

for my $g (@genomes) {
    my $agp_map = "../input/AGP_files/".$g.".map4K.agp";
    my $agp_rag1 = "../input/AGP_files/".$g.".ragChinCling.agp";
    my $agp_rag2 = "../input/AGP_files/".$g.".ragLovell.agp";

    `mkdir $output/$g`;
    for my $chr (@chrs) {
        `perl bin.Align_AGP_file.pl $agp_map $agp_rag1 $chr > $output/temp.align.txt`;
        `perl bin.Find_direction_telo_tidk.pl $g $agp_map $agp_rag1 $output/temp.align.txt > $output/$g/$g.$chr.mapvsrag1.re.txt`;

        `perl bin.Align_AGP_file.pl $agp_map $agp_rag2 $chr > $output/temp.align.txt`;
        `perl bin.Find_direction_telo_tidk.pl $g $agp_map $agp_rag2 $output/temp.align.txt > $output/$g/$g.$chr.mapvsrag2.re.txt`;

        `perl bin.Align_AGP_file.pl $agp_rag1 $agp_rag2 $chr > $output/temp.align.txt`;
        `perl bin.Find_direction_telo_tidk.pl $g $agp_rag1 $agp_rag2 $output/temp.align.txt > $output/$g/$g.$chr.rag1vsrag2.re.txt`;
    }
}
