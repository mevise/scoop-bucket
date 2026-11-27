# Mevise Scoop bucket

[Scoop](https://scoop.sh) manifests for software by Mevise Software Solutions, LLC.

## WinWatch

[WinWatch](https://winwatch.app/) sits in the Windows notification area and tells you when a privacy setting changes back.
This bucket installs the portable, signed `MeviseWinWatch-standalone.exe` from winwatch.app.

```powershell
scoop bucket add mevise https://github.com/mevise/scoop-bucket
scoop install mevise/winwatch
```

Start it from the Start menu, under **Scoop Apps**. To let Scoop handle updates, leave **WinWatch updates > Check automatically**
off in the tray menu, and exit WinWatch from its tray icon before `scoop update winwatch`.

`scoop uninstall winwatch` removes the program. Your settings and history stay in `%LocalAppData%\MeviseWinWatch`; see
[Support](https://winwatch.app/support#uninstall) to remove them, and use **Undo all WinWatch changes** first if you want your
earlier Windows settings back.

Questions: [winwatch.app/support](https://winwatch.app/support) or support@mevise.com.
Privacy: [winwatch.app/privacy](https://winwatch.app/privacy).

## For maintainers

The manifests are generated in the WinWatch repository (`packaging/scoop/`) after each public release. Copy the new
`winwatch.json` into `bucket/`. Each manifest has `checkver` and `autoupdate`, so Scoop's own updater can also produce it.
