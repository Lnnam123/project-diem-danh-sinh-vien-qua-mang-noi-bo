@echo off
chcp 65001 >nul
cd /d "%~dp0"

set "JAVA_EXE=java"
set "JAVAC_EXE=javac"
if defined JAVA_HOME if exist "%JAVA_HOME%\bin\java.exe" set "JAVA_EXE=%JAVA_HOME%\bin\java.exe"
if defined JAVA_HOME if exist "%JAVA_HOME%\bin\javac.exe" set "JAVAC_EXE=%JAVA_HOME%\bin\javac.exe"

if not exist "bin" mkdir "bin"
powershell -NoProfile -Command "$f = Get-ChildItem -Recurse -Filter *.java src | Resolve-Path -Relative; [System.IO.File]::WriteAllLines('sources.txt', $f, (New-Object System.Text.UTF8Encoding $false))"
"%JAVAC_EXE%" -encoding UTF-8 -d bin -cp "bin;lib/*" @sources.txt
del /f /q sources.txt >nul 2>&1

"%JAVA_EXE%" -Dfile.encoding=UTF-8 -cp bin vn.dau.diemdanh.giaodien.TeacherConsoleUI
pause
