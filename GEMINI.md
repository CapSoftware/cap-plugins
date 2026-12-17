# Cap

This extension connects you to Cap (https://cap.so), a screen recorder.

- The `cap` MCP server works with the user's Cap library: it searches and reads recordings, transcripts, summaries and comments, and can comment, rename, share, organize, upload and process recordings when the user has allowed it. Every change needs the user's approval first. It signs in with OAuth the first time it is used.
- The `cap` skill teaches the `cap` command that comes with Cap Desktop. Use it to record the screen, export and upload projects, and manage the library from the terminal. Run `cap guide --json` first.
- Never ask the user for a Cap password, API key or token in chat. When a command needs one, ask the user to run it in their own terminal.
