use 'lib/move-menu.nu'
use 'lib/scripts-menu.nu'
use 'lib/snippets-menu.nu'

# config.nu
#
# Installed by:
# version = "0.114.1"
#
# This file is used to override default Nushell settings, define
# (or import) custom commands, or run any other startup tasks.
# See https://www.nushell.sh/book/configuration.html
#
# Nushell sets "sensible defaults" for most configuration settings,
# so your `config.nu` only needs to override these defaults if desired.
#
# You can open this file in your default editor using:
#     config nu
#
# You can also pretty-print and page through the documentation for configuration
# options using:
#     config nu --doc | nu-highlight | less -R

# Disables newline on each keypress

$env.config.shell_integration.osc133 = false

$env.config.buffer_editor = 'nvim'
$env.config.edit_mode = 'vi'
$env.config.cursor_shape.vi_insert = 'blink_line'
$env.config.cursor_shape.vi_normal = 'block'
$env.config.table.mode = 'light'

$env.RIPGREP_CONFIG_PATH = ($env.USERPROFILE | path join ".ripgreprc")

$env.PROMPT_COMMAND_RIGHT = ''
$env.PROMPT_INDICATOR_VI_NORMAL = '> '
$env.PROMPT_INDICATOR_VI_INSERT = '> '
$env.PROMPT_MULTILINE_INDICATOR = ': '

def leader-key [] {
    match (input listen --types [key]).code {
        's' => { scripts-menu }
        'n' => { snippets-menu }
        'm' => { move-menu }
        _ => {}
    }
}

$env.config.keybindings ++= [
    {
        name: 'leader-key'
        modifier: 'none'
        keycode: 'space'
        mode: [vi_normal]
        event: [
            {
                send: executehostcommand
                cmd: 'leader-key'
            }
        ]

    }
]


# Runs node commands through powershell
def --wrapped npm [...args] {
    pwsh -CommandWithArgs 'npm @args; exit $LASTEXITCODE' ...$args
}

def --wrapped npx [...args] {
    pwsh -CommandWithArgs 'npx @args; exit $LASTEXITCODE' ...$args
}

def --wrapped pnpm [...args] {
    pwsh -CommandWithArgs 'pnpm @args; exit $LASTEXITCODE' ...$args
}

const NU_LIB_DIRS = [
  '~/Dev/NuModules/DokflytCLI'
]

use dokflyt-cli.nu [ df df-local df-sql df-local-sql ]
