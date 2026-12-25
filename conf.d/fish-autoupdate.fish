# Trigger the autoupdate process.
#
# This may only be done if the shell is interactive:
# 1. otherwise the user might not be aware of an update, leading to confusion
#    if they discover a new bug afterwards, and
# 2. the autoupdate process may start a sub-shell, and re-calling it from here
#    could then lead to an infinite loop or work being done twice.
#
# Also, this may only happen if the shell itself is currently starting. Plugin
# managers may execute this file upon installing or updating this plugin itself,
# which then also could lead to an infinite loop or work being done twice.
if status is-interactive; and test (status current-command) = fish
    fish-autoupdate update
end
