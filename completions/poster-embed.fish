# fish completion for poster-embed

complete -c poster-embed -f
complete -c poster-embed -a '(__fish_complete_directories)' -d 'Video directory'

complete -c poster-embed -s e -l exts       -x -a 'mkv mp4 m4v mkv,mp4,m4v' -d 'Video extensions to process'
complete -c poster-embed -s p -l poster-dir -x -a '(__fish_complete_directories)' -d 'Where posters are kept'
complete -c poster-embed -s r -l recursive  -d 'Scan subdirectories too'
complete -c poster-embed -s k -l tmdb-key   -x -d 'TMDB API key or read access token'
complete -c poster-embed      -l provider   -x -a '(__fish_append , tmdb imdb itunes auto none)' -d 'Poster sources, in order'
complete -c poster-embed -s m -l min-size   -x -d 'Ignore files smaller than this many MB'
complete -c poster-embed -s f -l force      -d 'Replace embedded covers without asking'
complete -c poster-embed -s y -l yes        -d 'Non-interactive: never prompt'
complete -c poster-embed      -l no-ffmpeg  -d 'Never remux MP4/M4V files'
complete -c poster-embed      -l clean      -d 'Delete poster files after embedding'
complete -c poster-embed      -l print-names -d 'Only show the parsed titles and years'
complete -c poster-embed      -l reset-all  -d 'Remove all embedded images from every MKV, then exit'
complete -c poster-embed -s V -l version    -d 'Print the version'
complete -c poster-embed -s h -l help       -d 'Show help'
