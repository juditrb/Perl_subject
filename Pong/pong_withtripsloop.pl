#!/usr/bin/perl
use strict;
use warnings;
#
# higher time resolution for sleep()
use Time::HiRes;

# using colors https://en.wikipedia.org/wiki/ANSI_escape_code
my $blueon   = "\033[01;34m";
my $greenon  = "\033[01;32m";
my $redon    = "\033[01;91m";
my $coloroff = "\033[00m";

# initialize the ball and walls
my $wall       = $redon   . "|" . $coloroff;
my $ball       = $greenon . "O" . $coloroff;
my $rightball  = "···" . $ball; 
my $leftball   = $ball . "···"; 
my $distance   = 50;
my $ball_speed = 0.01;
my $trips      = 20;

# the program has to move forward and
# backward the "ball" between the two walls
# as shown below:
#  1234567890
#  |O       |
#  | O      |
#  |  O     |
#  |   O    |
#  |    O   |

# print a ruler to verify the distance run
for (my $i = 0; $i < $distance; $i++) {

    printf "%d", ($i+1) % 10;
    
};
print "\n";

my $realdistance = $distance - 6;
                 # to remove the space for the 2 walls and the ball itself,
                 # plus 3 of the trace

for (my $j = 0; $j < $trips; $j++) {

    # making the ball run to the right
    for (my $position = 0 ; $position <= $realdistance ; $position++) {

        my $prespace  = " " x $position;
        my $postspace = " " x ($realdistance - $position);
        my $line = $wall . $prespace . $rightball .
                   $postspace . $wall . sprintf(" [ %02d ]", $j);
        
        print STDERR "$line\r";
        
        Time::HiRes::sleep($ball_speed);
        
    }; # for right
    
    # making the ball run to the left
    #
    # IMPORTANT: on this implementation you can see that we do not change
    # pre/post space vars but we decrement the counter $position...
    #
    for (my $position = $realdistance ; $position >= 0 ; $position--) {
        
        my $prespace  = " " x $position;
        my $postspace = " " x ($realdistance - $position);
        my $line = $wall . $prespace . $leftball . $postspace .
                   $wall . sprintf(" [ %02d ]", $j);
        
        print STDERR "$line\r";
        
        Time::HiRes::sleep($ball_speed);
        
    }; # for left

}; # for $j 

print "\n";
