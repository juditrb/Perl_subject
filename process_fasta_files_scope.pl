#!/usr/bin/perl
use strict;
use warnings;
use Data::Dumper;

# Variables globales
my %CODON_TABLE = ();
my %SEQUENCES = ();

sub load_codon_table {
    while (<DATA>) {
        next if /^\#/; 
        my @F = split;
        $CODON_TABLE{ $F[0] } = $F[1];
    }
}

sub process_fasta {
    my ($input_file, $output_prefix) = @_;

    my $id = undef;

    if ($input_file =~ /\.gz/) {
        open(FASTAFILE, "gunzip -c $input_file |") || die("ERROR: Cannot open gzipped FASTA file: $input_file\n");
    } else {
        open(FASTAFILE, $input_file) || die("ERROR: Cannot open FASTA file: $input_file\n");
    }

    print STDERR "Reading data from $input_file\n";

    while (<FASTAFILE>) {
        chomp;
        if (/^>/) {
            ($id, undef) = split /\s+/, $_;
            substr($id, 0, 1, '');
            print STDERR "Processing sequence: $id\n";
            $SEQUENCES{$id} = {
                "NUCLEOTIDE_SEQ" => '',
                "AMINOACID_SEQ"  => '',
                "NUCLEOTIDE_LEN" => 0
            };
        } else {
            $SEQUENCES{$id}{"NUCLEOTIDE_SEQ"} .= $_;
            $SEQUENCES{$id}{"NUCLEOTIDE_LEN"} += length($_);
        }
    }

    close(FASTAFILE);
}

sub translate_sequences {
    my @ids = keys %SEQUENCES;
    print STDERR "Translating " . scalar(@ids) . " sequences\n";

    foreach my $seqid (@ids) {
        for (my $i = 0; $i < length($SEQUENCES{$seqid}{"NUCLEOTIDE_SEQ"}); $i += 3) {
            my $codon = uc(substr($SEQUENCES{$seqid}{"NUCLEOTIDE_SEQ"}, $i, 3));
            if (defined($CODON_TABLE{$codon})) {
                $SEQUENCES{$seqid}{"AMINOACID_SEQ"} .= $CODON_TABLE{$codon};
            } else {
                $SEQUENCES{$seqid}{"AMINOACID_SEQ"} .= 'X';
            }
        }
    }
}

sub write_output {
    my ($output_prefix) = @_;

    open(my $TABULARFILE,   "> $output_prefix.rnalengths.tbl") || die("ERROR: Cannot write into gene lengths table file: $output_prefix.rnalengths.tbl\n");
    open(my $PROTFASTAFILE, "> $output_prefix.translations.fa") || die("ERROR: Cannot write into translations FASTA file: $output_prefix.translations.fa\n");

    my @ids = keys %SEQUENCES;
    foreach my $seqid (@ids) {
        print $TABULARFILE $seqid, "\t", $SEQUENCES{$seqid}{"NUCLEOTIDE_LEN"}, "\n";
        print $PROTFASTAFILE ">$seqid\n", $SEQUENCES{$seqid}{"AMINOACID_SEQ"}, "\n";
    }

    close($TABULARFILE);
    close($PROTFASTAFILE);
}

MAIN: {
    # Verificar argumentos de entrada
    scalar @ARGV == 2 || die("ERROR: USAGE: $0 input_nucleotides.fa  output_file_prefix\n");

    my ($input_file, $output_prefix) = @ARGV;

    load_codon_table();
    process_fasta($input_file, $output_prefix);
    translate_sequences();
    write_output($output_prefix);
}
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
