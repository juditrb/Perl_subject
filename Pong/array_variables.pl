#!/usr/bin/perl

use strict;
use warnings;

# Examples of array variables
@numbers     = ( 1.0, 2.1, 3.2, 4.3, 5.4, 6.5, 7.6, 8.7, 9.8, 10.9 );
@users       = ( "pep", "kike", "fran", "kay", "miguel" );
@nucleotides = ( "A", "C", "T", "G" );

print "--",join("--", @numbers),"--\n";
print "--",join("--", @users),"--\n";

print @nucleotides,"\n";
print "@nucleotides\n";  # or "@nucleotides","\n";
print '@nucleotides         = (',join(",", @nucleotides),")\n";
print '$nucleotides[1]      = ',$nucleotides[1],"\n";
print '@nucleotides[1,3]    = ',@nucleotides[1,3],"\n";

# Length of an Array
print 'length(@nucleotides) = ',length(@nucleotides),"\n";
      # the previous statement outputs "1", why ???
print 'length($nucleotides[1]) = ',length($nucleotides[1]),"\n";
      # length($nucleotides[1]) equals to length("C"), doesn't it ?

print '$#nucleotides        = ',$#nucleotides,"\n";
      # $#nucleotides tells us that last index is 3
print 'scalar(@nucleotides) = ',scalar(@nucleotides),"\n";
      # but there are 4 scalars in @nucleotides

# Variable interpolation ???
$a = "pep";
$b = "kike";
$c = "fran";
$d = "kay";
$e = "miguel";
@users = ( $a, $b, $c, $d, $e );
print "--",join("--", @users),"--\n";
@users = ( "$a $b", "$c $d", $e );
print "--",join("--", @users),"--\n";
@users = ( '$a', '$b', '$c', '$d', '$e' );
print "--",join("--", @users),"--\n";

# Quoting scalars in a vector
@users       = qw( pep kike fran kay miguel );
print "--",join("--", @users),"--\n";
@nucleotides = qw/ A C T G /;
print "--",join("--", @nucleotides),"--\n";

# Creating a reference to an array value
#    (points to a memory address, but refers to
#     a block of consecutive memory addresses)
$ary = \@nucleotides;
print $ary,"\n"; # $ary looks like "ARRAY(0x51f4b0)"

# Anonymous array
$anon_ary = [ @numbers[2,5,7,9] ];
print $anon_ary,"\n";

# De-referencing
print (@$ary)[1],"\n";  # (@$ary)[1] eq $nucleotides[1]
print ${$ary}[1],"\n";  # ${$ary}[1] eq $nucleotides[1] 
print  $ary->[1],"\n";  #  $ary->[1] eq $nucleotides[1]
print $anon_ary->[1],"\n"; # this outputs "5.4", doesn't it ?