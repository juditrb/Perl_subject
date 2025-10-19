#!/usr/bin/perl

use strict;
use warnings;
use Getopt::Long;  # a module for processing command-line options
#use Data::Dumper; 

# Longest/shortest transcript command-line option
my $choice;

# Command-line choise longest/shortest (it must be used '--option longest/shortest' to get the desired output).
# If the option is not provided, a usage message is printed and then exits.

GetOptions('option=s' => \$choice) or die "Usage: $0 --option [longest|shortest]\n";

# To verify that the user is providing a valid option, it is required the next command 
unless ($choice && ($choice eq 'longest' || $choice eq 'shortest')) {
    die "Usage: $0 --option [longest|shortest]\n";
}

# Open the GFF file for reading. If the opening of the genes.gff file is not successful, an error message is printed and then exits. 
open my $fh, '<', 'genes.gff' or die "ERROR: Cannot open genes.gff file\n";

# This line code prints a header line to the output.csv file obtained 
print join(",", "Gene_ID", "Transcript_ID", "Start", "End", "Size_Variation"), "\n";

# Initializing a hash to store gene transcripts information (it contains gene ids as keys, each gene id is related to another hash)
my %transcripts;

# Reading the GFF file line by line and analyzing the file
while (<$fh>) {
    #chomp function is used to get the permissions to open and to read a file
    chomp;

    # Lines starting with "#" (comments) are skipped. 
    next if $_ =~ m/^\#/o;

    # Each line is splitted into fields using '\t' as the delimiter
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

    # Extract gene and transcript identifiers from attributes. In both lines regular expressions are being used to match the string of gene_id and the one of transcript_id (a specific pattern that doesn't contain semicolon)
    # + symbol means that it is one or more characters (name of gene/transcript id), which are enclosed in commas " " 
    my ($gene_id) = $attributes =~ /Gene_id "([^;]+)"/;
    my ($transcript_id) = $attributes =~ /Transcript_id "([^;]+)"/;

    # The following command line is used to verify that gene_id/transcript_id are extracted from each line
    unless ($gene_id && $transcript_id) {
        warn "WARNING MESSAGE: Gene_id/transcript_id not found in line: $_\n"; 
        next; 
    }

    # Store information about transcripts, it consists to fill the transcript hash with gene transcripts information
    # An array is used to relate the specific gene with a transcript id
    # This new hash reference has two keys, start and end, which are associated with $start and $end values of the variables provided by genes.gff file
    push @{$transcripts{$gene_id}{$transcript_id}}, {
        start => $start,
        end   => $end,
    };
}

# This command line is closing filehandle opened previously for reading. 
close $fh;

# A foreach loop iterates over the data of the transcripts hash (two levels: gene ids and transcript ids), it is used to process each gene and print information about the longest/shortest transcript
# @lengths array contains the list of start and end positions of the transcript

foreach my $gene_id (keys %transcripts) {

    # The longest/shortest transcripts information of each gene

    my ($longest_transcript_info, $shortest_transcript_info);

    # Iterating over each transcript of the current gene to get at the end the shortest/longest transcripts

    foreach my $transcript_id (keys %{$transcripts{$gene_id}}) {

        # The length of the current transcript is calculated between the end and start positions
        my @lengths = @{$transcripts{$gene_id}{$transcript_id}};

        # Printing information about gene, transcript and index along with start and end positions of each transcript (Data::Dumper is used to understand the organization of hash of hashes
        #print STDERR ">> $gene_id : $transcript_id :";
        #    foreach my $length (@lengths) {
        #print STDERR " ($length->{start}-$length->{end})";
        #}
        #print STDERR "\n";

        # Independently of the choice selected, the longest and shortest transcripts for each gene have to be obtained to calculate the size variation
        # This 'foreach' function is used to find the longest transcript according to the lengths already stored
        foreach my $transcript (@lengths) {
            # The transcript length is calculated using the following command-line
            my $transcript_length = $transcript->{end} - $transcript->{start};
            
            # In the following commmand lines, the current transcript length is compared with the length of the previous transcript stored in $longest_transcript_info
            # If the current transcript length is longer than the length of the previous one stored, then the $longest_transcript_info variable is updated with the current transcript information
            # This following loop is used to update the longest transcript information
            if (!defined $longest_transcript_info || $transcript_length > $longest_transcript_info->{length}) {
                $longest_transcript_info = { 
                    length => $transcript_length, 
                    id => $transcript_id, 
                    start => $transcript->{start}, 
                    end => $transcript->{end} 
                };
            }
            # If $shortest_transcript_info is not defined or (||) the current transcript length is shorter than the length of the previous one stored, then the $shortest_transcript_info variable is updated with the current transcript information
            # This following loop is used to update the shortest transcript information
            if (!defined $shortest_transcript_info || $transcript_length < $shortest_transcript_info->{length}) {
                $shortest_transcript_info = { 
                    length => $transcript_length, 
                    id => $transcript_id, 
                    start => $transcript->{start}, 
                    end => $transcript->{end} 
                };
            }
        }
    }
    # Once the information of the shortest and the longest transcript is obtained, the size variation is calculated for each gene, outside the loop of the iteration of each transcript
    # Calculating the size variation between the longest transcript and the shortest transcript for each gene
    my $size_variation = $longest_transcript_info->{length} - $shortest_transcript_info->{length};
        
    # This command-line is used to choose the selected feature based on the choice (shortest/longest transcript), if choice string is equal to 'longest' then choice_transcript variable will be the last position of the array sort_lengths which is indexed by the last index of lengths array
    # If choice string is not equal to 'longest' then choice_transcript variable will be the content of longest_transcript_information variable and vice versa
    my $choice_transcript;
    if ($choice eq 'longest') {
        $choice_transcript = $longest_transcript_info; 
    } else {
        $choice_transcript = $shortest_transcript_info;
    }

    # Printing information about the selected transcript (the longest or the shortest depending on the choise the user decides) for each gene
    print join(",", $gene_id, $choice_transcript->{id}, $choice_transcript->{start}, $choice_transcript->{end}, $size_variation), "\n";
}


# This script reads and processes genes.gff file, it extracts relevant information about gene transcripts.
# It provides an output including details for the longest/shortest gene transcripts based on the user's command-line choice.
# It is also calculating the size variation of the longest and the shortest transcript for each gene. 
# To run the script.pl in the terminal, write the following command-line: perl program.pl --option longest > output.csv (or 'shortest', depending on the desired output)