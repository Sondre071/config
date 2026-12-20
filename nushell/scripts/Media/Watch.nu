const media_root = 'D:\Videos\Media'
const watch_data_path = ('~/.config/terminal/watch.json' | path expand)
let playlist_pos_path = ($env.TEMP | path join 'mpv-playlist-pos.txt')
const video_ext = ['mkv' 'mp4' 'avi' 'mov' 'wmv' 'flv' 'webm' 'm4v' 'ts' 'm2ts' 'mpeg' 'mpg' 'vob']

def list-videos [dir: string] {
    ls $dir
    | where type == file
    | where {|f| ($f.name | path parse | get extension | str lowercase) in $video_ext }
    | get name
    | sort
}

def pick-folder [] {
    $in
    | (
        tui split --sizes [40% 1fr] [
            (tui split --vertical --sizes [3 1fr] [
                (tui search --focus --columns [name])
                (tui table --columns [name])
            ])
            (tui preview {|row|
                ls $row.path | get name | path relative-to $row.path | str join "\n"
            })
        ]
    )
    | tui run
    | get selected
}

# Pick series
let series = ls $media_root
| where type == dir
| get name
| each {|p| { name: ($p | path basename), path: $p }}
| pick-folder

if ($series | is-empty) { exit }

# Resolve folder: use root video files, or fall back to picking a subfolder
let root_videos = list-videos $series.path

let folder = if ($root_videos | is-empty) {
    let subdirs = ls $series.path
    | where type == dir
    | get name
    | each {|p| { name: ($p | path basename), path: $p }}

    if ($subdirs | is-empty) {
        error make { msg: "No video files or subfolders found." }
    }

    let sub = $subdirs | pick-folder

    if ($sub | is-empty) { exit }

    { key: $"($series.name)/($sub.name)", files: (list-videos $sub.path) }
} else {
    { key: $series.name, files: $root_videos }
}

if ($folder.files | is-empty) {
    error make { msg: "No video files found." }
}

let tracker = if ($watch_data_path | path exists) { open $watch_data_path } else { {} }
let idx = $tracker | get -o $folder.key | default 0

mpv $"--playlist-start=($idx)" ...$folder.files

# Read final playlist position written by save-playlist-pos.lua
let final_idx = if ($playlist_pos_path | path exists) {
    let pos = open $playlist_pos_path | into int
    rm $playlist_pos_path
    $pos
} else {
    $idx
}

$tracker | upsert $folder.key $final_idx | to json --indent 2 | save -f $watch_data_path
