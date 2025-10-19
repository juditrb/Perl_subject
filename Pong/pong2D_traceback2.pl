#!/usr/bin/perl
use strict;
use warnings;

# higher time resolution for sleep()
use Time::HiRes;

# declare and initialize main variables

# using colors, see https://en.wikipedia.org/wiki/ANSI_escape_code
my $blueon    = "\033[01;34m";
my $greenon   = "\033[01;32m";
my $redon     = "\033[01;91m";
my $coloroff  = "\033[00m";

# initialize the ball and walls strings
my $floor     = $redon   . "#" . $coloroff;
my $wall      = $redon   . "#" . $coloroff;
my $ball      = $greenon . "O" . $coloroff;  # Ball represented by "O"
my $traceback = ".";  # Traceback represented by "."

# defining some limits for the size of the drawing canvas, etc
my $width      = 40;
my $height     = 7;
my $ball_speed = 0.1;
my $trips      = 10;

# setting the escape codes to place the cursor
# back to the initial upper left position on the terminal
my $backseven = "\r\033[".$height."F";

# print a ruler to verify the distance run
print STDERR " ";
for ( my $i = 0; $i < $width; $i++) {
    printf STDERR "%d", $i % 10; # highlighting the matrix col indexes
}
print STDERR "\n";

my $realwidth = $width - 3;

# create the drawing canvas
my @space = ();
for (my $i = 0; $i < $height; $i++) {
    $space[$i] = [ (" ") x $width ];
}

# moving the ball across the matrix
my $x = 3;
my $y = 3;

my $xd = +1;
my $yd = +1;

my $totalmoves = $width * 2 * $trips;

# Auxiliary array to save the last two movements
my @last_movements;

for (my $T = 0; $T < $totalmoves; $T++) {
    $space[$x][$y] = $ball;

    my $render = "";
    for (my $i = 0; $i < $height; $i++) {
        $render .= $i;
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
        if ($i == 0) {
            $render .= sprintf(" [T=%03d:X=%02d:Y=%02d]", $T, $x, $y);
        };
        $render .= "\n";
    };

    print STDERR $render . $backseven;
    Time::HiRes::sleep($ball_speed);

    # Save the current position before updating
    unshift @last_movements, [$x, $y];

    # Keep only the last two movements
    pop @last_movements if scalar @last_movements > 2;

    $x += $xd;
    $y += $yd;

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
}

print STDERR "\n" x $height;

exit(0);