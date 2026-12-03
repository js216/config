#!/bin/sh
# Runs for good in dwm's launcher xterm: search the programs on $PATH and
# the launch.sh catalog with fzf. Enter starts or opens what you pick (Tab
# marks several), Esc doesn't; either way xterm is asked to iconify, which
# dwm takes as hide, and the next show starts a fresh search. Files show
# as ~/path; a search that matches nothing runs as a command line. Ctrl-O
# opens the folder of the picked file, or of the program, in mc, in a new
# xterm. Ctrl-R rescans the
# files. With -l [-r], only print the list.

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

# mc in a new xterm, in the folder of file $1
inmc() {
	setsid -f xterm -tn xterm-256color -e mc "${1%/*}" >/dev/null 2>&1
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

# Ctrl-O makes fzf print a line "ctrl-o" before the picks
list | fzf -e -m --scheme=path --bind enter:accept-or-print-query \
	--bind ctrl-o:print"(ctrl-o)"+accept \
	--bind "ctrl-r:reload('$0' -l -r)" | {
	IFS= read -r f || exit
	key=
	if [ "$f" = ctrl-o ]; then
		key=ctrl-o
		IFS= read -r f || f=
	fi
	while [ -n "$f" ]; do
		case $key$f in
		ctrl-o"~/"*) inmc "$HOME/${f#\~/}" ;;
		ctrl-o*) p=$(command -v "$f") && inmc "$p" ;;
		"~/"*) "$l" "${f#\~/}" ;;
		*) setsid -f sh -c "$f" >/dev/null 2>&1 </dev/null ;;
		esac
		IFS= read -r f || f=
	done
}
hide
# start afresh from the file, so each show is a fresh search and edits to
# this script apply
exec "$0"
