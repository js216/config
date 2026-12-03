#!/bin/sh
# Launchy-style file catalog, for dwm's launcher (launcher.sh). Without an
# argument, list the catalog; with one, open that file in its default
# program; with -r, rescan now, then list. A listing rebuilds the catalog
# in the background once it is more than 10 minutes old.

cat=${XDG_CACHE_HOME:-$HOME/.cache}/catalog

# Sorted, so that fzf lists equally good matches alphabetically.
# Only documents, pictures, media and top-level CAD files: source code and
# generated outputs (gerbers, objects, zips) drown what you look for.
docs='.*\.(pdf|docx?|xlsx?|pptx?|od[tsp]|rtf|md|txt|csv|png|jpe?g|gif|svg|dxf|stp|step|fcstd|kicad_pro|epub|djvu|mobi|mp3|flac|ogg|wav|mp4|mkv|webm|avi)'

update() {
	find "$HOME" \( -name '.*' -o -name 'build*' -o -name output \
		-o -name dl -o -name target -o -name node_modules \
		-o -name __pycache__ -o -name tmp -o -name venv \) -prune \
		-o -type f -regextype posix-extended -iregex "$docs" -print 2>/dev/null |
		sed "s|^$HOME/||" | LC_ALL=C sort -f > "$cat.$$" && mv "$cat.$$" "$cat"
}

mkdir -p "${cat%/*}"
if [ "$1" = -r ]; then
	update
	cat "$cat"
	exit
elif [ -n "$1" ]; then
	setsid -f xdg-open "$HOME/$1" >/dev/null 2>&1
	exit
fi

if [ ! -s "$cat" ]; then
	update
elif [ -n "$(find "$cat" -mmin +10)" ]; then
	update >/dev/null 2>&1 &
fi
cat "$cat"
