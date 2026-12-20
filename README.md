# Claude Code status line

A one-line status bar for Claude Code that looks like the oh-my-zsh `robbyrussell` prompt:

```
➜  my-project git:(main) owner/repo [Opus] ctx:███░░░░░░░ 32% 5h:24% 7d:41% $1.84
```

Left to right: current folder, git branch, GitHub repo, model, how full the context window is (green under 50%, yellow under 80%, red above), and your subscription usage (the 5-hour window and the 7-day limit, same colours), and the session cost. The usage figures appear only for Claude Pro, Max and Ultra subscribers, after the first reply in a session.

## Install

You need `jq` and `git`. On macOS: `brew install jq`.

1. Save the script and make it runnable:

   ```sh
   mkdir -p ~/.claude
   curl -fsSL https://raw.githubusercontent.com/as6416/claude-code-statusline/main/statusline-command.sh -o ~/.claude/statusline-command.sh
   chmod +x ~/.claude/statusline-command.sh
   ```

2. Add this to `~/.claude/settings.json`. If the file already has other settings, add only the `statusLine` entry inside the existing braces:

   ```json
   {
     "statusLine": {
       "type": "command",
       "command": "bash ~/.claude/statusline-command.sh"
     }
   }
   ```

3. Restart Claude Code.

You can also ask Claude Code to do step 2: run `/statusline` and point it at the script.

## Change it

The script reads the JSON Claude Code sends on stdin and prints one line. Each part is a short `if` block, so removing one is deleting its block. Colours are the numbers in the `\033[..m` codes.

## Check it works

```sh
echo '{"workspace":{"current_dir":"/tmp/demo"},"model":{"display_name":"Opus"},"context_window":{"used_percentage":42},"cost":{"total_cost_usd":1.5}}' | bash ~/.claude/statusline-command.sh
```

It should print a line with `demo`, `[Opus]`, a bar at 42% and `$1.50`.
