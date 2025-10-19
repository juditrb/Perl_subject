#!/usr/bin/perl
use strict;
use warnings;
#
# higher time resolution for sleep()
use Time::HiRes;

###
### declare and initialize main variables

# using colors, see https://en.wikipedia.org/wiki/ANSI_escape_code
my $blueon    = "\033[01;34m";
my $greenon   = "\033[01;32m";
my $redon     = "\033[01;91m";
my $coloroff  = "\033[00m";

# initialize the ball and walls strings
my $floor     = $redon   . "#" . $coloroff; # $redon   . "-" . $coloroff;
my $wall      = $redon   . "#" . $coloroff; # $redon   . "|" . $coloroff;
my $ball      = $greenon . "O" . $coloroff;
my $traceback = ".";
# my $rightball  = "···" . $ball; 
# my $leftball   = $ball . "···"; 

# defining some limits for the size of the drawing canvas, etc
my $width      = 40;
my $height     = 7;
my $ball_speed = 0.1;
my $trips      = 10;

# setting the escape codes to place the cursor
# back to the initial upper left position on the terminal
my $backseven = "\r\033[".$height."F";

# the program has to move forward and
# backward the "ball" between the two walls
# as shown below:
#  1234567890
#  ----------
#  |O       |
#  | O     O|
#  |  O   O |
#  |   O O  |
#  |    O   |
#  ----------

###
### print a ruler to verify the distance run
print STDERR " ";
for ( my $i = 0;     # initilization of counter
      $i < $width;   # test (condition)
      $i++) {        # increment counter

    printf STDERR "%d", $i % 10; # highlighting the matrix col indexes
    
};
print STDERR "\n";

my $realwidth = $width - 3;
                # to remove the space for the 2 walls
                # and the ball itself,

###
### create the drawing canvas

my @space = ();

# let's initialize the drawing canvas

$space[0] = $space[$height - 1] = [ ($floor) x $width ];

# let's fill the matrix with white spaces,
# first the outer loop going through matrix rows
for (my $i = 1; $i < $height - 1; $i++) {  

      $space[$i][0] = $space[$i][$width - 1] = $wall;
      
      # then, for each row,
      # inner loop is going through the matrix columns
      for (my $j = 1; $j < $width - 1; $j++) {
      
            $space[$i][$j] = " ";
      
      };

};

###
### moving the ball across the matrix

# setting ball starting position
my $x = 3;
my $y = 3;

# those are the "d"elta variables
# (by default set to positive increments),
# we will use them to change current ball position
# with respect to the canvas margins (defined by walls)
my $xd = +1;
my $yd = +1;

# we will nee to move the ball as many times as
# the number of colums times 2 (for left to right
# and right to left), then multiplied by the number of trips
my $totalmoves = $width * 2 * $trips;

my @last_movements;  

# looping through possible ball moves (totalmoves)
for (my $T = 0; $T < $totalmoves; $T++) {

      # place the ball in the drawing canvas
      # at the current x and y position
      $space[$x][$y] = $ball;

      # initialize the render "device",
      # which is a text string here
      my $render = "";
       
      # print the current canvas,
      # first by looping through canvas rows
      for (my $i = 0; $i < $height; $i++) {
      
            # adding info about the row index on the left
            $render .= $i;
            
            # then by looping through canvas cols
            for (my $j = 0; $j < $width; $j++) {
                  if (defined $last_movements[0] && defined $last_movements[0][1] && defined $last_movements[0][0] &&
                        $j == $last_movements[0][1] && $i == $last_movements[0][0]) {
                        $render .= $traceback;  # Display traceback as "."
                  } elsif (defined $last_movements[1] && defined $last_movements[1][1] && defined $last_movements[1][0] &&
                              $j == $last_movements[1][1] && $i == $last_movements[1][0]) {
                        $render .= $traceback;  # Display traceback as "."
                  } elsif ($j == $y && $i == $x) {
                        $render .= $ball;  # Display the original ball
                  } else {
                        $render .= " ";
                  }
            };

            # if we are adding first row chars,
            # append to that line the current values for $T, $x, and $y
            if ($i == 0) {
                  $render .= sprintf(" [T=%03d:X=%02d:Y=%02d]",
                                     $T, $x, $y);
            };
            
            $render .= "\n";
            
      };
      
      # we alway add the backseven control chars
      # to current render string,
      # to start next iteration at same terminal position
      print STDERR $render . $backseven;

      Time::HiRes::sleep($ball_speed);
      # Save the current position before updating
      unshift @last_movements, [$x, $y];

      # Keep only the last two movements
      pop @last_movements if scalar @last_movements > 2;
      # delete ball from current canvas position, to clean that position
      $space[$x][$y] = " ";
      
      # change current position
      $x += $xd;
      $y += $yd;
      
      # checking if the new coordinates are still 
      # within the limits defined by the walls
      if ($x == $height - 1) {
            $xd = -1;
            $x += $xd;
      };
      if ($y == $width - 1) {
            $yd = -1;
            $y += $yd;
      };
      if ($x == 0) {
            $xd = +1;
            $x += $xd;
      };
      if ($y == 0) {
            $yd = +1;
            $y += $yd;
      };
      
}; # for $j 

print STDERR "\n" x $height;

exit(0);

# this will not appear on the output
# because of above "exit" function
print STDERR "blablabla\n";

