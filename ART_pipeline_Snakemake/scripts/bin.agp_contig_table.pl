use warnings;
use strict;
use File::Basename;

# By Xilong CHEN
# Create date: 2022-07-01
# Contact: chen_xilong@outlook.com
#!/usr/bin/perl


my $usage = "perl $0 <sample> <ALLMAPS.agp> <RagTag.agp> <final.agp> <chr list>\n";
die $usage if @ARGV != 5;

my $sample      = shift @ARGV;
my $allmaps_agp = shift @ARGV;
my $ragtag_agp  = shift @ARGV;
my $final_agp   = shift @ARGV;
my $chr_string  = shift @ARGV;

my @chrs = split /\s+/, $chr_string;

my @agp_files = (
    $allmaps_agp,
    $ragtag_agp,
    $final_agp
);

print "sample\tagp_file\ttotal_contigs\t", join("\t", @chrs), "\n";

for my $agp (@agp_files) {

    my %chr_count;
    my $total = 0;

    open my $in, "<", $agp or die "Cannot open $agp: $!\n";

    while (<$in>) {
        chomp;
        next if /^#/;
        next if /^\s*$/;

        my @arr = split /\t/, $_;

        next if @arr < 9;
        next if $arr[4] eq "U";

        my $chr = $arr[0];

        # Keep compatibility with old scripts:
        # chr1, chr1_RagTag, chr10_RagTag -> chr1, chr10
        if ($chr =~ /(chr\d+)/) {
            $chr = $1;
        } else {
            next;
        }

        $chr_count{$chr}++;
        $total++;
    }

    close $in;

    print "$sample\t", basename($agp), "\t$total";

    for my $chr (@chrs) {
        my $n = exists $chr_count{$chr} ? $chr_count{$chr} : 0;
        print "\t$n";
    }

    print "\n";
}