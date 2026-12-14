# All my configs

## How to use

Clone into C:/Users/MyUser/.config/

Run `init.nu` using NuShell

## Prerequisites

### Developer mode

Turn on _developer mode_ within Windows System Settings to allow the script to create symlinks.

### Installs

```shell
scoop install wezterm-nightly

scoop install nu

scoop install neovim

scoop install ripgrep

scoop install gh

scoop bucket add psmux https://github.com/psmux/scoop-psmux
scoop install psmux
```

### Enable NuShell easy file invocation

To skip the `nu` keyword and inject nu config into scripts, run this within Administrator Command Prompt:

```cmd
assoc .nu=NushellScript
ftype NushellScript="C:\Path\To\nu.exe" --experimental-options native-clip --config "C:\Path\To\config.nu" "%1" %*
```

nu.exe is found by running:
`which nu`

config path is found by running:
`$nu.config-path`


### NeoVim config path

Set the environment variable `XDG_CONFIG_HOME` to the config directory.
