
#!/usr/bin/perl

use strict; 
use warnings; 
use Data::Dumper; ## to see the contents of our hash
use Benchmark;

# VARS (global vars for our script)


my %pairs =(); #all the dictionaries
my @timestamp = new Benchmark; #time points, array of times, 6 time points, the time point at every single step


#Arguments

scalar(@ARGV) == 1 ||  #array of arguments
    die("### ARGV error ### USAGE: $0 input_file.tbl\n");

print STDERR "# Input file is: $ARGV[0] \n";
my $inputfile = shift @ARGV; 
my $prefixfile = $inputfile; 
$prefixfile =~ s/\.[^\.]*$//o;


### MAIN PROGRAM

print STDERR "# Running $0 - - $ENV{USER} - - PID $$\n";


#STEP 1: Reading the pairs from a file

&read_pairs_from_file($inputfile, \%pairs);
push @timestamp, new Benchmark;
print STDERR "# STEP 1 took ", timestr(timediff($timestamp[$#timestamp], $timestamp[($#timestamp - 1)])),"\n";   ##in seconds, how many seconds have changed

#STEP 2: Processing the graph 



#STEP 3: Dump graph into dot format #to visualize the graph

&write_dot_file($prefixfile, \%pairs);
push @timestamp, new Benchmark;
print STDERR "# STEP 1 took ", timestr(timediff($timestamp[$#timestamp], $timestamp[($#timestamp - 1)])),"\n"; 


#FUNCTIONS

sub read_pairs_from_file() {
    my ($file, $pairs) = @_;  #array of arguments

    open(PAIRSFILE, $file) ||
        die("### ERROR ### cannot open file: $file\n");

    my $n = 0; 
    while (<PAIRSFILE>) {
        next if /^\s*$/o;

        chomp; 

        my @W = split /\s/,$_;  #regular expressions

        next unless scalar(@W) == 2; #matches or not matches this expression

        $pairs->{$W[0]}{$W[1]}++; #to access to new variable, jumping, encoding the edges of the graph

        $n++;

    }; #while pairsfile

    close(PAIRSFILE);

    print STDERR "# There were $n pairs of words... \n"; 
    print STDERR Data::Dumper->Dump([ $pairs ], [ qw (%PAIRS )]), "\n";
}; 


sub write_dot_file() {
    my ($prefixfile, $pairs) = @_;

    my $dotfile = $prefixfile . ".dot"; 

    open(DOTFILE, '> $dotfile') ||
        die("### ERROR ### cannot open dotfile $dotfile\n");

    print DOTFILE "digraph G {\n";

    foreach my $wordLEFT (keys %$pairs){
    
        foreach my $wordRIGHT (keys %{ $pairs -> {$wordLEFT}}){

            if($wordRIGHT =~/\.\.\.$/){
                print DOTFILE "\t\"$wordRIGHT\""
            }

        print DOTFILE "\t\"$wordLEFT\" -> \"$wordRIGHT\"\n"; 
        
        }; #foreach $wordRIGHT

    }; # foreach $word, equivalent as nodes, words are nodes

    print DOTFILE "}\n"; #closing the edigraph in dot file

    close(DOTFILE);

};  #write_dot_file