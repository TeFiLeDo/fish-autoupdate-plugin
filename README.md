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
### [v0.8 - Hovering Hare - 2026-12-26][v0.8]
This is a hotfix of a minor bug introduced in [v0.7 - Gulping Giraffe][v0.7].

The intention is for this to be the first stable version (v1.0). If no errors
are reported within about a month, it will be re-released as such.

#### Fixed
- [The newly incorrect version string printout](de6515cafe70906dd537e0380820e11005effb1a)

### [v0.7 - Gulping Giraffe - 2026-12-26][v0.7]
This is a hotfix of a major bug introduced in [v0.6 - Flying Fox][v0.6].

The intention is for this to be the first stable version (v1.0). If no errors
are reported within about a month, it will be re-released as such.

#### Fixed
- [A typo in the curl command](4bd666b751409a78a91628bdb4f5b93d06e778c1)

### [v0.6 - Flying Fox - 2026-12-26][v0.6]

This is a major revision. Most of the code has been rewritten or reorganized.
The intention is for this to be the first stable version (v1.0). If no errors
are reported within about a month, it will be re-released as such.

#### Added
- A new command line interface is exposed as `fish-autoupdate`.
  - [Command to run an update](0cbc3b770260aa36a9046264b15d97502b4a4e81)
  - [Commands to disable or enable the automatic update](9f9078664e20ee3bd47921c38ca60d1677c17218)
  - [Command to manage time between autoupdates](27a74a2f84f93d127216a5776092213fae073850)
  - [Commands for downloading the plugin list befor updates](8ab38d2b67947f4ab95b55cacf00657c3a24eeee)
  - [Command to see last update time](0dbed506a251d5524e82087e0b93a6bb1a821b08)
  - [Command to change plugin manager](702b5ef4f1aa14fa60aaa5c229b68e9108ffaead)
  - [Command to remove now unused universal variables](f38f315f41a5dca2cf08fe85fed9d4a2ed941cbc)
  - [Command completions](907461cc2f10aff34c11e00a9c7336bc4e225f6b)
- [The plugin list download now is cached, which should minimize data usage.](0bc12cfb5e2ea8fcb4f5220c5cad7dd9acc55734)
- [Updates can now be forced, even if not enough time has passed.](729e0c06b1864ae8694d3fb8b3e3a64495eb7734)

  This can be used if one wants to manually trigger an update, while still
  downloading the plugin list. The option is called `-i` or `--ignore-delta`.
- [Verbose mode](98f84621df616261d58810f26c5bc8fb0310270e)

  The `-v` or `--verbose` option can now be used to get more detailed output.
  This is helpful for understanding why an automatic update was not triggered.

#### Changed
- [Settings are now stored in a state file](fa35e7b369241e9c427bbcd8e0259f955ed3e426)

  This change has been copied from [fisher]. It allows user to put their
  `fish_variables` file into version controll and sync it across devices.

  When this version is used for the first time the values of the previous
  universal variables are copied into the new state file. The user is then
  informed about the change, and pointed to the new command to remove the old
  variables (see above).
- [`flock` is now used to prevent simultaneous updates](de8a9aa8455a0afc1c7eac1c04e99d08994e8f93)

  The `flock` command is now used to ensure only one update is triggered at a
  time. Previously a weird hack using symbolic links and PIDs was used. This
  should be more reliable now.

  The previous lock file was always placed into a location for temporary files,
  and as such no extra cleanup command is provided. It should always have been
  deleted by the plugin anyways, and even if the very last invocation fails, it
  sohould be removed by the OS upon logging out or rebooting.

### [v0.5 - Enchanting Elephant - 2025-05-04][v0.5]
#### Fixed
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
[v0.6]: https://github.com/TeFiLeDo/fish-autoupdate-plugin/releases/tag/v0.6
[v0.7]: https://github.com/TeFiLeDo/fish-autoupdate-plugin/releases/tag/v0.7
[v0.8]: https://github.com/TeFiLeDo/fish-autoupdate-plugin/releases/tag/v0.8
