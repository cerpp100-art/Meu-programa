Set objShell = CreateObject("WScript.Shell")
Set objFSO = CreateObject("Scripting.FileSystemObject")

' Obter o diretório do script
strScriptPath = objFSO.GetParentFolderName(WScript.ScriptFullName)
strHtmlPath = strScriptPath & "\index-standalone.html"

' Abrir HTML no navegador padrão sem mostrar janela
objShell.Run """" & strHtmlPath & """", 0, False

Set objShell = Nothing
Set objFSO = Nothing
