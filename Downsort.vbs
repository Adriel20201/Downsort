Set WshShell = CreateObject("WScript.Shell")

' Tenta encontrar pythonw.exe em varios locais
pythonPaths = Array( _
    "C:\Program Files\Python313\pythonw.exe", _
    "C:\Program Files\Python312\pythonw.exe", _
    "C:\Program Files\Python311\pythonw.exe", _
    "C:\Program Files\Python310\pythonw.exe", _
    "C:\Program Files\Python39\pythonw.exe", _
    "C:\Program Files\Python38\pythonw.exe" _
)

pythonw = ""
For Each p In pythonPaths
    Set fso = CreateObject("Scripting.FileSystemObject")
    If fso.FileExists(p) Then
        pythonw = p
        Exit For
    End If
Next

If pythonw = "" Then
    ' fallback: tenta no PATH
    pythonw = "pythonw.exe"
End If

WshShell.CurrentDirectory = WshShell.ExpandEnvironmentStrings("%USERPROFILE%\Downloads\Dowsort")
WshShell.Run """" & pythonw & """ downsort.py", 0, False
