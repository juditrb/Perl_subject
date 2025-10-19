#!/usr/bin/perl
use strict;
use warnings;

## webside https://genome.ucsc.edu/ to download mrna fasta files

my $dna_seq = '';

# Loading Translation Hash
my %CODON_TABLE = (); 

while (<DATA>) {

    next if $_ =~ m/^\#/o;       # skipping comment lines starting with "#"

    my @F = split /\s+/o, $_;    # split fields for each line in $_ from DATA

    $CODON_TABLE{ $F[0] } = $F[1]; # key == 1st field, value == 2nd field

};


#reading sequences in FASTA format from STDIN

my %SEQUENCES =();
my $id = undef; 

while (<STDIN>) {
    chomp;
    if ($_ =~/^>/){
        ($id, undef) = split /\s+/o, $_;
        substr($id, 0, 1, '');
        print STDERR "# -> $id\n"; 
        $SEQUENCES{$id} ={
            "NUCLEOTIDE_SEQ" => '',
            "AMINOACID_SEQ" => '',
            "NUCLEOTIDE_LEN" => 0
            };

    } else {

        $SEQUENCES{$id}{"NUCLEOTIDE_SEQ"} .= $_;
        $SEQUENCES{$id}{"NUCLEOTIDE_LEN"} += length($_);




    };

};

print STDERR Data::Dumper -> Dump ([\SEQUENCES], qw)

exit(0);

# Translate Sequence
my $protein_seq = '';

for (my $i = 0;              # initialization
     $i < length($dna_seq);  # condition
     $i += 3) {              # increment

    my $codon = substr($dna_seq,$i,3); # reading 3 nucleotides from $dna_seq

    if (defined($CODON_TABLE{$codon})) {      # only adds the corresponding
        $protein_seq .= $CODON_TABLE{$codon}; # amino acid if the codon key
    } else {                                  # is defined in %CODON_TABLE,
        $protein_seq .= 'X';                  # appends a default null value
    };                                        # (i.e. X) otherwise

};

# Print Results

print STDOUT "DNA_seq: $dna_seq\n",  # pretty-printing dna sequence
             ("=" x 25),             # and the translated protein sequence
             "\nPROT_seq: $protein_seq\n";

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