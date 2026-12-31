' Arranca FreeLLMAPI sin ventana al iniciar sesion (Windows Startup).
' Launcher de FreeLLMAPI al iniciar el sistema.
Set fso = CreateObject("Scripting.FileSystemObject")
Set sh  = CreateObject("WScript.Shell")
dir = fso.GetParentFolderName(WScript.ScriptFullName)
ps1 = dir & "\FreeLLMAPI-Connect.ps1"
If fso.FileExists(ps1) Then
  cmd = "powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command ""$c=[System.IO.File]::ReadAllText('" & ps1 & "',[System.Text.Encoding]::UTF8); Invoke-Expression $c"""
  sh.Run cmd, 0, False
End If
