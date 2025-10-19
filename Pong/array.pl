#!/usr/bin/perl
use strict;
use warnings;
use Time::HiRes;

# Colors
my $blueon    = "\033[01;34m";
my $greenon   = "\033[01;32m";
my $redon     = "\033[01;91m";
my $coloroff  = "\033[00m";

# Ball colors for last two movements
my $second_last_mov = '.';
my $last_mov = '.';

# initialize the ball and walls strings
my $floor     = $redon   . "#" . $coloroff;
my $wall      = $redon   . "#" . $coloroff;
my $ball      = $greenon . "O" . $coloroff;

# defining some limits for the size of the drawing canvas, etc
my $width      = 40;
my $height     = 7;
my $ball_speed = 0.1;
my $trips      = 10;

# setting the escape codes to place the cursor
# back to the initial upper left position on the terminal
my $backseven = "\r\033[".$height."F";

# Array to store the last two movements
my @last_movements = ('.', '.');

# create the drawing canvas
my @space = ();

# let's initialize the drawing canvas
$space[0] = $space[$height - 1] = [ ($floor) x $width ];

# let's fill the matrix with white spaces
for (my $i = 1; $i < $height - 1; $i++) {
    $space[$i][0] = $space[$i][$width - 1] = $wall;
    for (my $j = 1; $j < $width - 1; $j++) {
        $space[$i][$j] = " ";
    }
}

# moving the ball across the matrix
my $x = 3;
my $y = 3;
my $xd = +1;
my $yd = +1;
my $totalmoves = $width * 2 * $trips;

# looping through possible ball moves (totalmoves)
for (my $T = 0; $T < $totalmoves; $T++) {

    # Store the previous position of the ball
    $last_movements[0] = $last_movements[1];

    # place the ball in the drawing canvas at the current x and y position
    $space[$x][$y] = $ball;

    # initialize the render "device"
    my $render = "";

    # print the current canvas
    for (my $i = 0; $i < $height; $i++) {
        $render .= $i;
        for (my $j = 0; $j < $width; $j++) {
            if ($i == $x && $j == $y) {
                $render .= $ball;
            } elsif (($i == $x - 1 && $j == $y - 1) || ($i == $x + 1 && $j == $y + 1)) {
                $render .= $second_last_mov;
            } elsif (($i == $x - 1 && $j == $y) || ($i == $x + 1 && $j == $y)) {
                $render .= $last_mov;
            } else {
                $render .= ' ';
            }
        }
        if ($i == 0) {
            $render .= sprintf(" [T=%03d:X=%02d:Y=%02d]", $T, $x, $y);
        }
        $render .= "\n";
    }

    # add the backseven control chars to current render string
    print STDERR $render . $backseven;

    Time::HiRes::sleep($ball_speed);

    # delete ball from current canvas position
    $space[$x][$y] = " ";

    # change current position
    $x += $xd;
    $y += $yd;

    # checking if the new coordinates are still within the limits defined by the walls
    if ($x == $height - 1) {
        $xd = -1;
        $x += $xd;
    }
    if ($y == $width - 1) {
        $yd = -1;
        $y += $yd;
    }
    if ($x == 0) {
        $xd = +1;
        $x += $xd;
    }
    if ($y == 0) {
        $yd = +1;
        $y += $yd;
    }
}

print STDERR "\n" x $height;

exit(0);