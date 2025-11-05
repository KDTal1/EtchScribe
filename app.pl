#!/usr/bin/perl

use strict;
use warnings;
use v5.10;

use Time::Piece;
use Term::ANSIColor;


require './dataFunctions.pl';
require './appFunctions.pl';
require './banners.pl';

sub clear_screen { # Clears your screen for every prompt.
    if ($^O eq 'MSWin32') {
        system('cls');
    } else {
        system('clear');
    }
}

sub list_entries {
    my $dir = 'essays';
    opendir(my $dh, $dir) or die "Can't open directory '$dir': $!";
    # Read directory, filter for .txt files, and sort them
    my @files = sort grep { /\.txt$/ && -f "$dir/$_" } readdir($dh);
    closedir $dh;

    if (!@files) {
        print "No entry logs found.\n";
        print "\nPress Enter to return to the menu...";
        <STDIN>; # Pause for user
        return (); # Return an empty list
    }

    print "Available entry logs:\n";
    for my $i (0 .. $#files) {
        my $num = $i + 1;
        print " $num. $files[$i]\n";
    }
    print "\n";

    return @files;
}

sub read_file {
    clear_screen();
    my $dir = 'essays';

    unless (-d $dir) {
        ensure_directory_exists($dir);
    }

    print("--- Read Entry Log ---\n\n");

    my @files = list_entries();
    return unless @files; # Exit subroutine if no files were found

    print "Enter the number of the log to read (or 0 to cancel): ";
    my $choice = <STDIN>;
    chomp $choice;

    # Validate input: must be a number within the valid range
    if ($choice =~ /^\d+$/ && $choice > 0 && $choice <= @files) {
        my $filename = "essays/" . $files[$choice - 1];
        open(my $fh, '<', $filename) or die "Could not open file '$filename': $!";
        
        clear_screen();
        print "--- Viewing: $files[$choice - 1] ---\n\n";
        print while <$fh>; # Print each line of the file
        close $fh;

    } elsif ($choice ne '0') {
        print "\nInvalid selection.\n";
    }

    print "\nPress Enter to return to the menu...";
    <STDIN>;
}


# --- Global Variables ---
my $data_dir = 'data';
my $points_file = "$data_dir/points.txt";
my $time_file = "$data_dir/rewarded_time.txt";
my $prompts_file = "$data_dir/random_prompts.txt";

ensure_directory_exists($data_dir);

# Load persistent data or set defaults
my $points = load_data($points_file, 5);
my $rewarded_time = load_data($time_file, 0);
my @random_prompts;

my $prompts_data = load_data($prompts_file);
if (defined $prompts_data && length $prompts_data) {
    @random_prompts = split /\n/, $prompts_data;
} 

my $choice = "";

my $lines = 30;  # Desired number of rows
my $columns = 105; # Desired number of columns

# Print the ANSI escape sequence to resize the window
print "\e[8;${lines};${columns}t";

while ($choice ne '5') {
    clear_screen();
    title_banner();
    # DEBUGGING PART
    print color("dark blue"), "=" x 30, color("reset"), "\n";
    print color("blue"), "Current points per word: $points", color("reset"), "\n";
    print color("blue"), "Total time for break: " . format_time($rewarded_time) , color("reset"), "\n";
    print color("dark blue"), "=" x 30, color("reset"), "\n";
    # DEBUGGING PART

    menu();
    print("\n>> ");
    $choice = <STDIN>;
    chomp ($choice);

    given ($choice) {
        when ("1") { # Proceeds to make an essay
            $rewarded_time = make_essay(\@random_prompts, $prompts_file, $points, $rewarded_time, $time_file);
        }
        when ("2") { # Starts timer
            $rewarded_time = timer($rewarded_time, $time_file);
        }
        when ("3") { # Sets points per word
            $points = set_points($points, $points_file);
        }
        when ("4") { # Checks essays
            read_file();
        }
        when ("5") {
            clear_screen();
            goodbye_banner();
            sleep(1);
        }
        default {
            print("I don't know that one.\n");
        }
    }
}