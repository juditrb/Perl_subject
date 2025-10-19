#!/usr/bin/perl
use strict;
use warnings;
use Getopt::Long;  # a module for processing command-line options
#use Data::Dumper; 

# choice function is used to create a command-line option for the user in order to printing the output results about the longest or the shortest transcript (depending on the selected option)
sub choice_function {
    # Longest/shortest transcript command-line option
    my $choice;
    # Command-line choise longest/shortest (it must be used '--option longest/shortest' to get the desired output).
    # If the option is not provided, a usage message is printed and then exits.
    GetOptions('option=s' => \$choice) or die "Usage: $0 --option [longest|shortest]\n";
    unless ($choice && ($choice eq 'longest' || $choice eq 'shortest')) {
        die "Usage: $0 --option [longest|shortest]\n";
    }
    return $choice;
}


# Open the GFF file for reading. If the opening of the genes.gff file is not successful, an error message is printed and then exits. 
open my $fh, '<', 'genes.gff' or die "ERROR: Cannot open genes.gff file\n";


# The function procedure_transcript is used to obtain specific information of the transcripts and it is returned as a hash reference with two keys, 'start' and 'end' positions of the transcript
sub procedure_transcript {
    my ($gene_id, $transcript_id, $start, $end) = @_;
    return {
        start => $start,
        end   => $end
    };
}

# Independently of the choice selected, the longest and shortest transcripts for each gene have to be obtained to calculate the size variation
# Transcript_info function is used to obtain information about the longest/the shortest transcripts for each gene according to the transcript lengths calculated
sub transcript_info {
    # There are two spepific variables to store information about the longest and the shortest transcripts per gene
    # The third variable called transcript is storing the information of the current processed transcript 
    my ($longest_transcript_info, $shortest_transcript_info, $transcript) = @_;
    # The transcript length is calculated using the following command-line
    my $transcript_length = $transcript->{end} - $transcript->{start};

    # In the following commmand lines, the current transcript length is compared with the length of the previous transcript stored in $longest_transcript_info
    # If the current transcript length is longer than the length of the previous one stored, then the $longest_transcript_info variable is updated with the current transcript information
    # This following loop is used to update the longest transcript information
    if (!defined $longest_transcript_info || $transcript_length > $longest_transcript_info->{length}) {
        $longest_transcript_info = {
            length => $transcript_length,
            id => $transcript,
            start => $transcript->{start},
            end => $transcript->{end}
        };
    }
    # If $shortest_transcript_info is not defined or (||) the current transcript length is shorter than the length of the previous one stored, then the $shortest_transcript_info variable is updated with the current transcript information
    # This following loop is used to update the shortest transcript information
    if (!defined $shortest_transcript_info || $transcript_length < $shortest_transcript_info->{length}) {
        $shortest_transcript_info = {
            length => $transcript_length,
            id => $transcript,
            start => $transcript->{start},
            end => $transcript->{end}
        };
    }
    # Once, the shortest and the longest transcript is obtained, the information is returned through this two variables
    return ($longest_transcript_info, $shortest_transcript_info);
}

# Main script
# The choice variables depends on the choice_function 
my $choice = choice_function();

# This line code prints a header line to the output.csv file obtained 
print join(",", "Gene_ID", "Transcript_ID", "Start", "End", "Size_Variation"), "\n";

# Initializing a hash to store gene transcripts information (it contains gene ids as keys, each gene id is related to another hash)
my %transcripts;
# Reading the GFF file line by line and analyzing the file
while (<$fh>) {
     #chomp function is used to get the permissions to open and to read a file
    chomp;
    # Lines starting with "#" (comments) are skipped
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
    # The following command line is used to verify that gene_id/transcript_id are extracted from each line, if this information is not found, it is printed a warning message
    unless ($gene_id && $transcript_id) {
        warn "WARNING MESSAGE: Gene_id/transcript_id not found in line: $_\n"; 
        next; 
    }
    # Storing information about transcripts, it consists to fill the transcript hash with gene transcripts information
    push @{$transcripts{$gene_id}{$transcript_id}}, procedure_transcript($gene_id, $transcript_id, $start, $end);
}
# This command line is closing filehandle opened previously for reading
close $fh;

# A foreach loop iterates over the data of the transcripts hash, it is used to process each gene and print information about the longest/shortest transcript
# @lengths array contains the list of start and end positions of the transcript
foreach my $gene_id (keys %transcripts) {

    # The longest/shortest transcripts information of each gene
    my ($longest_transcript_info, $shortest_transcript_info);

    # Iterating over each transcript of the current gene to get at the end the shortest/longest transcripts
    foreach my $transcript_id (keys %{$transcripts{$gene_id}}) {
        # The length of the current transcript is calculated between the end and start positions
        my @lengths = @{$transcripts{$gene_id}{$transcript_id}};

        foreach my $transcript (@lengths) {
            ($longest_transcript_info, $shortest_transcript_info) = transcript_info($longest_transcript_info, $shortest_transcript_info, $transcript);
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