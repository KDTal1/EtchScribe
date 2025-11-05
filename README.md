# EtchScribe

EtchScribe is a command-line application written in Perl, designed to encourage writing by rewarding effort with earned break time. It provides writing prompts and tracks your progress, making it a useful tool for anyone looking to overcome writer's block or build a consistent writing habit.

A simple command-line application written in Perl, designed to encourage writing through rewarding effort and earned break time. The creator of this application is supposedly using it for his way to overcome his own writer's block. Perhaps, it can help yours.

![App Screenshot](other_files/screenshot_app.png)

## Features

### Write Essays
*   Start a new writing session with a random prompt from a customizable list.
*   Your work is saved in a timestamped `.txt` file within the `essays/` directory.
*   Earn break time for your writing. The amount of time is calculated based on the number of words you write.

### Break Timer
*   Use the time you've earned from writing to take a break.
*   The timer counts down in the terminal and saves its state every second, so your remaining time is safe even if the application is interrupted.

### Adjustable Rewards
*   You can set the reward rate for your writing. The application allows you to choose how many seconds of break time you earn for every three words written.
*   Difficulty levels range from "Challenging" (fewer seconds) to "Easy" (more seconds), allowing you to tailor the experience to your energy level.

### View Past Work
*   Easily list and read all your previously written essays directly from the application menu.

## How It Works

1.  **Write**: Choose to start an essay. You will be given a random prompt.
2.  **Earn Time**: As you write, you accumulate seconds for a break. The default is 5 seconds for every 3 words.
3.  **Take a Break**: When you're ready, start the timer and use the break time you've accrued.
4.  **Repeat**: The goal is to build a productive cycle of writing and resting.

## Customization

*   **Prompts**: You can add your own writing prompts by editing the `data/random_prompts.txt` file. Add one prompt per line.
*   **Data**: Your earned time and point settings are stored in the `data/` directory. Essays are stored in the `essays/` directory.

## Challenge
*   The owner has set a challenge for those downloading the app. Think you can handle it?