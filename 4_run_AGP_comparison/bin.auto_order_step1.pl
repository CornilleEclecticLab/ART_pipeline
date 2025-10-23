#!/usr/bin/perl
use warnings;
use strict;
use Data::Dumper;
use File::Basename;
use Getopt::Long;

# By Xilong CHEN
# Create date: 2022-06-27
# Contact: chen_xilong@outlook.com

my $usage = "perl $0 <Genome name> <chr>\n";
my $genome = shift @ARGV;
my $chr = shift @ARGV;


my @pairs = qw/
mapvsrag1.re.txt
mapvsrag2.re.txt
rag1vsrag2.re.txt
/;

my @all;

for my $p (@pairs) {
    #print "Processing pair $p\n";
    my $f = "../output/s01.agp.tidk/$genome/$genome.$chr.$p";
    #print "$f\n";
    my @con_arr;
    open my $in, "<", $f or die "Impossible d'ouvrir le fichier $f : $!";
    <$in>;
    while (<$in>) {
        chomp;
        my ($configs, $dir, $tol) = split /\t/, $_;
        next if $configs =~ /    /;
        my ($con) = split /-/, $configs;
        push @con_arr, $con;
    }
    my $con_str = join "-", @con_arr;
    push @all, $con_str;
    # print "Added $con_str to \@all\n";
}

#print "Final contents of \@all: @all\n";
#print Dumper \@all;


sub shortest_index {
    my $min = 99999999;
    my $min_i = 0;
    for (0 .. $#_) {              # for each index
        my $len = length $_[$_];  # only get length once per item
        if ($len < $min) {        # save index and update max if shorter
            $min = $len;
            $min_i = $_;
        }
    }
    $min_i   # return the largest item
}
my $min_index = shortest_index @all;

#print "\$min_index : $min_index \n";

#print "Before splice contents of \@all: @all\n";

splice(@all, $min_index, 1);

#print "After splice contents of \@all: @all\n";


use Algorithm::NeedlemanWunsch;
### scoring function:
sub score_sub {
    if ( !@_ ) {
        return 0;    # gap penalty
    }
    ## mismatch scores -1, match +1
    return ( $_[0] eq $_[1] ) ? 1 : -1;
}


    my @a = split /-/, $all[0];
    my @b = split /-/, $all[1];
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


