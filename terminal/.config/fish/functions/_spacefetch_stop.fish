function _spacefetch_stop
    if set -q _spacefetch_pid
        kill $_spacefetch_pid 2>/dev/null
        set -e _spacefetch_pid
    end
    functions -q _spacefetch_preexec && functions -e _spacefetch_preexec
end
