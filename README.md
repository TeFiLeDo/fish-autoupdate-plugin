# fish-autoupdate-plugin
A fish shell plugin that triggers a plugin manager to run an update every once
in a while.

## Installation
To install this plugin with [fisher], just run:
```console
fisher install TeFiLeDo/fish-autoupdate-plugin
```

To then run your first update restart your shell. Alternatively you can also
run this command:
```console
fish-autoupdate update
```

To get a list of commands and options, run:
```console
fish-autoupdate --help
```

## Configuration
You can configure several aspects of this programs functionality with these
commands.

### Disable extension
You can disable this extension on specific computers, in case you share your
plugin list across several systems:
```console
fish-autoupdate disable
```

### Automatically download plugins list via curl
If you want to automatically download the plugin list via http, this plugin can
do that for you:
```console
fish-autoupdate url <your_url>
```

If you want to save it somewhere else than `$HOME/.config/fish_plugins`, the
output path can be configured:
```console
fish-autoupdate target <path>
```

### Use other plugin manager than [fisher]
If you want to use another plugin manager than [fisher], you can do this by:
```console
fish-autoupdate manager <pm>
```

For supported plugin managers see the list below.

**Note:** If `<pm>` doesn't match a supported plugin manager, [fisher] is used
as default.

### Change update frequency
If you want updates to happen more often or less than once a day, you can do
this:
```console
fish-autoupdate delta <delta>
```

`<delta>` is the minimum number of seconds between updates.

**Note:** `<delta>` is passed as an argument to [fishs math command][fish-math].
This means you can use expressions like `"24*60*60"` (which is also the
_default_ value).

## Supported plugin managers
The following plugin managers are supported. Use the following keys to use them:
- [fisher]: `fisher`, the default
- [Oh My Fish][omf]: `omf`

I'm happy to add support for more plugin managers if requested. In fact, I
already prepared the plugin for that eventuality.

If your plugin manager is not already supported, you have two options:

1. Implement support yourself and open a pull request.
2. Open an issue and I will implement it. However, I can only do this if the
   plugin manager in question provides adequate documentation concerning its
   usage and behaviour.

## Changelog
### [v0.5 - Enchanting Elephant - 2025-05-04][v0.5]
### Fixed
- [Fish version 4 is now supported.](8107c7c1d5a1b33860e60f5f672dcd4e93b32ba5)

### [v0.4 - Dancing Dragonfly - 2023-06-25][v0.4]
#### Added
- [The "Oh My Fish" plugin manager is now supported.](ca25f6601de6c78cb8d1002e8ff0986e4fa85f24)

### [v0.3 - Cringey Crocodile - 2022-07-30][v0.3]
#### Changed
- [The TMP dir (used for locking) will now be found at runtime instead of just using `/tmp`](f868eafb79e6a0f6b99f35038e925d8e3dfa0822)

### [v0.2 - Blushing Bison - 2021-09-08][v0.2]
#### Changed
- [Installing this extension will no longer trigger an update.](6ded7ab0b3dedb2a79ffc501c25dc906a9ea5abf)

### [v0.1 - Adamant Ant - 2021-08-28][v0.1]
This is the _initial release_. As such, there are no changes to explain.

[fisher]: https://github.com/jorgebucaran/fisher
[fish-math]: https://fishshell.com/docs/current/cmds/math.html
[omf]: https://github.com/oh-my-fish/oh-my-fish
[v0.1]: https://github.com/TeFiLeDo/fish-autoupdate-plugin/releases/tag/v0.1
[v0.2]: https://github.com/TeFiLeDo/fish-autoupdate-plugin/releases/tag/v0.2
[v0.3]: https://github.com/TeFiLeDo/fish-autoupdate-plugin/releases/tag/v0.3
[v0.4]: https://github.com/TeFiLeDo/fish-autoupdate-plugin/releases/tag/v0.4
[v0.5]: https://github.com/TeFiLeDo/fish-autoupdate-plugin/releases/tag/v0.5
