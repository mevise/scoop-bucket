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

The **Update WinWatch** workflow checks the public release feed hourly. It checks the publisher's timestamped
signatures and the standalone download's SHA-256 before publishing a newer version to this bucket.
Run **Update WinWatch** from the Actions tab to check immediately, or run `pwsh -File scripts/update-winwatch.ps1`
on Windows to generate and inspect the manifest locally.
