complete -c fish-autoupdate -f

complete -c fish-autoupdate -s h -l help -d "Print a short help text and exit"
complete -c fish-autoupdate -s V -l version \
    -d "Print a short version string and exit"
complete -c fish-autoupdate -s v -l verbose -d "Print more detailed output"
complete -c fish-autoupdate -s i -l ignore-delta \
    -d "Trigger update without considering time" \
    -n "__fish_seen_subcommand_from update"
complete -c fish-autoupdate -l state -rF -d "Use an alternate state file"

function __faup_subcmd -a cmd desc
    set -l commands \
        update disabled enable disable delta url target target-reset \
        last-update manager unset-legacy-universal-variables

    complete -c fish-autoupdate \
        -n "not __fish_seen_subcommand_from $commands" \
        -a $cmd -d $desc
end

function __faup_subcmdargs -a cmd
    set -f i 2
    while test $i -le (count $argv)
        set -fa args $argv[$i]
        set -f i (math $i + 2)
    end

    set -f i 2
    while test $i -le (count $argv)
        set -l id (math $i + 1)
        complete -c fish-autoupdate \
            -n "__fish_seen_subcommand_from $cmd" \
            -n "not __fish_seen_subcommand_from $args" \
            -a "$argv[$i]" -d "$argv[$id]"
        set -f i (math $i + 2)
    end
end

__faup_subcmd update "Run an update if necessary"

__faup_subcmd disabled "Check or set disablement"
__faup_subcmdargs disabled \
    true "Disable autoupdates" \
    false "Enable autoupdates"

__faup_subcmd enable "Enable autoupdates"

__faup_subcmd disable "Disable autoupdates"

__faup_subcmd delta "Get or set time between updates"
__faup_subcmdargs delta \
    "\"60*60\"" "One hour" \
    "\"2*60*60\"" "Two hours" \
    "\"24*60*60\"" "One day" \
    "\"2*24*60*60\"" "Two days" \
    "\"7*24*60*60\"" "One week"

__faup_subcmd url "Get or set remote URL for plugin list download"

__faup_subcmd target "Get or set local file for plugin list download"
complete -c fish-autoupdate -n "__fish_seen_subcommand_from target" -F

__faup_subcmd target-reset "Reset local file for plugin list download to default"

__faup_subcmd last-update "Get time of last autoupdate"

__faup_subcmd manager "Get or set plugin manager"
__faup_subcmdargs manager \
    fisher Fisher \
    omf "Oh My Fish"

__faup_subcmd unset-legacy-universal-variables "Remove now unused universal variables"
