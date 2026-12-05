#!/bin/sh
# Runs for good in dwm's launcher xterm: search the programs on $PATH and
# the launch.sh catalog with fzf. Enter starts or opens what you pick (Tab
# marks several), Esc doesn't; either way xterm is asked to iconify, which
# dwm takes as hide, and the next show starts a fresh search. Files show
# as ~/path; a search that matches nothing runs as a command line. Ctrl-O
# opens the folder of the picked file, or of the program, in mc, in a new
# xterm. Ctrl-R rescans the files. Ctrl-L brings back the last search:
# its query and cursor position, saved whenever a search closes. With
# -l [-r], only print the list; -L and -P are Ctrl-L's helpers.

l=$(dirname "$0")/launch.sh
last=${XDG_CACHE_HOME:-$HOME/.cache}/launcher-last  # query, then position
pend=$last.pending  # Ctrl-L asked to restore the position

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
-L)	# give fzf the saved query, and note the position is to follow
	touch "$pend"
	sed -n 1p "$last" 2>/dev/null
	exit
	;;
-P)	# once fzf has filtered for that query, move to the saved position
	if [ -e "$pend" ]; then
		rm -f "$pend"
		p=$(sed -n 2p "$last" 2>/dev/null)
		[ -n "$p" ] && printf 'pos(%s)' "$p"
	fi
	exit
	;;
esac

rm -f "$pend"
save="execute-silent(printf '%s\\n%s\\n' {q} \"\$FZF_POS\" > '$last')"

# Ctrl-O makes fzf print a line "ctrl-o" before the picks
list | fzf -e -m --scheme=path \
	--bind "enter:$save+accept-or-print-query" \
	--bind "esc:$save+abort" \
	--bind "ctrl-o:$save+print(ctrl-o)+accept" \
	--bind "ctrl-r:reload('$0' -l -r)" \
	--bind "ctrl-l:transform-query('$0' -L)" \
	--bind "result:transform('$0' -P)" | {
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
