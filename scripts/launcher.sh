#!/bin/sh
# Runs for good in dwm's launcher xterm: search the programs on $PATH and
# the launch.sh catalog with fzf. Enter starts or opens what you pick (Tab
# marks several), Esc doesn't; either way xterm is asked to iconify, which
# dwm takes as hide, and the next show starts a fresh search. Files show
# as ~/path; a search that matches nothing runs as a command line. Ctrl-R
# rescans the files. With -l [-r], only print the list.

l=$(dirname "$0")/launch.sh

progs() (
	IFS=:
	for d in $PATH; do
		[ -d "$d" ] && ls "$d"
	done | sort -u
)

list() {
	progs
	"$l" "$@" | sed 's|^|~/|'
}

hide() {
	printf '\033[2t' > /dev/tty
}

case $1 in
-l)
	shift
	list "$@"
	exit
	;;
esac

list | fzf -e -m --scheme=path --bind enter:accept-or-print-query \
	--bind "ctrl-r:reload('$0' -l -r)" |
	while IFS= read -r f; do
		case $f in
		"~/"*) "$l" "${f#\~/}" ;;
		*) setsid -f sh -c "$f" >/dev/null 2>&1 </dev/null ;;
		esac
	done
hide
# start afresh from the file, so each show is a fresh search and edits to
# this script apply
exec "$0"
