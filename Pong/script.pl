#!/usr/bin/perl

use strict;
use warnings;

use Data::Dumper;

my $a = "to bit or not to bit\n";
my $b = "to bit or not to bit";
my $c = " ";
my $d = " ";

$c = substr($b, 0,  6);
$d = substr($b, 10);

print Dumper ($d);