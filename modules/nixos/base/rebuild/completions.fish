# rebuild [--host HOST] [--local] [THEME]: no files, themes as the argument, hosts after --host
complete -c rebuild -f
complete -c rebuild -s H -l host -x -a '@hosts@' -d 'host to switch to'
complete -c rebuild -s l -l local -d 'leave the shared theme alone'
complete -c rebuild -a '@themes@' -d 'theme'
