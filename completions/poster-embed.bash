# bash completion for poster-embed                          -*- shell-script -*-

_poster_embed() {
  local cur prev
  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD-1]}"

  case "$prev" in
    -p|--poster-dir)
      mapfile -t COMPREPLY < <(compgen -d -- "$cur")
      return ;;
    -e|--exts)
      mapfile -t COMPREPLY < <(compgen -W "mkv mp4 m4v mkv,mp4,m4v" -- "$cur")
      return ;;
    --provider)
      # complete the last element of a comma-separated list
      local done_part="" last="$cur"
      if [[ "$cur" == *,* ]]; then
        done_part="${cur%,*},"
        last="${cur##*,}"
      fi
      mapfile -t COMPREPLY < <(compgen -P "$done_part" -W "tmdb imdb itunes auto none" -- "$last")
      compopt -o nospace 2>/dev/null
      return ;;
    -k|--tmdb-key|-m|--min-size)
      return ;;   # free-form values
  esac

  if [[ "$cur" == -* ]]; then
    mapfile -t COMPREPLY < <(compgen -W "
      -e --exts -p --poster-dir -r --recursive -k --tmdb-key --provider
      -m --min-size -f --force -y --yes --no-ffmpeg --clean --print-names
      --reset-all -V --version -h --help" -- "$cur")
    return
  fi

  mapfile -t COMPREPLY < <(compgen -d -- "$cur")
}

complete -o filenames -F _poster_embed poster-embed
