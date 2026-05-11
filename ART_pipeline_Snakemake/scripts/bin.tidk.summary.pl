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

# my $inf = shift @ARGV;
# my $outf = shift @ARGV;
my ($inf, $outf) = @ARGV;

# my $f = "../../run_tidk/output/MSYL_DNK.hap1_telomeric_repeat_windows.csv";

open my $in, "<", $inf or die "Cannot open input: $inf\n";
open my $ou, ">", $outf or die "Cannot open output: $outf\n";

my %telo_hash;
my $header = <$in>;  # skip header line

while (<$in>) {
    chomp;
    my @fields = split /\t/;
    next unless @fields >= 4;

    my ( $contig, $window, $fwd, $rev ) = @fields[0, 1, 2, 3];
    next unless defined $window && defined $fwd && defined $rev;

    my $total = $fwd + $rev;
    $telo_hash{$contig}{$window} = $total;
}

for my $contig ( sort keys %telo_hash ) {
    my @windows = sort { $a <=> $b } keys %{ $telo_hash{$contig} };
    my ($tstart, $tend) = (0, 0);
    
    if ( @windows > 6 ) {

        $tstart += $telo_hash{$contig}{$windows[0]};
        $tstart += $telo_hash{$contig}{$windows[1]};
        $tstart += $telo_hash{$contig}{$windows[2]};
        $tend   += $telo_hash{$contig}{$windows[-1]};
        $tend   += $telo_hash{$contig}{$windows[-2]};
        $tend   += $telo_hash{$contig}{$windows[-3]};
 

        # for ( 0, 1, 2 ) {
        #     $tstart += $telo_hash{$contig}{ $windows[$_] };
        # }
        # for ( -1, -2, -3 ) {
        #     $tend += $telo_hash{$contig}{ $windows[$_] };
        # }
    } else {
        $tstart += $telo_hash{$contig}{ $windows[0] };
        $tend   += $telo_hash{$contig}{ $windows[-1] };
    }

    # my $st_type = "NNNNN";
    # my $et_type = "NNNNN";
    # $st_type = "TTTTT" if $tstart > 100;
    # $et_type = "TTTTT" if $tend > 100;

    my $st_type = $tstart > 100 ? "TTTTT" : "NNNNN";
    my $et_type = $tend   > 100 ? "TTTTT" : "NNNNN";


    print $ou "$contig\t$st_type\t$et_type\t$tstart\t$tend\n";

}
