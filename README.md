# gitconfig-starter

A small, beginner-friendly git configuration. Pulls rebase by default, fetch
prunes deleted branches, and color output stays readable in any terminal.
Aliases cover the handful of commands you type every day.

## Install

./install.sh

The script copies `.gitconfig` and `git/aliases.gitconfig` into your home
directory, backs up anything it replaces, and writes `~/.gitconfig.local`
from `settings.yml`.

## Check

bash tests/validate.sh
