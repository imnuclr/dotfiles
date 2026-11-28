# Draws one frame inline (real, scrolling output — not absolute addressing), which both shows
# something immediately AND, critically, advances the terminal's actual cursor down past the
# block via genuine newlines. That reservation matters: fish prints its own prompt right after
# this function returns, wherever the cursor then is — skip the reservation and the prompt (and
# everything you type at it) lands UNDER the block instead of below it, since the background
# loop below only knows how to repaint rows the shell already agreed to leave alone.
#
# Then keeps that block animating in the background for --seconds (default 1) without blocking
# the shell. Pass --top N when something else (e.g. a greeting banner) already occupies the rows
# above the block, so the loop's absolute-row repaint lands on the right lines instead of row 1.
function spacefetch_greet
    command -v spacefetch &>/dev/null; or return

    argparse 's/seconds=' 't/top=' -- $argv
    set -q _flag_seconds; or set -l _flag_seconds 1
    set -q _flag_top; or set -l _flag_top 1

    # spacefetch itself reads the live caelestia scheme and defaults to --zone hole; nothing
    # extra to pass through here.
    spacefetch --static $argv </dev/null
    or return

    # The loop writes to /dev/tty itself; its stdio stays off the terminal (see its main.ts).
    spacefetch --loop --top $_flag_top --seconds $_flag_seconds \
        --shell $fish_pid --columns $COLUMNS --rows $LINES $argv </dev/null >/dev/null 2>&1 &
    disown
    set -g _spacefetch_pid $last_pid

    function _spacefetch_preexec --on-event fish_preexec
        _spacefetch_stop
    end

    bind \cl _spacefetch_clear_screen
end
