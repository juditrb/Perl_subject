#!/usr/bin/perl
use strict;
use warnings;
use Data::Dumper;

   #
# Process the input ARGUMENTS or return an error message
scalar @ARGV == 2 || do {
    die("###\n".
        "### ERROR ### USAGE:   $0 input_nucleotides.fa  output_file_prefix\n".
        "###\n");
};

my ($input_file, $output_prefix) = @ARGV;

#
# Loading Translation Hash
my %CODON_TABLE = (); 

while (<DATA>) {

    next if $_ =~ m/^\#/o;       # skipping comment lines starting with "#"

    my @F = split /\s+/o, $_;    # split fields for each line in $_ from DATA

    $CODON_TABLE{ $F[0] } = $F[1]; # key == 1st field, value == 2nd field

};

#
# Reading sequences in FASTA format from STDIN.
#
# This allows us to read data from redirections:
#    process_fasta.pl < file.fa;
#    zcat file.fa.gz | process_fasta.pl;
#
my %SEQUENCES = ();
my $id = undef;

if ($input_file =~ /\.gz/) {
    open(FASTAFILE, "gunzip -c $input_file |") || 
        die("###\n### ERROR ### CANNOT OPEN GZIPPED FASTA FILE: $input_file\n");
} else {
    open(FASTAFILE, $input_file) || 
        die("###\n### ERROR ### CANNOT OPEN FASTA FILE: $input_file\n");
};
print STDERR "### Reading data from $input_file\n";

while (<FASTAFILE>) {

    chomp; # removing trailing "\n" from input line stored in $_
    
    if ($_ =~ /^>/) {
        
        # we split the current line
        # with a pattern matching 1 or more whitespaces
        # which breaks the line into a list of words 
        ($id, undef) = split /\s+/o, $_;
        
        # we remove the leading ">" char from sequence name
        substr($id, 0, 1, '');
        print STDERR "# -> $id\n";
        
        # initializing the dictionary to store the sequence data
        $SEQUENCES{$id} = {
            "NUCLEOTIDE_SEQ" => '',
            "AMINOACID_SEQ"  => '',
            "NUCLEOTIDE_LEN" => 0
            };
        
    } else { # if not a header line then $_ contains a sequence line
    
        $SEQUENCES{$id}{"NUCLEOTIDE_SEQ"} .= $_;
        $SEQUENCES{$id}{"NUCLEOTIDE_LEN"} += length($_);
        
    };

};

close(FASTAFILE);

# print STDERR Data::Dumper->Dump([ \%SEQUENCES ], [ qw( *SEQUENCES ) ]),"\n";

# exit(0);


# Translate Sequences
my @ids = keys %SEQUENCES;
my $nseq = scalar @ids;
print STDERR "### Translating $nseq sequences\n";

foreach my $seqid (@ids) {

    print STDERR "# -> $seqid\n";

    for (my $i = 0;                                         # initialization
        $i < length($SEQUENCES{$seqid}{"NUCLEOTIDE_SEQ"});  # condition
        $i += 3) {                                          # increment

        # Reading 3 nucleotides from sequence stored in the second level dictionary.
        # We use uc function to ensure that codons can be found
        # in that dictionary as keys are strings and those are case sensitive.
        my $codon = uc(substr($SEQUENCES{$seqid}{"NUCLEOTIDE_SEQ"},$i,3));

        if (defined($CODON_TABLE{$codon})) { # only adds the corresponding
                                             # amino acid if the codon key
                                             # is defined in %CODON_TABLE
            $SEQUENCES{$seqid}{"AMINOACID_SEQ"} .= $CODON_TABLE{$codon};
        } else {                             # appends a default null value otherwise
                                             # (i.e. the ambiguity symbol "X")
            $SEQUENCES{$seqid}{"AMINOACID_SEQ"} .= 'X';
        };
        
    }; # for every codon substring

}; # foreach SEQUENCE

# print STDERR Data::Dumper->Dump([ \%SEQUENCES ], [ qw( *SEQUENCES ) ]),"\n";


# Print output to lengths tabular file and protein translation fasta file
open(TABULARFILE,   "> $output_prefix.rnalengths.tbl")  || 
    die("###\n### ERROR ### CANNOT WRITE INTO GENE LENGTHS TABLE FILE: $output_prefix.rnalengths.tbl\n");
open(PROTFASTAFILE, "> $output_prefix.translations.fa") || 
    die("###\n### ERROR ### CANNOT WRITE INTO TRANSLATIONS FASTA FILE: $output_prefix.translations.fa\n");

# we reuse same ids array in a foreach loop as in the previous program step
foreach my $seqid (@ids) {

    print STDERR "# -> $seqid\n";

    print TABULARFILE   $seqid, "\t", $SEQUENCES{$seqid}{"NUCLEOTIDE_LEN"}, "\n";
    
    print PROTFASTAFILE ">$seqid\n", $SEQUENCES{$seqid}{"AMINOACID_SEQ"}, "\n";

}; # foreach SEQUENCE

close(TABULARFILE);
close(PROTFASTAFILE);

exit(0);

__END__
# Standard Codon Table
TTT F
TTC F
TTA L
TTG L
CTT L
CTC L
CTA L
CTG L
ATT I
ATC I
ATA I
ATG M
GTT V
GTC V
GTA V
GTG V
TCT S
TCC S
TCA S
TCG S
CCT P
CCC P
CCA P
CCG P
ACT T
ACC T
ACA T
ACG T
GCT A
GCC A
GCA A
GCG A
TAT Y
TAC Y
TAA *
TAG *
CAT H
CAC H
CAA Q
CAG Q
AAT N
AAC N
AAA K
AAG K
GAT D
GAC D
GAA E
GAG E
TGT C
TGC C
TGA *
TGG W
CGT R
CGC R
CGA R
CGG R
AGT S
AGC S
AGA R
AGG R
GGT G
GGC G
GGA G
GGG G 
}

