#!/usr/bin/perl
use strict;
use warnings;

my @nucleotides = ( "A", "C", "T", "G" );
print "@nucleotides\n";  # or "@nucleotides","\n";
print '$nucleotides[0]      = ',$nucleotides[0],"\n";
print '@nucleotides[1,3]    = ',@nucleotides[1,3],"\n";

print 'length(@nucleotides) = ',length(@nucleotides),"\n";
      # the previous statement outputs "1", why ???

print 'length($nucleotides[1]) = ',length($nucleotides[1]),"\n";
      # length($nucleotides[1]) equals to length("C"), doesn't it ?

print '$#nucleotides        = ',$#nucleotides,"\n";
      # $#nucleotides tells us that last index is 3

print 'scalar(@nucleotides) = ',scalar(@nucleotides),"\n";
      # but there are 4 scalars in @nucleotides

my $a = "pep";
my $b = "kike";
my $c = "fran";
my $d = "kay";
my $e = "miguel";
my @users = ( $a, $b, $c, $d, $e );
print "--",join("--", @users),"--\n";
my @users = ( "$a $b", "$c $d", $e );
print "--",join("--", @users),"--\n";
my @users = ( '$a', '$b', '$c', '$d', '$e' );
print "--",join("--", @users),"--\n";

my @users       = qw( pep kike fran kay miguel );
print "--",join("--", @users),"--\n";
my @nucleotides = qw/ A C T G /;
print "--",join("--", @nucleotides),"--\n";

push @nucleotides, "N", ".";  #-> ("A","C","T","G","N",".")
print '@nucleotides = (',join(",", @nucleotides),")  # PUSH\n";

my $nuc = pop @nucleotides;      #-> ("A","C","T","G","N") && $nuc eq "."
print '@nucleotides = (',join(",", @nucleotides),")  # POP\n";
print '        $nuc = ',"$nuc\n";

my $nuc = shift @nucleotides;    #-> ("C","T","G","N") && $nuc eq "A"
print '@nucleotides = (',join(",", @nucleotides),")  # SHIFT\n";
print '        $nuc = ',"$nuc\n";

unshift @nucleotides, $nuc;   #-> ("A","C","T","G","N")
print '@nucleotides = (',join(",", @nucleotides),")  # UNSHIFT\n";

splice @nucleotides, 2, 1, $nuc;   #-> ("A","C","A","G","N")
print '@nucleotides = (',join(",", @nucleotides),")  # SPLICE (insert)\n";

