#!/usr/bin/perl
use strict;
use warnings;

# Initialization: set up variables to be used all along the script

my $ball = "O";
my $wall = "|";
my $distance = 25;
my $realdistance = $distance - 3;
my $line = '';

# Print the top ruler

for ( my $i = 0;        # initilization of counter
      $i < $distance;   # test (condition)
      $i = $i + 1) {    # increment counter

    printf "%d", ($i + 1) % 10;

};

print "\n";


# Move ball from left to right

my $numtime = 5;
my $j = 0;

while ( $j < $numtime ) {
	  
	  $line = '';
	  for ( my $i = 0;            # initilization of counter
			$i < $realdistance;   # test (condition)
			$i = $i + 1) {        # increment counter
				
				my $prespaces = " " x $i;
				my $postspaces = " " x ($realdistance - $i);
		  
				$line = $wall . $prespaces . $ball . $postspaces . $wall . "\r";
		  
				print STDERR $line;
				sleep(1);
				};
		  
	  $line = '';
	  
	  for ( my $i = 0;            # initilization of counter
			$i < $realdistance;   # test (condition)
			$i = $i + 1) {        # increment counter
				
			my $postspaces = " " x $i;
				my $prespaces = " " x ($realdistance - $i);

				$line = $wall . $prespaces . $ball . $postspaces . $wall . "\r";
				print STDERR $line;
				sleep(1);
				};
	 $j = $j + 1;
};

print STDERR "\n";

