#!/usr/bin/perl
use warnings;
use strict;
use Data::Dumper;
use File::Basename;
use Getopt::Long;

# By Xilong CHEN
# Create date: 2022-06-27
# Contact: chen_xilong@outlook.com

my $usage = "perl $0 <input csv> <output file name>\n";
die $usage if @ARGV != 2;

my $inf = shift @ARGV;
my $outf = shift @ARGV;

# my $f = "../../run_tidk/output/MSYL_DNK.hap1_telomeric_repeat_windows.csv";
open my $ou, ">", $outf;

open my $in, "<", "$inf";
my %telo_hash;
<$in>;
while (<$in>) {
    chomp;
    my ( $contig, $w, $ft, $rt ) = split /\,/, $_;
    my $t = $ft + $rt;
    $telo_hash{$contig}{$w} = $t;
}
for my $contig ( sort keys %telo_hash ) {
    my @windows = sort { $a <=> $b } keys %{ $telo_hash{$contig} };
    my $tstart  = 0;
    my $tend    = 0;
    if ( @windows > 6 ) {
        for ( 0, 1, 2 ) {
            $tstart += $telo_hash{$contig}{ $windows[$_] };
        }
        for ( -1, -2, -3 ) {
            $tend += $telo_hash{$contig}{ $windows[$_] };
        }
    }
    else {
        $tstart += $telo_hash{$contig}{ $windows[0] };
        $tend   += $telo_hash{$contig}{ $windows[-1] };

    }
    my $st_type = "NNNNN";
    my $et_type = "NNNNN";
    $st_type = "TTTTT" if $tstart > 100;
    $et_type = "TTTTT" if $tend > 100;
    print $ou "$contig\t$st_type\t$et_type\t$tstart\t$tend\n";

}
