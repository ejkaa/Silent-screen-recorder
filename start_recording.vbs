' Starts the hidden screen recording. No window, no taskbar button.
' Double-click this file to begin recording silently.
Option Explicit
Dim sh, fso, base, cmd
Set sh  = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
base = fso.GetParentFolderName(WScript.ScriptFullName)
cmd = "powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & base & "\background_files\recorder.ps1"""
' Run with window style 0 (hidden) and don't wait -> nothing appears.
sh.Run cmd, 0, False
