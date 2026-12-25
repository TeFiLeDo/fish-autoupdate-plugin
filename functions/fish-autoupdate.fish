function fish-autoupdate
    set -f name "[$(status current-function)]"

    # parse arguments
    argparse --max-args 1 --strict-longopts \
        (fish_opt --short h --long help) \
        (fish_opt --short V --long version) \
        (fish_opt --short v --long verbose) \
        -- $argv
    or return

    # print help message if requested
    if set -q _flag_help
        printf "%s\n" "USAGE: $(status current-function) [OPTIONS] <COMMAND>" \
            "" \
            "OPTIONS:" \
            "    -h --help       Print this help message." \
            "    -V --version    Print version information." \
            "    -v --verbose    Print more detailed output." \
            "" \
            "COMMANDs:" \
            "    update    Update the installed fish plugins, if enough time " \
            "              has passed since the last update." >&2
        return
    end

    # print version if requested
    if set -q _flag_version
        echo -- "fish-autoupdate-plugin, version 0.6 \"flying fox\"" >&2
        return
    end

    if test \( 1 -ne (count $argv) \) -o \( update != "$argv[1]" \)
        echo "$name: unknown command, see \"fish-autoupdate --help\"" >&2
        return 1
    end

    # don't run if explicitly disabled
    if set -q faup_disabled; and test $faup_disabled = true
        if set -q _flag_verbose
            echo "$name: stopping because disabled" >&2
        end
        return
    end

    # check if a day has passed since the last autoupdate
    if set -q faup_last_update
        set -q faup_update_delta
        and set -l delta $faup_update_delta
        or set -l delta "24*60*60"

        if test $faup_last_update -gt (math (date +%s) - $delta)
            if set -q _flag_verbose
                echo "$name: not enough time passed since last update" >&2
            end
            return
        end
    end

    # prepare lock file path
    if set -q XDG_RUNTIME_DIR
        set lockdir $XDG_RUNTIME_DIR
    else if set -q TMPDIR
        set lockdir $TMPDIR
    else
        set lockdir /tmp
    end
    set -l lock "$lockdir/fish-autoupdate-plugin.$USER"

    # check if lock exists
    if test -L $lock
        set -l lock_pid (readlink $lock)

        # check if locking process is still running
        if test -d "/proc/$lock_pid"
            if set -q _flag_verbose
                echo "$name: update already in progress" >&2
            end
            return
        else
            echo "$name: detected lock from inactive process, overriding" >&2
            rm $lock
        end
    end

    # try to obtain lock
    ln -s $fish_pid $lock
    if test $status != 0
        echo "$name: tried to initiate automatic update, failed to get lock" >&2
        return
    end
    echo "$name: initiating automatic update" >&2

    # download new plugin list
    if set -q faup_url
        echo "$name: downloading plugin list from $faup_url, saving to $target" >&2

        set -q faup_target
        and set -l target $faup_target
        or set -l target "$HOME/.config/fish/fish_plugins"

        curl -L $faup_url -o $target
        if test $status != 0
            echo "$name: downloading plugin list failed" >&2
        end
    end

    # trigger update
    switch $faup_plugin_manager
        case omf
            omf update
        case fisher '*'
            fisher update
    end
    if test $status != 0
        echo "$name: update failed, consult plugin manager for further detail" >&2
    end

    # cleanup
    set -U faup_last_update (date +%s)
    rm $lock
    echo "$name: automatic update complete" >&2
end
