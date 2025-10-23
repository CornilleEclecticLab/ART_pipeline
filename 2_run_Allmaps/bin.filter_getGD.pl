#!/usr/bin/perl
use warnings;
use strict;
use Data::Dumper;
use File::Basename;
use Getopt::Long;

# By Xilong CHEN
# Create date: 2022-06-14
# Contact: chen_xilong@outlook.com

my $usage = "perl $0 blast_re_file out_csv_file gdfile\n";
die $usage if @ARGV != 3;

my $blast_f  = shift @ARGV;
my $out_file = shift @ARGV;
my $gd_file  = shift @ARGV;

open my $ou, ">", "$out_file";

my %snp_hash;
open my $in1, "<", "$blast_f";
while (<$in1>) {
    chomp;
    my @arr      = split /\t/, $_;
    my $marker   = $arr[0];
    my $scaffold = $arr[1];
    my $identity = $arr[2];
    next if $identity < 98;
    my $ph_po = $arr[9];
    $ph_po = $arr[10] if $arr[10] > $arr[9];
    $snp_hash{$marker}{"match_nu"} += 1;
    $snp_hash{$marker}{$scaffold} = $ph_po;
}

my %genetic_hash;
open my $in2, "<", "$gd_file";
<$in2>;
while (<$in2>) {
    chomp;
    my ( $marker, $LG, $gen_dis ) = split /\t/, $_;
    $genetic_hash{$marker}{"LG"}      = $LG;
    $genetic_hash{$marker}{"gen_dis"} = $gen_dis;
}

# print Dumper \%genetic_hash;
# print Dumper \%snp_hash;
print $ou "Scaffold ID,scaffold position,LG,genetic position\n";
for my $marker ( sort keys %snp_hash ) {
    next if $snp_hash{$marker}{"match_nu"} ne 1;
    my @tmp = keys %{ $snp_hash{$marker} };
    my $scaffold;
    for my $t (@tmp) {
        next if $t eq "match_nu";
        $scaffold = $t;
    }
    my $ph_po = $snp_hash{$marker}{$scaffold};
    next if not exists $genetic_hash{$marker}{"LG"};

    my $LG      = $genetic_hash{$marker}{"LG"};
    my $gen_dis = $genetic_hash{$marker}{"gen_dis"};
    print $ou "$scaffold,$ph_po,$LG,$gen_dis\n";
}

