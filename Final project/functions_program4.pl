#!/usr/bin/perl

use strict;
use warnings;
use Getopt::Long;  # a module for processing command-line options


# Function to print CSV header in output.csv file
sub csv_header {
   print join(",", "Gene_ID", "Transcript_ID", "Start", "End", "Size_Variation"), "\n"; 
}; 

# Function to calculate the size variation 

sub size_variation_calcul {
    my ($longest, $shortest) = @_;

    return ($longest->{end} - $longest->{start}) - ($shortest->{end} - $shortest->{start}); 
};

# Function to process gene trasncripts and printing relevant information

sub filtering_gene_transcripts {
    my ($gene_id, $transcripts, $choice) = @_;

        foreach my $transcript_id (keys %{$transcripts}) {
        my @lengths = @{$transcripts->{$transcript_id}};

        # Sorting transcripts for each gene by their length, the difference between end and start positions is calculated through this array ('@sort_lengths')
        # Through this command-line the transcripts are ordered from the shortest to longest ones
        my @sort_lengths = sort { $a->{end} - $a->{start} <=> $b->{end} - $b->{start} } @lengths;

        # This command-line is used to choose the selected feature based on the choice (shortest/longest transcript), if choice string is equal to 'longest' then choice_transcript variable will be the last position of the array sort_lengths which is indexed by -1
        # If choice string is not equal to 'longest' then choice_transcript variable will be the first position of the array sort_lengths which is indexed by 0

        my $choice_transcript;
        if ($choice eq 'longest') {
            $choice_transcript = $sort_lengths[-1]; 
        } else {
            $choice_transcript = $sort_lengths[0];
        }

        # Independently of the choice selected, the longest and the shortest transcripts are needed to calculate the size variation, then this two variables have to be declared

        my $longest_transcript = $sort_lengths[-1];
        my $shortest_transcript = $sort_lengths[0];

        # Calculating the size variation between the longest transcript and the shortest transcript. The size variation calcul is in another specific function which uses longest_transcript and shortest_transcript variables as arguments. Within size_variation_calcul function, they are referenced to as 'longest' and 'shortest'.
        my $size_variation = size_variation_calcul($longest_transcript, $shortest_transcript);

        # Print information about the selected transcript for each gene
        print join(",", $gene_id, $transcript_id, $choice_transcript->{start}, $choice_transcript->{end}, $size_variation), "\n";
    }; 

}; 

# Longest/shortest transcript choise command-line
my $choice;

# Command-line choise longest/shortest (it must be used '--option longest/shortest' to get the desired output).
# If the option is not provided, a usage message is printed and then exits. 
GetOptions('option=s' => \$choice) or die "Usage: $0 --option [longest|shortest]\n";

unless ($choice && ($choice eq 'longest' || $choice eq 'shortest')) {
    die "Usage: $0 --option [longest|shortest]\n";
};

# Open the GFF file for reading. If the opening of the gff file is not successful, an error message is printed and then exits. 
open my $fh, '<', 'genes.gff' or die "ERROR: Cannot open genes.gff\n";


csv_header(); 

# Initializing a hash to store gene transcripts information
my %transcripts;

# Read the GFF file line by line and analyzing the file
while (<$fh>) {
    chomp;

    # Skipping lines starting with "#" (comments)
    next if /^#/;

    # Split each line into fields using '\t' as the delimiter
    my @fields = split /\t/, $_;

    # Extracting information from the fields such as sequence ID, gene ID, transcript ID, start and end positions of the transcripts
    # The 'genes.gff' includes 9 fields separated by tabs, they are assigned to the corresponding variables
    my ($seqid,     #Sequence ID (it identifies DNA/RNA/protein sequences)
        $source,    #It describes the database used to provide the features
        $type,      #Type of feature: gene, CDS,etc.
        $start,     #Starting position in the sequence
        $end,       #Ending position in the sequence
        $score,     #Numerical value
        $strand,    #It defines forward or reverse strand
        $phase,     #Only for CDS type, it indicates the starting position of reading frame 
        $attributes) = @fields[0..8]; #Attributes is a list of keys providing more information

    # Extract gene and transcript identifiers from attributes
    my ($gene_id) = $attributes =~ /Gene_id "([^;]+)"/;
    my ($transcript_id) = $attributes =~ /Transcript_id "([^;]+)"/;

    # Store information about transcripts, it consists to fill the transcript hash with gene transcripts information
    push @{$transcripts{$gene_id}{$transcript_id}}, {
        start => $start,
        end   => $end,
    };
}; 

# Closing file handle
close $fh;

# Process each gene and print information about the longest transcript
foreach my $gene_id (keys %transcripts) {
    filtering_gene_transcripts($gene_id, $transcripts{$gene_id}, $choice); 
}; 

# This script reads and processes genes.gff file, it extracts relevant information about gene transcripts sorting them by their length.
# It provides an output including details for the longest/shortest gene transcripts based on the user's command-line choice.

# To run the script.pl in the terminal, write the following command-line: perl program4.pl --option longest > output.csv (or 'shortest', depending on the desired output)