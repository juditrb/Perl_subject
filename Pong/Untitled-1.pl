#!usr/bin/perl
use strict;
use warnings;

my $countdown = 5;

while ($countdown >= 0) {
    print "\rCountdown: $countdown";
    sleep(1);
    $countdown--;
}


