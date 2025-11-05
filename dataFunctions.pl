use strict;
use warnings;

# --- Data Persistence Subroutines ---

sub ensure_directory_exists {
    my ($dir) = @_;
    unless (-d $dir) {
        print "Directory '$dir' not found. Creating it...\n";
        mkdir $dir or die "Unable to create directory '$dir': $!";
    }
}

sub load_data {
    my ($file, $default) = @_;
    if (-e $file) {
        open(my $fh, '<', $file) or warn "Could not open '$file' for reading: $!";
        my $data = do { local $/; <$fh> };
        close $fh;
        chomp $data if defined $data;
        return $data;
    }
    return $default;
}

sub save_data {
    my ($file, $data) = @_;
    open(my $fh, '>', $file) or die "Could not open '$file' for writing: $!";
    print $fh $data;
    close $fh;
}

1; # Required for 'require' to indicate successful loading.