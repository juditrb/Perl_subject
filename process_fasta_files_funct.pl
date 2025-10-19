#!/usr/bin/perl
use strict;
use warnings;
use Data::Dumper;

#
# Process the input ARGUMENTS or return an error message
scalar @ARGV == 2 || do {
    my $errormsg =<<"EOMSG";
###
### ERROR ### USAGE:   $0 input_nucleotides.fa  output_file_prefix
###

#
# This program calculates all six translations from input nucleotide sequences
# and returns the most likely open reading frame for the frame and strand 
# that had the smaller number of stop codons in-frame. As it starts from forward
# strand and frame 0, it will always set the smallest strand (FWD/REV) and frame. 
#
EOMSG
    die($errormsg);
};

my ($input_file, $output_prefix) = @ARGV;

# Init main global vars
my %CODON_TABLE = (); 

my %SEQUENCES = ();

# Main program
&program_starts();

# We open input file in the main block to show how to pass a filehandle variable
# by reference as a function argument (see read_fasta_seqs).
# In this case we could have passed the filename variable to open inside the function.
if ($input_file =~ /\.gz/) {
    open(FASTAFILE, "gunzip -c $input_file |") || 
        die("###\n### ERROR ### CANNOT OPEN GZIPPED FASTA FILE: $input_file\n");
} else {
    open(FASTAFILE, $input_file) || 
        die("###\n### ERROR ### CANNOT OPEN FASTA FILE: $input_file\n");
};
print STDERR "### Reading data from $input_file\n";

&init_translation_table(\%CODON_TABLE);
&read_fasta_seqs(\*FASTAFILE, \%SEQUENCES);
&translate_frames(\%SEQUENCES, \%CODON_TABLE);
&print_protein_seqs(\%SEQUENCES, $output_prefix);

# uncomment the following line for debugging purposes:
# print STDERR Data::Dumper->Dump([ \%SEQUENCES ], [ qw( *SEQUENCES ) ]),"\n";

exit(0);

sub program_starts() {

    print STDERR "# Running $0 for $ENV{USER}\n";

} # program_start

#
# Loading Translation Hash
sub init_translation_table() {

    my $codon_table = shift;

    while (defined(my $line = <DATA>)) {

        next if $line =~ m/^\#/o;         # skipping comment lines starting with "#"
    
        my @F = split /\s+/o, $line;      # split fields for each line in $_ from DATA

        $codon_table->{ $F[0] } = $F[1];  # key == 1st field, value == 2nd field

    }; # while $line

} # init_translation_table

#
# Reading sequences in FASTA format from STDIN.
#
# This allows us to read data from redirections:
#    process_fasta.pl < file.fa;
#    zcat file.fa.gz | process_fasta.pl;
#
sub read_fasta_seqs() {

    my ($filehandle, $seqs_hash) = @_;

    my $id = undef;

    while (<$filehandle>) {

        chomp; # removing trailing "\n" from input line stored in $_
    
        if ($_ =~ /^>/) {
        
            # we split the current line
            # with a pattern matching 1 or more whitespaces
                # which breaks the line into a list of words 
            ($id, undef) = split /\s+/o, $_;
            
            # we remove the leading ">" char from sequence name
            substr($id, 0, 1, '');
            
            print STDERR "# READING -> $id\n";
            
            # initializing the dictionary to store the sequence data
            $seqs_hash->{$id} = {
                    "NUCLEOTIDE_SEQ" => '',
                    "BESTORF_AASEQ"  => '',
                    "NUCLEOTIDE_LEN" => 0
                    };
        
        } else { # if not a header line then $_ contains a sequence line
    
            $seqs_hash->{$id}{"NUCLEOTIDE_SEQ"} .= $_;
            $seqs_hash->{$id}{"NUCLEOTIDE_LEN"} += length($_);
            
        };

    }; # while read fasta

    close($filehandle);

} # read_fasta_seqs

# Translate Sequences
sub translate_frames() {

    my ($seqs_hash, $codon_table) = @_;

    my @ids = keys %$seqs_hash;
    my $nseq = scalar @ids;
    print STDERR "### Translating $nseq sequences\n";

    foreach my $seqid (@ids) {

        print STDERR "# TRANSLATING -> $seqid ";
        
        my $seq = $seqs_hash->{$seqid}{"NUCLEOTIDE_SEQ"};

        # Trying to capture the frame/strand having less stop codons after translation
        my $minframe    = undef;
        my $minframestr = undef;
        
        foreach my $strand (qw( F R )) {

            # get the reverse and complementary sequence for the 'R'everse strand
            if ($strand eq 'R') {
                $seq =~ tr/ACGTacgt/TGCAtgca/; # get complementary sequence  
                $seq = reverse $seq;           # reverse that complementary sequence  
            };
            
            foreach my $frame ((0, 1, 2)) {

                print STDERR "... ${frame}${strand}";
                
                # we add a counter for the number of stop codons found on each frame and strand
                $seqs_hash->{$seqid}{"FRAME${frame}${strand}_NSTOPS"} = 0;

                for (my $i = $frame;     # initialization
                     $i < length($seq);  # condition
                     $i += 3) {          # increment

                    # Reading 3 nucleotides from sequence stored in the second level dictionary.
                    # We use uc function to ensure that codons can be found
                    # in that dictionary as keys are strings and those are case sensitive.
                    my $codon = uc(substr($seq,$i,3));
                    
                    if (defined($codon_table->{$codon})) { # only adds the corresponding
                                                           # amino acid if the codon key
                                                           # is defined in %CODON_TABLE
                        $seqs_hash->{$seqid}{"FRAME${frame}${strand}_AASEQ"} .= $codon_table->{$codon};
                        
                        $seqs_hash->{$seqid}{"FRAME${frame}${strand}_NSTOPS"}++ if $codon_table->{$codon} eq '*';
                            
                    } else {                               # appends a default null value otherwise
                                                           # (i.e. the ambiguity symbol "X")
                        $seqs_hash->{$seqid}{"FRAME${frame}${strand}_AASEQ"} .= 'X';
                    };
                    
                }; # for every codon substring

                if (defined($minframe)) {
                    if ($minframe > $seqs_hash->{$seqid}{"FRAME${frame}${strand}_NSTOPS"}) {
                        $minframestr = "${frame}${strand}";
                        $minframe = $seqs_hash->{$seqid}{"FRAME${frame}${strand}_NSTOPS"};
                    };
                } else {
                    $minframestr = "${frame}${strand}";
                    $minframe = $seqs_hash->{$seqid}{"FRAME${frame}${strand}_NSTOPS"};
                };
                
            }; # for every frame

        }; # for every strand
            
        $seqs_hash->{$seqid}{"FRAMEOK_NSTOPS"} = $minframe;
        $seqs_hash->{$seqid}{"FRAMEOK_STRAND"} = $minframestr;
        $seqs_hash->{$seqid}{"BESTORF_AASEQ"}  = $seqs_hash->{$seqid}{"FRAME${minframestr}_AASEQ"};

        print STDERR "... DONE\n";
            
    }; # foreach SEQUENCE

} # translate_frames

sub print_protein_seqs() {

    my ($seqs_hash, $output_prefix) = @_;
    
    # Print output to lengths tabular file and protein translation fasta file
    open(LENGTHSFILE,      "> $output_prefix.rnalengths.tbl")  || 
        die("###\n### ERROR ### CANNOT WRITE INTO LENGTHS TABLE FILE: $output_prefix.rnalengths.tbl\n");
    open(TRANSLATIONSFILE, "> $output_prefix.translations.tbl")  || 
        die("###\n### ERROR ### CANNOT WRITE INTO TRANSLATIONS TABLE FILE: $output_prefix.translations.tbl\n");
    open(PROTFASTAFILE,    "> $output_prefix.bestorftranslations.fa") || 
        die("###\n### ERROR ### CANNOT WRITE INTO TRANSLATIONS FASTA FILE: $output_prefix.bestorftranslations.fa\n");
    
    my @ids = keys %$seqs_hash;
    # we cannot reuse same ids array in a foreach loop
    # as this is a local variable here, as well as in the previous function
    
    foreach my $seqid (@ids) {
        
        print STDERR "# WRITING -> $seqid\n";
        
        my $prot = $seqs_hash->{$seqid}{"BESTORF_AASEQ"};
        my $plen = length($prot);

        # saving nucleotide length together with selected frame/strand and putative ORF length
        print LENGTHSFILE   join("\t",
                                 $seqid,
                                 $seqs_hash->{$seqid}{"NUCLEOTIDE_LEN"}."bp",
                                 $seqs_hash->{$seqid}{"FRAMEOK_STRAND"},
                                 $seqs_hash->{$seqid}{"FRAMEOK_NSTOPS"},
                                 $plen."aa"), "\n";

        # saving all translations
        foreach my $str (qw( 0F 1F 2F 0R 1R 2R )) { # loop through all strands and frames
            print TRANSLATIONSFILE   join("\t",
                                          $seqid,
                                          $str,
                                          $seqs_hash->{$seqid}{"FRAME${str}_NSTOPS"},
                                          $seqs_hash->{$seqid}{"FRAME${str}_AASEQ"}), "\n";
        };

        # sacing the best ORF (translation with less stop codons in-frame)
        printf PROTFASTAFILE ">%s_%s %sstops %saa\n",
                             $seqid,
                             $seqs_hash->{$seqid}{"FRAMEOK_STRAND"},
                             $seqs_hash->{$seqid}{"FRAMEOK_NSTOPS"},
                             $plen;
        for (my $p = 0; $p < $plen; $p+=100) {
            print PROTFASTAFILE substr($prot, $p, 100), "\n";
        };
        
    }; # foreach SEQUENCE
    
    close(LENGTHSFILE);
    close(TRANSLATIONSFILE);
    close(PROTFASTAFILE);

} # print_protein_seqs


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
