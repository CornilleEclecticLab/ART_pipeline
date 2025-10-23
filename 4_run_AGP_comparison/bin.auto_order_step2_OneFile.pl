#!/usr/bin/perl
use warnings;
use strict;
use Data::Dumper;
use File::Basename;
use Getopt::Long;

# By Xilong CHEN
# Create date: 2022-06-27
# Contact: chen_xilong@outlook.com

my $usage = "perl $0 <Genome name> <chr> <chr align file>\n";
my $genome = shift @ARGV;
my $chr = shift @ARGV;
my $infile = shift @ARGV;

my %agp_hash;
my @agp_files = glob "../input/AGP_files/$genome.*.agp";
for my $agp_f (@agp_files) {
open my $inagp, "<", "$agp_f";
while (<$inagp>) {
    chomp;
    next if /^#/;
    next if not /^chr/;
    my @arr = split /\t/, $_;
    next if $arr[4] eq "U";
    $arr[0] =~ /(chr\d+)/;
    push @{$agp_hash{ $arr[5] } }, $arr[8];
}
}

# print Dumper \%agp_hash;

my %agp_uni;
for my $contig (keys %agp_hash) {
    my %tmphash;
    my $uni = "?";
    for (@{$agp_hash{ $contig } }) {
        $tmphash{$_} = 1;
    }
    my @tem_arr = keys %tmphash;
    if ( @tem_arr == 1 ) {
        $uni = ${$agp_hash{ $contig } }[0];
    }
    $agp_uni{$contig} = $uni;
}

# print Dumper \%agp_uni;
# exit;


my %tol_hash;
my $tidk_file = "../input/summary_tidk_csv/$genome.tidk_summary.txt";
open my $into, "<", "$tidk_file";
while (<$into>) {
    my ( $contig, $s, $e ) = split /\t/, $_;
    $tol_hash{$contig}{"1"} = $s;

    $tol_hash{$contig}{"2"} = $e;
}


# open my $in, "<", "temp.txt";
open my $in, "<", "$infile";

my @align_lines;
while (<$in>) {
    chomp;
    next if /^chr/;
    next if /    /;
    push @align_lines, $_;
}

my @order_con;
my @order_dir;
my @order_tel;

for (@align_lines) {
    my ( $contigs ) = split /\t/, $_;
    # print "$contigs\t";
    my @cons = split /-/, $contigs;
    my %ch;
    for (@cons) {
        next if /    /;
        $ch{$_} = 1;
    }
    my @keep = keys %ch;
    my $c = $keep[0];
    push @order_con, $c;
    push @order_dir, "$agp_uni{$c}"x11;
    my $tel;
        if ( $agp_uni{$c} eq "-" ) {
            $tel .= $tol_hash{$c}{"2"};
            $tel .= "-";
            $tel .= $tol_hash{$c}{"1"};
        }
        else {
            $tel .= $tol_hash{$c}{"1"};
            $tel .= "-";
            $tel .= $tol_hash{$c}{"2"};
        }
    push @order_tel, $tel;
}

print "$chr\t";
print join "=", @order_con;
print "\n";
print "$chr\t";
print join "=", @order_dir;
print "\n";
print "$chr\t";
print join "=", @order_tel;
print "\n";

