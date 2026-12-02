# KMonad

The complete Windows configuration lives in
`$env:USERPROFILE\dotfiles-secret\kmonad\windows.kbd`. It includes personal macros.
Keep the configuration and its parser diagnostics out of public repositories
and terminal logs.

Run `main.ps1` for the full setup. It downloads the tools, validates and copies
the private configuration, and creates the desktop launcher.

After a configuration change, run:

```powershell
& "$env:USERPROFILE\dotfiles-windows\kmonad\install-config.ps1"
```

The installer validates the private configuration before it replaces
`$env:LOCALAPPDATA\kmonad\config.kbd`. The launcher uses this installed copy.
Restart KMonad to load the new configuration.

Use `-SecretDirectory` to select another private dotfiles directory.

The private repository also contains `kmonad/linux.kbd`. Keep the layers in
both files consistent when you change key assignments. Each file retains its
platform-specific input and output settings.
