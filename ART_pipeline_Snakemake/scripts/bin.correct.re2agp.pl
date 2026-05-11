#!/usr/bin/perl
use warnings;
use strict;
use Data::Dumper;
use File::Basename;
use Getopt::Long;

# By Xilong CHEN
# Create date: 2022-06-27
# Contact: chen_xilong@outlook.com

#my $usage = "perl $0 <Genome name> <correct.re file> <allmap_agp prefix>\n"; rm by Somia
my $usage = "perl $0 <Genome name> <auto.re file> <source AGP file>\n"; #add by Somia
die $usage if @ARGV != 3;

my $genome = shift @ARGV;
my $infile = shift @ARGV;

#my $prefix = shift @ARGV; rm by Somia
#my $agpfile = "../input/AGP_files/$genome.$prefix"; rm by Somia
my $agpfile = shift @ARGV; # add by Somia

open my $in, "<", $infile;
my %chr_hash;
my %contig_dir_hash;
$/ = "####\n";
while (<$in>) {
    $_ =~ s/=/=\|=/g;
    # print $_;
    my @lines = split /\n/, $_;
    my ($chr, $contigs) = split /\t/, $lines[0];
    # print "$chr\t$contigs\n";
    my @frags =  split /=/, $contigs;
    for my $frag (@frags) {
        push @{ $chr_hash{$chr} }, $frag;
    }
    my (undef, $contig_dirs) = split /\t/, $lines[1];
        my @dir_frags =  split /=/, $contig_dirs;
    for my $frag (@dir_frags) {
        my ($dir) = split //, $frag;
        push @{ $contig_dir_hash{$chr} }, $dir;
    }
}
$/ = "\n";
# print Dumper \%hash;


my %agp_hash;
open my $inagp, "<", "$agpfile";
while (<$inagp>) {
    chomp;
    next if /^#/;
    my @arr = split /\t/, $_;
    next if $arr[4] eq "U";
    $agp_hash{ $arr[5] } = $arr[7];
}

my @contig_names = sort keys %agp_hash;


print "## agp-version 2.1
# AGP created by Xilong Chen\n";

for my $chr (sort keys %chr_hash) {
    my @elements = @{$chr_hash{$chr}};
    my @dirs = @{$contig_dir_hash{$chr}};
    my $start = 1;
    for my $i (0 .. $#elements) {
        my $dir = $dirs[$i];
        my $j = $i +1;
        my $e = $elements[$i];
        if ($e eq "|") {
            my $end = $start + 100 - 1;
            print "$chr\t$start\t$end\t$j\tU\t100\tscaffold\tyes\talign_genus;map\n";
            $start += 100;

        }else {
            my $length = $agp_hash{ $e };
            my $end = $start + $length - 1;
            print "$chr\t$start\t$end\t$j\tW\t$e\t1\t$length\t$dir\n";
            $start += $length;
        }
        @contig_names = grep { $_ ne $e } @contig_names;
    }
}

for my $c (@contig_names) {
    my $length = $agp_hash{ $c };
    print "$c\t1\t$length\t1\tW\t$c\t1\t$length\t?\n";
}
