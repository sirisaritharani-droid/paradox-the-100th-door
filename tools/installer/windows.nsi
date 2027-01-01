; Setup.exe for Windows. Built by tools/build_release.sh: makensis -DSRC=<folder with Paradox.exe> -DOUT=<Setup.exe>
; Installs for the person running it, so Windows asks for no administrator password.
; Saves are in %APPDATA%\Godot\app_userdata and are never touched, here or by the uninstaller.
Unicode true
!include "MUI2.nsh"

!define NAME "PARADOX: The 100th Door"
!define FILENAME "PARADOX - The 100th Door"    ; a colon cannot be used in a file name
!define VERSION "1.0"
!define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\ParadoxThe100thDoor"

Name "${NAME}"
OutFile "${OUT}"
InstallDir "$LOCALAPPDATA\Programs\${FILENAME}"
InstallDirRegKey HKCU "${UNINSTALL_KEY}" "InstallLocation"
RequestExecutionLevel user
SetCompressor /SOLID lzma

!define MUI_ICON "icon.ico"
!define MUI_UNICON "icon.ico"
!define MUI_FINISHPAGE_RUN "$INSTDIR\Paradox.exe"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

VIProductVersion "1.0.0.0"
VIAddVersionKey "ProductName" "${NAME}"
VIAddVersionKey "FileDescription" "${NAME} Setup"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" ""

Section
	SetOutPath "$INSTDIR"
	File "${SRC}\Paradox.exe"
	WriteUninstaller "$INSTDIR\Uninstall.exe"
	CreateShortcut "$DESKTOP\${FILENAME}.lnk" "$INSTDIR\Paradox.exe"
	CreateDirectory "$SMPROGRAMS\${FILENAME}"
	CreateShortcut "$SMPROGRAMS\${FILENAME}\${FILENAME}.lnk" "$INSTDIR\Paradox.exe"
	CreateShortcut "$SMPROGRAMS\${FILENAME}\Uninstall.lnk" "$INSTDIR\Uninstall.exe"
	WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName" "${NAME}"
	WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion" "${VERSION}"
	WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayIcon" "$INSTDIR\Paradox.exe"
	WriteRegStr HKCU "${UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
	WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
	WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoModify" 1
	WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoRepair" 1
SectionEnd

Section "Uninstall"
	Delete "$INSTDIR\Paradox.exe"
	Delete "$INSTDIR\Uninstall.exe"
	RMDir "$INSTDIR"    ; only if nothing else is in it
	Delete "$DESKTOP\${FILENAME}.lnk"
	Delete "$SMPROGRAMS\${FILENAME}\${FILENAME}.lnk"
	Delete "$SMPROGRAMS\${FILENAME}\Uninstall.lnk"
	RMDir "$SMPROGRAMS\${FILENAME}"
	DeleteRegKey HKCU "${UNINSTALL_KEY}"
SectionEnd
