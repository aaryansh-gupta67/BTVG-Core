# BTVG:Core CLI

Windows command launchers are CLI/bc.cmd and CLI/bc.ps1. The installer registers the CLI directory in the current user's PATH.

## Commands

- bc — show the complete command list.
- bc --version — print the CLI version.
- bc rq install-tools — open the grouped graphical tool selector, run supported selected installers in PowerShell, and open CMD with a status/location report.
- bc list — detect common tool commands on PATH.
- bc doctor — inspect the environment.
- bc create — create a project with a root ProjectName.cds, firmware/firmware.fwcds, and source starter files in src/.
- bc build — guarded until a compiler and board-specific build adapter are configured; it must not create a fake .sdcs file.
- bc run — run supported source formats.
- bc config — show saved configuration.
- bc update — reserved for a signed release feed.
- bc uninstall — open the BTVG:Core uninstaller.

The tool manifest contains all 40 requested selections in four groups. Entries without a verified unattended adapter are shown in the wizard and reported as needing manual setup; the CLI does not claim they were installed.
