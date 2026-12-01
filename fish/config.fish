if status is-interactive
# Commands to run in interactive sessions can go here
end

# empty greeting; set here instead of as a universal variable, since
# fish_variables is machine state and is not tracked
set -g fish_greeting

starship init fish | source

export PATH="$HOME/.local/bin:$PATH"
set -x EDITOR "zeditor"

# lets gpg prompt for the passphrase in the terminal when signing commits
set -gx GPG_TTY (tty)
