const project_dir = path self | path dirname

let configs = [
    {
        name: autohotkey
        target_dir: (
            [
                $env.USERPROFILE
                'AppData'
                'Roaming'
                'Microsoft'
                'Windows'
                'Start Menu'
                'Programs'
                'Startup'
            ]
            | path join
        )
    }
    {
        name: ideavim
        target_dir: $env.USERPROFILE
    }
    {
        name: nushell
        target_dir: (
            $env.USERPROFILE
            | path join '.config' 'nushell'
        )
    }
    {
        name: nvim
        target_dir: (
            $env.USERPROFILE
            | path join '.config' 'nvim'
        )
    }
    {
        name: psmux
        target_dir: $env.USERPROFILE
    }
    {
        name: mpv
        target_dir: (
            $env.USERPROFILE
            | path join 'scoop' 'apps' 'mpv' 'current' 'portable_config'
        )
    }
    {
        name: rider
        target_dir: (
            [
                $env.USERPROFILE
                'AppData'
                'Roaming'
                'JetBrains'
                'Rider2026.3'
                'resharper-host'
            ]
            | path join
        )
    }
    {
        name: ripgrep
        target_dir: $env.USERPROFILE
    }
    {
        name: wezterm
        target_dir: (
            $env.USERPROFILE
            | path join '.config' 'wezterm'
        )
    }
    {
        name: zed
        target_dir: (
            $env.USERPROFILE
            | path join 'AppData' 'Roaming' 'Zed'
        )
    }
]

def main [] {
    create-symlinks
}

def create-symlinks [] {
    $configs
    | each {|con|
        print $"(ansi yellow_bold)--- Inititalizing: (ansi white)($con.name) (ansi yellow)---(ansi reset)"

        let root_dir = $project_dir | path join $con.name
        let target_dir = $con.target_dir

        ls $"($root_dir)/**/*"
        | where type == file
        | each {|file|
            let paths = do {
                let target_path = do {
                    # Strip off possible @copy_ in the file name.
                    let parsed_filename = $file.name | str replace --regex '@copy_(?=[^\\]*$)' '' 
                    
                    $target_dir | path join ($parsed_filename | path relative-to $root_dir)
                }
                
                let file_type = match (($file.name | path basename) =~ '^@copy_') {
                        true => 'File'
                        false => 'Symlink'
                }
                
                { source: $file.name, target: $target_path, file_type: $file_type }
            }
            
            let parent_dir = $paths.target | path dirname

            if not ($parent_dir | path exists) {
                print $"(ansi green)Folder created: (ansi white)($parent_dir)(ansi reset)"
                mkdir $parent_dir
            }

            if not ($paths.target | path exists --no-symlink) {
                match $paths.file_type {
                    'Symlink' => {
                        ^mklink $paths.target $paths.source | ignore
                    }
                    'File' => {
                        cp ($paths.source) ($paths.target | str replace '@copy_' '')
                    }
                }
                print $"(ansi green)($paths.file_type) created: (ansi white)($paths.target)(ansi reset)"
            } else {
                print $"(ansi yellow)($paths.file_type) already exists: (ansi white)($paths.target)(ansi reset)"
            }
        }

        print ''
    }
    | ignore
}
