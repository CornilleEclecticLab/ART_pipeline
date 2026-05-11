#!/usr/bin/perl
use warnings;
use strict;
use Data::Dumper; #modif by Somia
use File::Basename;
use Getopt::Long;

# By Xilong CHEN
# Create date: 2022-06-15
# Contact: chen_xilong@outlook.com

my $usage = "perl $0 <AGP file 1> <AGP file 2> <chr name>\n";
die $usage if @ARGV != 3;

my $agp_fa = shift @ARGV;
my $agp_fb = shift @ARGV;

my $chr = shift @ARGV;


my $fa = basename $agp_fa;
my $fb= basename $agp_fb;

    print "$chr $fa $fb\n";


use Algorithm::NeedlemanWunsch;
### scoring function:
sub score_sub {
    if ( !@_ ) {
        return 0;    # gap penalty
    }
    ## mismatch scores -1, match +1
    return ( $_[0] eq $_[1] ) ? 1 : -1;
}

# AGP file

my %agp_fa_hash;
open my $infa, "<", "$agp_fa";
while (<$infa>) {
    chomp;
    next if /^#/;
    next if not /^chr/;
    my @arr = split /\t/, $_;
    next if $arr[4] eq "U";
    $arr[0] =~ /(chr\d+)/;
    push @{ $agp_fa_hash{$1} }, $arr[5];
    #my $chr_name = $arr[0]; #modif by Somia
    #push @{ $agp_fa_hash{$chr_name} }, $arr[5]; #modif by Somia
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
    push @{ $agp_fb_hash{$1} }, $arr[5];
    #my $chr_name = $arr[0]; #modif by Somia, to rm
    #push @{ $agp_fa_hash{$chr_name} }, $arr[5]; #modif by Somia, to rm
}

    my @a = @{ $agp_fa_hash{$chr} };
    my @b = @{ $agp_fb_hash{$chr} };

    # # sequences come as strings normally
    # my $a = "12-34-56-78";
    # my $b = "12-56";
    # my @a = split /-/, $a; # make an array
    # my @b = split /-/, $b;

## callbacks that print something useful
## prints an 'alignment string' in the order of the
## recursion of the dynamic programming algorithm
## print "-" only on match
    sub on_align {
        print "align|", "", $a[ $_[0] ],
          ( $a[ $_[0] ] eq $b[ $_[1] ] ) ? "-" : " ", $b[ $_[1] ], "\n";
    }
    sub on_shift_a { print "gap  |", "", $a[ $_[0] ], "-           \n" }
    sub on_shift_b { print "gap  |", "           -", $b[ $_[0] ], "\n" }
### Dumb select, need to return one of the keys for alternative
### alignments with equal score. Here, we always take the first option, but don't print it.

    sub on_select_align {
        print "(select_align)\n";
        return ( keys( %{ $_[0] } ) )[0];
    }
## one gets the same behaviour with not assigning on_select_align, I am too lazy to implement this callback correctly ...

    my $matcher = Algorithm::NeedlemanWunsch->new( \&score_sub );
    my $score   = $matcher->align(
        \@a,
        \@b,
        {
            align   => \&on_align,
            shift_a => \&on_shift_a,
            shift_b => \&on_shift_b,

            #               select_align => \&on_select_align
        }
    );


