# ~/.bashrc
# Interactive configuration for BASH

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Source system-wide definitions if they exist
[[ -f /etc/bash.bashrc ]] && . /etc/bash.bashrc

# Utility aliases and colors
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ll='ls -lah'

# Fuzzy finder integration (Ctrl+R history, Ctrl+T files)
if command -v fzf &>/dev/null; then
    eval "$(fzf --bash)"
fi

# Launch fastfetch on interactive startup
fastfetch

# CS50 compiler setup for C programs
export CC=clang
export CFLAGS="-fsanitize=signed-integer-overflow -fsanitize=undefined -ggdb3 -O0 -std=c11 -Wall -Werror -Wextra -Wno-sign-compare -Wno-unused-parameter -Wno-unused-variable"
export LDLIBS="-lcrypt -lcs50 -lm"
