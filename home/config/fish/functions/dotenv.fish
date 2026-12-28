function dotenv --description 'Load KEY=value lines from env files, without evaluating them'
  argparse 'v/verbose' 'x/export' 'q/quiet' -- $argv
  or return

  set -q argv[1]; or set argv .env

  for envfile in $argv
    if not test -r $envfile
      set -q _flag_quiet; or echo "Error: cannot read $envfile" 1>&2
      return 1
    end

    while read -l line
      set -l pair (string match -r '^\s*(?:export\s+)?([A-Za-z_]\w*)=(.*)$' -- $line)
      or continue

      set -l key $pair[2]
      set -l value (string trim -- $pair[3])

      # single quotes are literal, everything else expands $HOME only
      if string match -qr "^'.*'\$" -- $value
        set value (string sub -s 2 -e -1 -- $value)
      else
        set value (string replace -r '^"(.*)"$' '$1' -- $value)
        set value (string replace -a '$HOME' $HOME -- $value)
      end

      set -q _flag_verbose; and echo $key
      set -g $_flag_export $key $value
    end <$envfile
  end
end
