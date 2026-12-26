# Clot

**The macOS text expander that thickens**, written in [Blood](https://github.com/anomalyco/blood). Type a few characters, and they clot into the whole thing. Works in any app that takes typing.

## Make it yours

Save this as `~/.config/clot/config.json`, or put overrides in `config.local.json` beside it, and run `clot start` to apply changes:

```json
{
  "start_at_login": true,

  "snippets": {
    ":mail": "you@example.com",
    ":shrug": "¯\\_(ツ)_/¯",
    ":sig": "Best,\nYou"
  }
}
```

A new line (`\n`) presses Return, which sends the message in most chat apps.

## License

[MIT](LICENSE).
