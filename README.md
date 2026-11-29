# Advent of Code 2026

Run it with

```sh
odr day01.odin < in.txt
```

Fetch input

```sh
aoc 2026 1
```

## Preparation

### Odin

```sh
brew install odin ols odinfmt
```

### AoC Token

Store token for quick input fetch.

```sh
mkdir -p ~/.config/aocd
echo 'YOUR_SESSION_TOKEN' > ~/.config/aocd/token
chmod 600 ~/.config/aocd/token
```

### Fish config

```sh
alias odr "odin run -file"

# aoc 2025 1
function aoc
    set -l year $argv[1]
    set -l day $argv[2]

    curl -fsS \
        --cookie "session=$(cat ~/.config/aocd/token)" \
        "https://adventofcode.com/$year/day/$day/input" \
        -o in.txt
end
```
