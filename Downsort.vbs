Set WshShell = CreateObject("WScript.Shell")
WshShell.CurrentDirectory = WshShell.ExpandEnvironmentStrings("%USERPROFILE%\Downloads\Dowsort")
WshShell.Run """C:\Program Files\Python313\pythonw.exe"" downsort.py", 0, False
