#!/bin/sh
# Launchy-style file catalog as a rofi script mode. Without an argument,
# list the catalog; with one, open that file in its default program. A
# listing rebuilds the catalog in the background once it is more than 10
# minutes old.

cat=${XDG_CACHE_HOME:-$HOME/.cache}/catalog

update() {
	find "$HOME" \( -name '.*' -o -name 'build*' -o -name output \
		-o -name dl -o -name target -o -name node_modules \
		-o -name __pycache__ -o -name tmp -o -name venv \) -prune \
		-o -type f -print 2>/dev/null |
		sed "s|^$HOME/||" > "$cat.$$" && mv "$cat.$$" "$cat"
}

if [ -n "$1" ]; then
	setsid -f xdg-open "$HOME/$1" >/dev/null 2>&1
	exit
fi

mkdir -p "${cat%/*}"
if [ ! -s "$cat" ]; then
	update
elif [ -n "$(find "$cat" -mmin +10)" ]; then
	update >/dev/null 2>&1 &
fi
cat "$cat"
