@echo off
chcp 65001 >nul
cd /d "%~dp0"
if not exist "bin\vn\dau\diemdanh\giaodien\TeacherConsoleUI.class" (
    echo Đang biên dịch mã nguồn...
    powershell -NoProfile -Command "[System.IO.File]::WriteAllLines('sources.txt', (Get-ChildItem -Recurse -Filter *.java src | Resolve-Path -Relative), (New-Object System.Text.UTF8Encoding $false)); cmd /c 'javac -encoding UTF-8 -d bin -cp bin;lib/* @sources.txt'; Remove-Item sources.txt"
)
set "JAVA_EXE=java"
if defined JAVA_HOME if exist "%JAVA_HOME%\bin\java.exe" set "JAVA_EXE=%JAVA_HOME%\bin\java.exe"
"%JAVA_EXE%" -Dfile.encoding=UTF-8 -cp bin vn.dau.diemdanh.giaodien.TeacherConsoleUI
pause

