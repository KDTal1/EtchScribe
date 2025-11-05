use strict;
use warnings;
use v5.10;

use Time::Piece;
use Term::ANSIColor;

require "./banners.pl";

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

    print color("blue"), "Available entry logs:", color("reset"), "\n";
    for my $i (0 .. $#files) {
        my $num = $i + 1;
        print color("cyan"), " $num. $files[$i]", color("reset"), "\n";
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

    print color("dark blue"), "=" x 30, color("reset"), "\n";
    readLog_banner();
    print color("dark blue"), "=" x 30, color("reset"), "\n";

    my @files = list_entries();
    return unless @files; # Exit subroutine if no files were found

    print color("cyan"), "Enter the number of the log to read (or 0 to cancel): ", color("reset");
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

sub random_prompt {
    my ($random_prompts_ref) = @_;
    # Select a random element from the array and return it.
    unless (@$random_prompts_ref) {
        # Return a default if no prompts are loaded to avoid errors.
        return "No prompts available.";
    }
    my $prompt = $random_prompts_ref->[rand @$random_prompts_ref];
    return $prompt;
}

sub menu {
    print color('dark cyan'), "Hello, what do you want to do?", color('reset'), "\n";
    print color("dark blue"), "=" x 30, color("reset"), "\n";
    print color('cyan'), "1) Start making an essay\n2) Start Timer\n3) Set Points per Words\n4) Check Essays\n5) Exit", color('reset'), "\n";
}

sub check_essay_directory { # Script checks if you have a directory named "essays"
    my $dir = 'essays';
    unless (-d $dir) { # Use ensure_directory_exists for consistency if needed
        ensure_directory_exists($dir);
    }
}

sub calculate_rewarded_time {
    my ($words_written_ref, $points) = @_; # Accept the list of words as an argument
    # Calculate reward: for every 3 words, add 'points' seconds.
    my $rewarded_time = int(@$words_written_ref / 3) * $points;
    return $rewarded_time;
}

sub format_time {
    my ($total_seconds) = @_;
    $total_seconds = 0 if !defined $total_seconds || $total_seconds < 0;
    my $minutes = int($total_seconds / 60);
    my $seconds = $total_seconds % 60;
    return sprintf("%02d:%02d", $minutes, $seconds);
}

sub make_essay {
    my ($random_prompts_ref, $prompts_file, $points, $rewarded_time, $time_file) = @_;

    clear_screen();
    unless (@$random_prompts_ref) {
        oops_banner();
        print color("red"), "Cannot start an essay: No prompts found.", color("reset"), "\n";
        print color("red"), "Please create '$prompts_file' and add one prompt per line.", color("reset"), "\n";
        print color("yellow"), "Press Enter to return to the menu...", color("reset"), "\n";
        <STDIN>;
        return $rewarded_time; # Return original time
    }

    check_essay_directory();
    print color("dark cyan"), "--- Create New Essay ---\n", color("reset"), "\n";

    # Get the current time object using Time::Piece
    my $t = localtime;
    my $filename = $t->strftime('essays/essay-%Y-%m-%d_%H-%M-%S.txt');
    my $selected_prompt = random_prompt($random_prompts_ref);

    print color("cyan"), "Enter your essay content and type 'end' on a new line when you are finished:", color("reset"), "\n";
    print color("dark blue"), "=" x 30, color("reset"), "\n";
    print color("cyan"), "$selected_prompt\n", color("reset"), "\n";
    my $content = "";
    my @words = ();

    open(my $fh, ">>", $filename) or die "Could not create file '$filename': $!";
    print $fh "ESSAY\n", $t->strftime("%Y-%m-%d_%H-%M-%S"), "\n\n", "=" x 20, "\n\n";
    close $fh;

    while(1) {
        print(">> ");
        $content = <STDIN>;
        chomp $content;

        if ($content eq "end") {
            last;
        }

        # Split the user's input into words and add them to the @words array
        push @words, split /\s+/, $content;

        open(my $fh, '>>', $filename) or die "Could not create file '$filename': $!";
        print $fh "$content\n";
        close $fh;
    }

    my $newly_earned_time = calculate_rewarded_time(\@words, $points);
    $rewarded_time += $newly_earned_time; # Add newly earned time to the total
    save_data($time_file, $rewarded_time); # Persist the new total time

    print color("green"), "\nSuccessfully created essay file: $filename\nYou've earned $newly_earned_time seconds of break time!\nPress Enter to return to the menu...", color("reset"), "\n";
    <STDIN>; # Pause for user

    return $rewarded_time;
}

sub timer {
    my ($rewarded_time, $time_file) = @_;

    if ($rewarded_time <= 0) {
        clear_screen();
        print color("yellow"), "You have no break time earned. Write an essay to earn some!", color("reset"), "\n";
        print color("yellow"), "Press Enter to return to the menu...", color("reset"), "\n";
        <STDIN>;
        return 0;
    }

    clear_screen();
    print color("blue"), "Starting your break timer for $rewarded_time seconds.", color("reset"), "\n";
    print color("blue"), "Press Ctrl+C to interrupt if needed (time will be saved).\n", color("reset"), "\n";

    # Disable output buffering to ensure the timer updates on the same line.
    local $| = 1;

    # Loop until the time runs out
    while ($rewarded_time > 0) {
        my $minutes = int($rewarded_time / 60);
        my $seconds = $rewarded_time % 60;
        printf "%sTime remaining: %02d:%02d%s\r", color("cyan"), $minutes, $seconds, color("reset");
        sleep(1);
        $rewarded_time--;
        save_data($time_file, $rewarded_time); # Persist time every second
    }

    print color("green"), "\n\nBreak time is over!", color("reset"), "\n";
    print color("yellow"), "\nPress Enter to return to the menu...", color("reset"), "\n";
    <STDIN>;

    return $rewarded_time;
}

sub set_points {
    my ($points, $points_file) = @_;
    clear_screen();
    my $decision;

    print color("cyan"), "How many do you want to set for how many seconds?", color("reset"), "\n";
    print color("dark blue"), "=" x 30, color("reset"), "\n";
    print color("cyan"), "1) 2 SECONDS - CHALLENGING\n2) 5 SECONDS - NORMAL\n3) 10 SECONDS - EASY\n4) 30 SECONDS - 'I'm tired, or exhausted'\n5) LEAVE.", color("reset"), "\n";
    print("\n>> ");
    $decision = <STDIN>;
    chomp ($decision);

    if ($decision eq "1") {
        $points = 2;
    } elsif ($decision eq "2") {
        $points = 5;
    } elsif ($decision eq "3") {
        $points = 10;
    } elsif ($decision eq "4") {
        $points = 30;
    } elsif ($decision eq "5") {
        # No change
    }

    save_data($points_file, $points); # Persist the new points value
    print color("green"), "\nPoints per 3 words now set to: $points seconds", color("reset"), "\n";
    print color("yellow"), "Press Enter to return to the menu...", color("reset"), "\n";
    <STDIN>;

    return $points;
}

1; # Required for 'require' to indicate successful loading.