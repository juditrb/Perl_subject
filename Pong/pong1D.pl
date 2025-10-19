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
my $wall       = $redon   . "|" . $coloroff;  # the variable wall will be red, also it'll be written by | symbol and then coloroff (we don't want to see any more)
my $ball       = $greenon . "O" . $coloroff;  # the variable ball will be green, also it'll be written by O and coloroff
my $rightball  = "···" . $ball; # we want to see the last three dots done by the ball and then the ball when it's going to the right direction
my $leftball   = $ball . "···"; # we want to see the last three dots done by the ball and then the ball when it's going to the left direction
my $distance   = 50; # the distance of the one side to the other is 50
my $ball_speed = 0.01; # the speed of the ball will be 0.01 seconds
my $trips      = 20; # we want to repeat the loop 20 times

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
for ( my $i = 0;            # initilization of counter
      $i < $distance;   # test (condition)
      $i = $i + 1) {        # increment counter

    printf "%d", ($i+1) % 10;
    
};
print "\n";

my $realdistance = $distance - 6; # 6 is because of removing the space for the 2 walls and the ball itself (3) and 3 more of the trace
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
    # but now we reversed the condition and replaced an increment by a decrement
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
