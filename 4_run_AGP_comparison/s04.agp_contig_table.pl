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

my @chrs = qw/
  chr1 chr2 chr3 chr4 chr5 chr6 chr7 chr8
  /;

for my $g (@genomes) {
    print "$g\t";
    my @input_agpfiles = glob "../input/AGP_files/$g.*.agp";
    my $final_agpfile  = "../output/s03.get_finalagp_files/$g.final.agp";

    my @contig_names;
    open my $in, "<", "$final_agpfile";
    while (<$in>) {
        chomp;
        next if /^#/;
        my @arr = split /\t/, $_;
        next if $arr[4] eq "U";
        push @contig_names, $arr[5];
    }
    my $nu = @contig_names;
    print "$nu\n";

    push @input_agpfiles, $final_agpfile;
    for my $f (@input_agpfiles) {
        my %agp_hash;
        open my $in, "<", $f;
        while (<$in>) {
            chomp;
            next if /^#/;
            next if not /^chr/;
            my @arr = split /\t/, $_;
            next if $arr[4] eq "U";
            $arr[0] =~ /(chr\d+)/;
            my $chr = $1;
            $agp_hash{$chr}++;
        }
        print "$f\t";
        for my $chr (@chrs) {
            if ( exists $agp_hash{$chr} ) {
                print "$agp_hash{$chr}\t";
            }
            else {
                print "0\t";
            }
        }
        print "\n";
    }
}
