function fish-autoupdate \
    -d "Automatically update fish plugins every once in a while."

    set -f name "[$(status current-function)]"
    set -f config_dir "$HOME/.config/fish"
    if set -q XDG_CONFIG_HOME
        set -f config_dir "$XDG_CONFIG_HOME/fish"
    end
    set -f state_file "$config_dir/$(status current-function)_state"

    # parse arguments
    argparse --max-args 2 --strict-longopts \
        (fish_opt --short h --long help) \
        (fish_opt --short V --long version) \
        (fish_opt --short v --long verbose) \
        (fish_opt --short i --long ignore-delta) \
        (fish_opt --long state --required-val) \
        -- $argv
    or return

    # print help message if requested
    if set -q _flag_help
        printf "%s\n" "USAGE: $(status current-function) [OPTIONS] <COMMAND>" \
            "" \
            "OPTIONS:" \
            "    -h --help            Print this help message and exit." \
            "    -V --version         Print version information and exit." \
            "    -v --verbose         Print more detailed output." \
            "    -i --ignore-delta    Trigger an update even if not enough" \
            "                         time has passed." \
            "       --state <FILE>    Use FILE for storing persistant state." \
            "                         [default: $state_file]" \
            "" \
            "COMMANDs:" \
            "" \
            "    update" \
            "" \
            "        Update the installed fish plugins, if enough time has" \
            "        passed since the last update." \
            "" \
            "    disabled [DISABLE]" \
            "" \
            "        Check or set whether automatic updates are disabled." \
            "" \
            "    enable" \
            "" \
            "        Enable automatic updates." \
            "" \
            "    disable" \
            "" \
            "        Disable automatic updates." \
            "" \
            "    delta [DELTA]" \
            "" \
            "        Check or set the amount of time between two automatic" \
            "        updates, in seconds. Defaults to one day." \
            "" \
            "        The DELTA value is passed through fishs `math` command," \
            "        which means it can contain calculations. For example," \
            "        \"24*60*60\" can be used to set it to one day." \
            "" \
            "    url [URL]" \
            "" \
            "        Get or set the url from which the plugins list is" \
            "        downloaded before an update. Set to the empty string" \
            "        \"\" to disable this feature. Empty by default." \
            "" \
            "    target [TARGET]" \
            "" \
            "        Get or set the path to which the plugins list is saved" \
            "        if it is downloaded before an update. Defaults to the" \
            "        \"fish_plugins\" file in the fish config directory." \
            "" \
            "    target-reset" \
            "" \
            "        Reset the TARGET path to its default value." \
            "" \
            "    last-update" \
            "" \
            "        See when the last auto-update was performed." \
            "" \
            "    manager [MANAGER]" \
            "" \
            "        Get or set the plugin manager which should be asked to" \
            "        perform the actual update." \
            "" \
            "        Supported MANAGERs:" \
            "        - \"fisher\": the default" \
            "        - \"omf\": Oh My Fish" \
            "" \
            "    unset-legacy-universal-variables" \
            "" \
            "        In the past the fish-autoupdate-plugin utilized" \
            "        universal variables to store its state. Now it uses a" \
            "        state file instead. This command removes the old " \
            "        variables." \
            "" \
            "        Note that the variables are automatically copied into" \
            "        the state file the first time a command is run after" \
            "        updating." >&2

        return
    end

    # print version if requested
    if set -q _flag_version
        echo -- "fish-autoupdate-plugin, version 0.8 \"Hovering Hare\"" >&2
        return
    end

    # override state file if requested
    if set -q _flag_state
        set -f state_file "$_flag_state"
    end

    # acquire lock and reexecute self
    if test "$FLOCKER" != (status current-function)
        if set -q _flag_verbose
            echo "$name: acquiring lock on state file" >&2
        end

        set -lx FLOCKER (status current-function)
        flock --exclusive --nonblocking --conflict-exit-code 5 \
            "$state_file" (status fish-path) \
            --command "$(status current-function) \$argv" -- $argv_opts $argv

        if test 5 -eq "$status"
            if set -q _flag_verbose
                echo "$name: update already in progress, doing nothing" >&2
            end
            return
        end

        return $status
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
    if test -s "$state_file"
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
        set -f migration false

        if set -q faup_disabled; and test $faup_disabled = true
            set -f disabled true
            set -f migration true
        end
        if set -q faup_last_update
            set -f last_update $faup_last_update
            set -f migration true
        end
        if set -q faup_update_delta
            set -f delta $faup_update_delta
            set -f migration true
        end
        if set -q faup_url
            set -f url $faup_url
            set -f migration true
        end
        if set -q faup_target
            set -f target $faup_target
            set -f target_specified true
            set -f migration true
        end
        if set -q faup_plugin_manager
            set -f manager $faup_plugin_manager
            set -f migration true
        end

        if test "$migration" = true
            echo -- \
                "$name: migrated old universal variables into state file," \
                "use \"$(status current-function)" \
                "unset-legacy-universal-variables\" to remove them"
        end
    end

    function _download \
        -d "download a file, with caching and atomicity" \
        -a name verbose file_description url target

        if test -n "$verbose"
            echo -- "$name: downloading $file_description" \
                "from \"$url\" to \"$target\"" >&2
        end

        set -f cache_dir "$HOME/.cache"
        if set -q XDG_CACHE_HOME
            set -f cache_dir "$XDG_CACHE_HOME"
        end
        set -f cache_file "$cache_dir/fish-autoupdate/$file_description"
        set -f etag_file "$cache_file.etag"

        curl --location "$url" --output "$cache_file" --create-dirs \
            --etag-compare "$etag_file" --etag-save "$etag_file" \
            --time-cond "$cache_file" --remote-time
        if test "$status" != 0
            echo -- "$name: download failed" >&2
            return 1
        end

        cp "$cache_file" "$target"
    end

    function _cmd_update \
        -d "perform an update if needed" \
        -a name verbose \
        disabled \
        last_update ignore_delta delta \
        url target \
        manager

        # don't update if explicitly disabled
        if test "$disabled" = true
            if test -n "$verbose"
                echo "$name: stopping because disabled" >&2
            end
            return
        end

        # don't update if not enough time has passed since last time
        if test \( "$last_update" -gt (math (date +%s) - "$delta") \) -a \
                \( -z "$ignore_delta" \)

            if test -n "$verbose"
                echo "$name: not enough time passed since last update" >&2
            end
            return
        end

        # if requested, download the plugin list
        if test -n "$url"
            _download "$name" "$verbose" plugin_list "$url" "$target"
            if test "$status" != 0
                return 1
            end
        end

        echo "$name: initiating automatic update" >&2

        # run the actual update
        switch $manager
            case omf
                omf update
            case fisher '*'
                fisher update
        end
        if test "$status" != 0
            echo "$name: update failed, consult plugin manager for further detail" >&2
            return 1
        end

        echo "$name: automatic update complete" >&2
    end

    switch "$argv[1]"
        case update
            _cmd_update \
                "$name" "$_flag_verbose" \
                "$disabled" \
                "$last_update" "$_flag_ignore_delta" "$delta" \
                "$url" "$target" \
                "$manager"
            if test "$status" = 0
                set -f last_update (date +%s)
            else
                return 1
            end
        case disabled
            if set -q argv[2]
                if test "$argv[2]" = true
                    set -f disabled true
                else
                    set -f disabled false
                end
            else
                if test "$disabled" = true
                    echo disabled
                else
                    echo enabled
                end
                return
            end
        case enable
            set -f disabled false
        case disable
            set -f disabled true
        case delta
            if set -q argv[2]
                set -f delta (math "$argv[2]")
            else
                printf "%i seconds\n" "$delta"
            end
        case url
            if set -q argv[2]
                set -f url "$argv[2]"
            else
                echo -- "$url"
            end
        case target
            if set -q argv[2]
                set -f target (path resolve "$argv[2]")
                set -f target_specified true
            else
                echo -- "$target"
            end
        case target-reset
            set -f target_specified false
        case last-update
            echo -- "last updated at" (date --date="@$last_update")
        case manager
            if set -q argv[2]
                if contains "$argv[2]" fisher omf
                    set -f manager "$argv[2]"
                else
                    echo -- "$name: unknown manager \"$argv[2]\":" \
                        "see \"$(status current-function) --help\"" \
                        "for supported values" >&2
                    return 1
                end
            else
                echo -- "$manager"
            end
        case unset-legacy-universal-variables
            set -Ue faup_disabled
            set -Ue faup_last_update
            set -Ue faup_update_delta
            set -Ue faup_url
            set -Ue faup_target
            set -Ue faup_plugin_manager
        case '*'
            echo -- "$name: unknown sub-command \"$argv[1]\":" \
                "see \"$(status current-function) --help\"" \
                "for usage information" >&2
            return 1
    end

    # write state to file
    printf "disabled=%s\nlast_update=%i\ndelta=%i\nurl=%s\nmanager=%s" \
        $disabled $last_update $delta $url $manager >$state_file
    if test "$target_specified" = true
        # only write the target if it has been changed, because the default
        # value depends on the environment and thus should change with it
        printf "\ntarget=%s" $target >>$state_file
    end
end
