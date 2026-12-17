' Silent background App server launcher for Global Infotech CCTV Inventory (SQLite Portable)
Option Explicit

Dim shell, fso, projectDir, portableNode, nodeCmd, viteBin
Dim serverLog, cmd

Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")

projectDir = fso.GetParentFolderName(WScript.ScriptFullName)
portableNode = fso.BuildPath(projectDir, "portable\node.exe")
viteBin = fso.BuildPath(projectDir, "frontend\node_modules\vite\bin\vite.js")
serverLog = fso.BuildPath(projectDir, "server-launcher.log")

If fso.FileExists(portableNode) Then
  nodeCmd = """" & portableNode & """ --no-warnings"
Else
  nodeCmd = "node --no-warnings"
End If

' Start Vite preview server (with embedded Express API, SQLite DB & local uploads) silently
If fso.FileExists(viteBin) Then
  cmd = "cmd /c cd /d """ & projectDir & """ && " & nodeCmd & " """ & viteBin & """ preview --host 0.0.0.0 --port 5173 > """ & serverLog & """ 2>&1"
Else
  cmd = "cmd /c cd /d """ & projectDir & """ && npx --offline vite preview --host 0.0.0.0 --port 5173 > """ & serverLog & """ 2>&1"
End If

shell.Run cmd, 0, False
