
###EXercise1b

#!usr/bin/perl
use strict;
use warnings;

##Exercise 1
#my $countdown = 10;

#while ($countdown >= 0) {
  #print "\nCountdown: $countdown";
  #sleep(1);                           #sleep for 10 seconds
  #$countdown--;
#}

##Exercise1c

#while(1) {
  #print "Input: ";
  #my $user_input = <STDIN>; #Reading a line from the user
  #chomp($user_input); 
  
  #if ($user_input eq '<RETURN>') {
    #print "Tell me more...\n"; 
  #}
#}

##Exercise2a

#print "Of which number do you want to obtain its factorial?: ";
#my $line = <STDIN>;
#chomp($line);

#if ($line >= 0){
 # my $factorial = 1;

 # for my $i (1..$line) {

#  $factorial *= $i ;
#  };

 # print "Factorial of $line is $factorial\n";
#} else {
 # print "Enter a positive integer.\n";
#}

##Exercise2c

#!/usr/bin/perl
#use strict;
#use warnings;

# declaring some variables
#my ($dna_seq,$A,$C,$G,$T,$TT,$N);

# initializing variables
#$dna_seq  = "ATGCATTGGGGAACCCTGTGCGGATTCTTGTGGCTTTGGCCCTATCTTTTCTATGTCCAAGCTG".
          #  "TGCCCATCCAAAAAGTCCAAGATGACACCAAAACCCTCATCAAGACAATTGTCACCAGGATCAA";

#$TT = $A = $C = $G = $T = $N = 0;

#my @positions; 

# Looping throught the sequence
#my $seqlen = length($dna_seq);

#for (my $i = 0; $i < $seqlen; $i++) {
#    my $char;
#   $char = uc(substr($dna_seq,$i,1));
#    SWITCH: {
#		$char eq 'A' && ($A++, last SWITCH);
#		$char eq 'C' && ($C++, last SWITCH);
#		$char eq 'G' && ($G++, last SWITCH);
#		$char eq 'T' && ($T++, last SWITCH);
#		$N++; # default value when char not found in {A,C,G,T}
#	};
#};

#for (my $l = 0; $l < $seqlen - 1; $l++) {
#    my $dinucleotide = uc(substr($dna_seq, $l, 2));
#    if ($dinucleotide eq 'TT') {
#        push @positions, $l;
#        $TT++; 
#    };
#};

# Printing results
#print STDOUT "Total A = $A\n";
#print STDOUT "Total C = $C\n";
#print STDOUT "Total G = $G\n";
#print STDOUT "Total T = $T\n";
#print STDOUT "Total TT = $TT\n";
#print STDOUT "Total N = $N\n" if $N > 0;
#print STDOUT "Positions where TT was found: " . join(", ", @positions) . "\n";
##Exercise 3a

# Initializing an empty array to store the numbers
#my @numbers;

# Input to enter values
#print "Enter a list of numbers (separated by spaces): ";
#my $input = <STDIN>;
#chomp($input);

# Split the input into an array of numbers
#@numbers = split(/\s+/, $input);

# Sort the array in ascending order
#@numbers = sort { $a <=> $b } @numbers;

# Calculate the median
#my $count = scalar(@numbers);
#my $median;

#if ($count % 2 == 0) {
    # If there are an even number of elements, take the average of the two middle values
 #   my $middle1 = $count / 2 - 1;
  #  my $middle2 = $count / 2;
   # $median = ($numbers[$middle1] + $numbers[$middle2]) / 2;
#} else {
    # If there are an odd number of elements, the median is the middle value
 #   my $middle = int($count / 2);
  #  $median = $numbers[$middle];
#};

# Displaying the sorted list of numbers and the median
# print "Sorted Numbers: " . join(", ", @numbers) . "\n";
# print "Median: $median\n";

##Exercise 3b 

#Initializing the matrix
#my @matrix = ( [ 1,  2,  3 ], 
 #           [ 5,  7, 12 ],
  #          [ 10, 12, 13 ] );

# To obtain the dimensions of the original matrix
# my $rows = scalar @matrix;
#my $cols = scalar @{$matrix[0]};

# Initializing an empty array for the transposed matrix
#my @transposed;

# Initialize an empty array for the diagonal vector
#my @diagonal;

# Transpose the matrix and build the diagonal vector
#for my $i (0..$cols-1) {
 #   my @row;
  #  for my $j (0..$rows-1) {
   #     push @row, $matrix[$j][$i];
    #    if ($i == $j) {
     #       push @diagonal, $matrix[$j][$i];
      #  }; 
  #  }; 
  #  push @transposed, \@row;
# }; 

# Print the transposed matrix
# print "Transposed Matrix:\n";
# for my $i (0..$cols-1) {
  #  for my $j (0..$rows-1) {
   #     print $transposed[$i][$j] . " ";
  #  }; 
   # print "\n";
#}; 

# Print the diagonal vector
# print "Diagonal Vector:\n";
#for my $i (0..$cols-1) {
 #   print $diagonal[$i] . " ";
#}; 
#print "\n";

##Exercise3c 

# Initializing an empty array to store the integers
#my @integers;

# Input to enter values

#print "Enter a list of integers (separated by spaces): ";
#my $input = <STDIN>;
#chomp($input);

# Split the input into an array of numbers
#@integers = split(/\s+/, $input); 

#Calculating the means and inserting them into the integers array (new array)
#my @results;
#for my $i (0..$#integers-1) {
# my $mean = ($integers[$i] + $integers[$i+1]) / 2;
#  push @results, $integers[$i], $mean; 
#}; 

#To add the last element from the integers array

#push @results, $integers[-1];

#To print the resulting list with single spaces as separators

#print join(' ', @results) . "\n"; 


## Exercise 4a

#!/usr/bin/perl
use strict; 
use warnings; 

my %gene_feature;

open my $file, '<', 'feats.gff' or die "Could't open the file .gff"

while (my $line = <$file> ){
  chomp $line; 
}; 
