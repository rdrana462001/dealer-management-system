' 1-Click Standalone Software Launcher for Global Infotech CCTV Inventory
Option Explicit

Dim shell, fso, projectDir, serverScript, targetUrl, ready, i
Dim chromePaths, browserPath, p

Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")

projectDir = fso.GetParentFolderName(WScript.ScriptFullName)
serverScript = fso.BuildPath(projectDir, "GlobalInfotech-Server.vbs")

Function ProbeUrl(checkUrl)
  Dim http
  On Error Resume Next
  Set http = CreateObject("MSXML2.ServerXMLHTTP.6.0")
  http.setTimeouts 1000, 1000, 1000, 1000
  http.Open "GET", checkUrl & "/api/v1/health", False
  http.Send
  If Err.Number = 0 And http.Status = 200 Then
    ProbeUrl = True
  Else
    ProbeUrl = False
  End If
  Err.Clear
  On Error GoTo 0
End Function

Function FindReadyUrl()
  If ProbeUrl("http://localhost:5173") Then
    FindReadyUrl = "http://localhost:5173"
  ElseIf ProbeUrl("http://127.0.0.1:5173") Then
    FindReadyUrl = "http://127.0.0.1:5173"
  Else
    FindReadyUrl = ""
  End If
End Function

targetUrl = FindReadyUrl()
ready = (targetUrl <> "")

If Not ready Then
  shell.Run "wscript.exe """ & serverScript & """", 0, False
  For i = 1 To 50
    WScript.Sleep 600
    targetUrl = FindReadyUrl()
    If targetUrl <> "" Then
      ready = True
      Exit For
    End If
  Next
End If

If Not ready Then
  Dim logPath, logText, logStream
  logPath = fso.BuildPath(projectDir, "server-launcher.log")
  logText = ""
  If fso.FileExists(logPath) Then
    On Error Resume Next
    Set logStream = fso.OpenTextFile(logPath, 1)
    logText = logStream.ReadAll
    logStream.Close
    On Error GoTo 0
  End If
  If Len(logText) > 500 Then logText = Right(logText, 500)
  MsgBox "Global Infotech CCTV server start nathi thayu." & vbCrLf & vbCrLf & logText, vbExclamation, "Global Infotech CCTV"
  WScript.Quit 1
End If

chromePaths = Array( _
  shell.ExpandEnvironmentStrings("%ProgramFiles%\Google\Chrome\Application\chrome.exe"), _
  shell.ExpandEnvironmentStrings("%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"), _
  shell.ExpandEnvironmentStrings("%LocalAppData%\Google\Chrome\Application\chrome.exe"), _
  shell.ExpandEnvironmentStrings("%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"), _
  shell.ExpandEnvironmentStrings("%ProgramFiles%\Microsoft\Edge\Application\msedge.exe") _
)

browserPath = ""
For Each p In chromePaths
  If fso.FileExists(p) Then
    browserPath = p
    Exit For
  End If
Next

If browserPath <> "" Then
  shell.Run """" & browserPath & """ --app=" & targetUrl & "/dashboard --new-window", 1, False
Else
  shell.Run targetUrl & "/dashboard", 1, False
End If
