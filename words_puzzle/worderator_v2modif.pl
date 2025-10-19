#!/usr/bin/perl
#
# USAGE: worderator.pl inputfile.tbl
#
use strict;
use warnings;
use Data::Dumper;
use Benchmark;
use Getopt::Std;

#
## VARS

my $USAGE = <<'EOF';
USAGE:

    worderator.pl [options] inputfile.tbl

DESCRIPTION:

    Loads pairs of words in order to reconstruct sentences,
    based on a graph.

OPTIONS:

  -v
    Be verbose, send run messages to STDERR.
  -d
    Set debug flag.
  -h
    Print this help message...

BLAH, BLAH, BLAH...
EOF

# Checking for command-line switches, using the unix-like one-letter code "-h".
# Getop::Std now requires "our" instead of "my"
# to declare the variables that will be linked to command-line switches.
our ($opt_v, $opt_h, $opt_d) = (0,0,0); 
getopts("vhd");
   # set the values for $opt_v, $opt_h, $opt_d
$opt_h &&
    die($USAGE);

# "global" vars for the script
my %pairs = ();
my %sriap = ();
my @timestamp = new Benchmark; # storing an array of timestamps
                               # to calculate execution times at each step

# start program by reading and checking
# arguments provided by user at command-line
scalar(@ARGV) == 1 ||
     die("### ARGV ERROR ### USAGE: $0 input_file.tbl\n");

print STDERR "# Input file is: $ARGV[0] \n";

# processing arguments
my $inputfile = shift @ARGV;
my $prefixfile = $inputfile;
$prefixfile =~ s/\.[^\.]*$//o;

print STDERR "# Output files prefix is: $prefixfile\n";

#
## MAIN PROGRAM
#

print STDERR "# Running $0 -- $ENV{USER} -- PID $$\n";

#
# STEP 1.- Reading the pairs from a file
#  (emulating a graph data structure with a hash of hashes)
#

&read_pairs_from_file($inputfile, \%pairs, \%sriap);
&show_exec_time("STEP 1", \@timestamp, 0);
# push @timestamp, new Benchmark;
# print STDERR "# STEP 1 took ", timestr(timediff($timestamp[$#timestamp],
#                                                 $timestamp[($#timestamp - 1)])), "\n";

#
# STEP 2.- Processing the graph
#  (finding topmost parent nodes and bottomest child)

#
# 2.1.- code to find topmost parent

my @topmostparents = ();
&find_topmost_parents(\%sriap, \@topmostparents);

#
# 2.2.- retrieve longest path starting from topmost parents

#
# 2.3.- EXERCISE: write code to find bottomest child... 

#
# 2.4.- EXERCISE: write code to find longest path starting from bottomest child... ##doing this exercise with an array

### .............................................

#
# STEP 3.- Dump graph into dot format
#  (visualizing the graph structure)
#
# saving word pairs relations as a graph
# we will use the DOT language notation
# as defined by the GraphViz project:
#    https://graphviz.org/documentation/
#

&write_dot_file($prefixfile, \%pairs);
&show_exec_time("STEP 3", \@timestamp, 0);
# push @timestamp, new Benchmark;
# print STDERR "# STEP 3 took ", timestr(timediff($timestamp[$#timestamp],
#                                                 $timestamp[($#timestamp - 1)])), "\n";

#
# Now, we are going to run the command-line program
# from the GraphViz distribution to convert
# the dot file in a graphical representation
# of the pairs of words graph as a PNG image.
#
# If you do not have graphviz installed
# you can run this on Linux:
#
#    sudo apt-get install graphviz
#
# Or the following on a MacOS with brew:
#
#    brew install graphviz
# 
# Further details to install from source
# or other into systems can be found at:
#    https://graphviz.org/download/
#
# On the command-line one should run something like this:
#
#   dot -v -Tpng pairs_of_words_short.dot \
#              > pairs_of_words_short.png
#
# In Perl we can run other programs with system function...
&run_dot_command($prefixfile);
&show_exec_time("DOT GRAPH COMPILATION", \@timestamp, 0);

#
## End Of MAIN 
#    just say goodbye
&show_exec_time($0, \@timestamp, 1);

exit(0);

# FUNCTIONS
sub show_exec_time() {
    my ($text, $timestamp, $flag, $stidx, $etidx);
    ($text, $timestamp, $flag) = @_;
    push @{ $timestamp }, new Benchmark;
    $stidx = $#{ $timestamp };
    $etidx = $flag ? 0 : $stidx - 1;
    print STDERR "# $text took ",
                 timestr(
                     timediff($timestamp->[$stidx],
                              $timestamp->[$etidx])
                 ), "\n";
} # show_exec_time

sub read_pairs_from_file() {
    my ($file, $pairs, $sriap) = @_;
    
    open(PAIRSFILE, $file) ||
        die("### ERROR ### CANNOT OPEN FILE: $file\n");
        
    my $n = 0;
    while (<PAIRSFILE>) {
    
        next if /^\s*$/o;        # skipping empty lines
        
        chomp;                   # 'enough power\n' -> 'enough power'
        
        my @W = split /\s/, $_;  # 'enough power'   -> ( 'enough', 'power' )
    
        next unless scalar(@W) == 2;
        
        $pairs->{ $W[0] }{ $W[1] }++; # storing parent to child relationship
        $sriap->{ $W[1] }{ $W[0] }++; # storing child to parent relatioship
                # here we are encoding the edges of the graph
    
        $n++;
    
    }; # while PAIRSFILE
    
    close(PAIRSFILE);
    
    print STDERR "# $n pairs of words were read...\n";
    print STDERR Data::Dumper->Dump([ $pairs ], [ qw ( %PAIRS ) ]), "\n";
    
} # read_pairs_from_file

sub find_topmost_parents() {
    my ($graph, $topary) = @_;
    
    foreach my $child (keys %$graph) {
    
        &traverse_graph(0, $child, $graph, $topary, {});
    
    };
    
    print STDOUT "# LIST OF TOPMOST PARENTS\n", join(" ", @$topary),"\n";
    
} # find_topmost_parents

sub traverse_graph() {
    my ($level, $child, $graph, $topary, $visited) = @_;
     
    exists($graph->{$child}) || do {
     
        push @{ $topary }, $child;
        return;
     
    };
     
    # hamiltonian traversal -> visiting nodes only once
    exists($visited->{$child}) && do {

        return;
         
    };
    $visited->{$child} = 1;
     
    foreach my $parent (keys %{ $graph->{$child} }) {

        print STDERR "P+ $level : $child -> $parent\n";
        &traverse_graph($level++, $parent, $graph, $topary, $visited);

    };     
     
} # traverse_graph

sub write_dot_file() {
    my ($prefixfile, $pairs) = @_;
    
    my $dotfile = $prefixfile . ".dot";
    
    open(DOTFILE, "> $dotfile") ||
        die("### ERROR ### CANNOT OPEN DOTFILE $dotfile\n");
    
    print DOTFILE "digraph G {\n".
                  "\tnode [ style=filled fillcolor=\"white\" ];";

    foreach my $wordLEFT (keys %$pairs) { # words are nodes
    
        if ($wordLEFT =~ /\.\.\.$/) {
            print DOTFILE "\t\"$wordLEFT\" [fillcolor=\"goldenrod\"];\n";
        };
        if ($wordLEFT =~ /^\.\.\./) {
            print DOTFILE "\t\"$wordLEFT\" [fillcolor=\"limegreen\"];\n";
        };

        foreach my $wordRIGHT (keys %{ $pairs->{$wordLEFT} }) {

            if ($wordRIGHT =~ /\.\.\.$/) {
                print DOTFILE "\t\"$wordRIGHT\" [fillcolor=\"goldenrod\"];\n";
            };
            if ($wordRIGHT =~ /^\.\.\./) {
                print DOTFILE "\t\"$wordRIGHT\" [fillcolor=\"limegreen\"];\n";
            };

            print DOTFILE "\t\"$wordLEFT\" -> \"$wordRIGHT\"\n";

         }; # foreach $wordRIGHT
    
    }; # foreach $word
    
    print DOTFILE "}\n";  # closing the digraph in dot file  
        
    close(DOTFILE);
    
} # write_dot_file

sub run_dot_command() {
    my $fileprefix = shift;
    my $dotfile = $prefixfile . ".dot";
    my $pngfile = $prefixfile . ".png";

    system("dot -v -Tpng $dotfile > $pngfile");
    print STDERR "## DOT command has finished\n";
    
} # run_dot_command

### END OF PROGRAM ###


## run ./worderator_v2.pl pairs_of_words_shuffled.tbl
## run: iina pairs_of_words_shuffled.png (to see the graph output)
## doing the same for k-mers program, using array, follow a path




