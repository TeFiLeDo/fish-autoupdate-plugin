function fish-autoupdate
    set -f name "[$(status current-function)]"
    set -f config_dir "$HOME/.config/fish"
    if set -q XDG_CONFIG_HOME
        set -f config_dir "$XDG_CONFIG_HOME/fish"
    end
    set -f state_file "$config_dir/$(status current-function)_state"

    # parse arguments
    argparse --max-args 1 --strict-longopts \
        (fish_opt --short h --long help) \
        (fish_opt --short V --long version) \
        (fish_opt --short v --long verbose) \
        (fish_opt --long state --required-val) \
        -- $argv
    or return

    # print help message if requested
    if set -q _flag_help
        printf "%s\n" "USAGE: $(status current-function) [OPTIONS] <COMMAND>" \
            "" \
            "OPTIONS:" \
            "    -h --help            Print this help message." \
            "    -V --version         Print version information." \
            "    -v --verbose         Print more detailed output." \
            "       --state <FILE>    Use FILE for storing persistant state." \
            "                         [default: $state_file]" \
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

    # override state file if requested
    if set -q _flag_state
        set -f state_file "$_flag_state"
    end

    # default state
    set -f disabled false
    set -f last_update 0
    set -f delta (math "24*60*60")
    set -f url ""
    set -f target "$config_dir/fish_plugins"
    # keep track of whether this is the default value, which should not be
    # saved, because it is based on environment variables
    set -f target_specified false
    set -f manager fisher

    # read state from state file
    set -f state_file (path resolve "$state_file")
    if test -f "$state_file"

        # the state file contains one value per line, key-value separated by =
        while read -l --delimiter \n line
            set -l parts (string split --max 1 = "$line")

            # set the state var based on the key
            switch "$parts[1]"
                case disabled
                    # make sure this is a boolean value
                    if test "$parts[2]" = true
                        set -f disabled true
                    else
                        set -f disabled false
                    end
                case last_update delta url manager
                    set -f "$parts[1]" "$parts[2]"
                case target
                    set -f target "$parts[2]"
                    set -f target_specified true
            end
        end <$state_file
    else # if no state file exists yet, try to migrate previous universal vars
        if set -q faup_disabled; and test $faup_disabled = true
            set -f disabled true
        end
        if set -q faup_last_update
            set -f last_update $faup_last_update
        end
        if set -q faup_update_delta
            set -f delta $faup_update_delta
        end
        if set -q faup_url
            set -f url $faup_url
        end
        if set -q faup_target
            set -f target $faup_target
            set -f target_specified true
        end
        if set -q faup_plugin_manager
            set -f manager $faup_plugin_manager
        end
    end

    if test \( 1 -ne (count $argv) \) -o \( update != "$argv[1]" \)
        echo "$name: unknown command, see \"fish-autoupdate --help\"" >&2
        return 1
    end

    # don't run if explicitly disabled
    if test "$disabled" = true
        if set -q _flag_verbose
            echo "$name: stopping because disabled" >&2
        end
        return
    end

    # check if enough time has passed since the last autoupdate
    if test "$last_update" -gt (math (date +%s) - "$delta")
        if set -q _flag_verbose
            echo "$name: not enough time passed since last update" >&2
        end
        return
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
    if test -n "$url"
        echo "$name: downloading plugin list from $url, saving to $target" >&2

        curl -L $url -o $target
        if test $status != 0
            echo "$name: downloading plugin list failed" >&2
        end
    end

    # trigger update
    switch $manager
        case omf
            omf update
        case fisher '*'
            fisher update
    end
    if test $status != 0
        echo "$name: update failed, consult plugin manager for further detail" >&2
    end

    # cleanup
    set -f last_update (date +%s)
    rm $lock
    echo "$name: automatic update complete" >&2

    # write state to file
    printf "disabled=%s\nlast_update=%i\ndelta=%i\nurl=%s\nmanager=%s" \
        $disabled $last_update $delta $url $manager >$state_file
    if test "$target_specified" = true
        # only write the target if it has been changed, because the default
        # value depends on the environment and thus should change with it
        printf "\ntarget=%s" $target >>$state_file
    end
end
