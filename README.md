<picture>
  <source media="(prefers-reduced-motion: reduce) and (prefers-color-scheme: light)" srcset=".github/readme/title-light.png">
  <source media="(prefers-reduced-motion: reduce)" srcset=".github/readme/title-dark.png">
  <source media="(prefers-color-scheme: light)" srcset=".github/readme/title-light.webp">
  <img src=".github/readme/title-dark.webp" alt="Clot: a short trigger is typed on a torn red tag, and red blood cells drift in and clump together as it turns into the full name" width="100%">
</picture>

**The macOS text expander that thickens**, written in [Blood](https://github.com/anomalyco/blood). Type a few characters, and they clot into the whole thing. Works in any app that takes typing.

### <img src=".github/readme/make-it-yours.png" alt="Make it yours" height="48">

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

A new line (`\n`) presses Shift+Return, so most chat apps start a new line instead of sending the message.

### <img src=".github/readme/license.png" alt="License" height="48">

[MIT](LICENSE).
