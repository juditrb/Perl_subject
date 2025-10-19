#!/usr/bin/perl
use strict;
use warnings;

# Initialization

my $x = 15;
my $i = 1;
my $sum = 0;

# Loop of sum of integers

while ($i <= $x) {

    print STDERR "#-> $i\n";

    $sum = $sum + $i;

    $i = $i + 1;

};

# Output result

print STDOUT "# The sum of integers from 1 to $x is $sum\n";

