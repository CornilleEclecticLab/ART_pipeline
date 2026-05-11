#!/usr/bin/perl
use warnings;
use strict;
use Data::Dumper;
use File::Basename;
use Getopt::Long;

# By Xilong CHEN
# Create date: 2022-06-20
# Contact: chen_xilong@outlook.com

my $usage =
  "perl $0 <Genome name> <AGP file 1> <AGP file 2> <chr align file>\n";
die $usage if @ARGV != 4;
my $genome = shift @ARGV;
my $agp_fa = shift @ARGV;
my $agp_fb = shift @ARGV;
my $infile = shift @ARGV;

my %agp_fa_hash;
open my $infa, "<", "$agp_fa";
while (<$infa>) {
    chomp;
    next if /^#/;
    next if not /^chr/;
    my @arr = split /\t/, $_;
    next if $arr[4] eq "U";
    $arr[0] =~ /(chr\d+)/;
    $agp_fa_hash{ $arr[5] } = $arr[8];
}

# print Dumper \%agp_fa_hash;

my %agp_fb_hash;
open my $infb, "<", "$agp_fb";
while (<$infb>) {
    chomp;
    next if /^#/;
    next if not /^chr/;
    my @arr = split /\t/, $_;
    next if $arr[4] eq "U";
    $arr[0] =~ /(chr\d+)/;
    $agp_fb_hash{ $arr[5] } = $arr[8];
}

my %tol_hash;
my $tidk_file = "../input/summary_tidk_csv/$genome.tidk_summary.txt";
open my $into, "<", "$tidk_file";
while (<$into>) {
    my ( $contig, $s, $e ) = split /\t/, $_;
    $tol_hash{$contig}{"1"} = $s;

    $tol_hash{$contig}{"2"} = $e;
}

#  print Dumper \%tol_hash;

# exit;

open my $in, "<", "$infile";
my $head = <$in>;
chomp $head;
my ( $chr, $fa, $fb ) = split /\s+/, $head;
print "$head\tdirection\tTelomeres_with_d\n";

my @align_lines;
while (<$in>) {
    chomp;
    unshift @align_lines, $_;
}

for (@align_lines) {
    my ( $type, $contigs ) = split /\|/, $_;
    print $contigs . "\t";
    my ( $c_a, $c_b ) = split /-/, $contigs;
    if ( exists $agp_fa_hash{$c_a} ) {
        print "$agp_fa_hash{$c_a}=";
    }
    else {
        print "*=";
    }
    if ( exists $agp_fb_hash{$c_b} ) {
        print "$agp_fb_hash{$c_b}";
    }
    else {
        print "*";
    }
    print "\t";
    if ( exists $agp_fa_hash{$c_a} ) {

        if ( $agp_fa_hash{$c_a} eq "-" ) {
            print $tol_hash{$c_a}{"2"};
            print $tol_hash{$c_a}{"1"};
            print "=";
        }
        else {
            print $tol_hash{$c_a}{"1"};
            print $tol_hash{$c_a}{"2"};
            print "=";
        }
    }
    else {
        print "********";
        print "=";
    }

    if ( exists $agp_fb_hash{$c_b} ) {

        if ( $agp_fb_hash{$c_b} eq "-" ) {
            print $tol_hash{$c_b}{"2"};
            print $tol_hash{$c_b}{"1"};
        }
        else {
            print $tol_hash{$c_b}{"1"};
            print $tol_hash{$c_b}{"2"};
        }
    }
    else {
        print "********";
    }

    print "\n";
}
