Unicode True
!include "MUI2.nsh"

!define PRODUCT "BTVG:Core"
!define VERSION "1.0.011"
!define PUBLISHER "BTVG95"
!define UNINSTALLER "$INSTDIR\\BTVG-Core-Uninstall.exe"

Name "${PRODUCT} ${VERSION}"
OutFile "BTVG-Core-Setup.exe"
InstallDir "$PROGRAMFILES64\\BTVG95\\BTVG-Core"
InstallDirRegKey HKLM "Software\\BTVG95\\BTVG-Core" "InstallLocation"
RequestExecutionLevel admin
SetCompressor /SOLID lzma
SetShellVarContext all
ShowInstDetails show
ShowUninstDetails show

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

Section "BTVG:Core" SEC_MAIN
  SetOutPath "$INSTDIR"
  File /r "package\\*"

  WriteUninstaller "${UNINSTALLER}"

  FileOpen $0 "$INSTDIR\\BTVG-Core.install.json" w
  FileWrite $0 "{$\\\"product$\\\":$\\\"BTVG:Core$\\\",$\\\"publisher$\\\":$\\\"BTVG95$\\\",$\\\"version$\\\":$\\\"1.0.011$\\\",$\\\"installLocation$\\\":$\\\"$INSTDIR$\\\"}"
  FileClose $0

  WriteRegStr HKLM "Software\\BTVG95\\BTVG-Core" "InstallLocation" "$INSTDIR"
  WriteRegStr HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\BTVG-Core" "DisplayName" "${PRODUCT}"
  WriteRegStr HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\BTVG-Core" "DisplayVersion" "${VERSION}"
  WriteRegStr HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\BTVG-Core" "Publisher" "${PUBLISHER}"
  WriteRegStr HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\BTVG-Core" "InstallLocation" "$INSTDIR"
  WriteRegStr HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\BTVG-Core" "UninstallString" '"${UNINSTALLER}"'
  WriteRegDWORD HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\BTVG-Core" "NoModify" 1
  WriteRegDWORD HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\BTVG-Core" "NoRepair" 1

  CreateDirectory "$SMPROGRAMS\\BTVG95"
  CreateShortcut "$SMPROGRAMS\\BTVG95\\BTVG-Core.lnk" "$INSTDIR\\BTVG-Core.exe"
SectionEnd

Section "Uninstall"
  Delete "$SMPROGRAMS\\BTVG95\\BTVG-Core.lnk"
  RMDir "$SMPROGRAMS\\BTVG95"
  DeleteRegKey HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\BTVG-Core"
  DeleteRegKey HKLM "Software\\BTVG95\\BTVG-Core"
  RMDir /r "$INSTDIR"
SectionEnd
