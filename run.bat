@echo off
setlocal enabledelayedexpansion
title Music Library Management System
color 0A

:: ── Set project root explicitly ──────────────────────────────────────────────
set "PROJECT=C:\Users\S Dilip Kumar\DPMusic\Music-Library-Management-System"
cd /d "%PROJECT%"

echo.
echo ============================================================
echo   Music Library Management System - Auto Runner
echo   Project: %PROJECT%
echo ============================================================
echo.

:: ── Step 1: Check Java ───────────────────────────────────────────────────────
echo [1/4] Checking Java...
java -version >nul 2>&1
IF ERRORLEVEL 1 (
    echo.
    echo ERROR: Java not found.
    echo Download JDK from: https://adoptium.net/
    pause
    exit /b 1
)
echo       Java OK
echo.

:: ── Step 2: Find AbsoluteLayout JAR ─────────────────────────────────────────
echo [2/4] Searching for NetBeans AbsoluteLayout jar...
set "ABLAYOUT_JAR="

:: Search all common NetBeans install paths on this machine
for /d %%D in (
    "C:\Program Files\NetBeans*"
    "C:\Program Files (x86)\NetBeans*"
    "C:\Program Files\Apache NetBeans*"
    "C:\Program Files (x86)\Apache NetBeans*"
    "%LOCALAPPDATA%\NetBeans*"
    "C:\NetBeans*"
) do (
    if exist "%%D" (
        for /r "%%D" %%f in (org-netbeans-lib-awtextra.jar) do (
            if "!ABLAYOUT_JAR!"=="" set "ABLAYOUT_JAR=%%f"
        )
        for /r "%%D" %%f in (*awtextra*.jar) do (
            if "!ABLAYOUT_JAR!"=="" set "ABLAYOUT_JAR=%%f"
        )
    )
)

:: Also check AppData\Roaming\NetBeans (user-level install)
for /d %%D in ("%APPDATA%\NetBeans*") do (
    if exist "%%D" (
        for /r "%%D" %%f in (*awtextra*.jar) do (
            if "!ABLAYOUT_JAR!"=="" set "ABLAYOUT_JAR=%%f"
        )
    )
)

if "!ABLAYOUT_JAR!"=="" (
    echo.
    echo       Could not find AbsoluteLayout jar automatically.
    echo.
    echo   To fix this:
    echo     1. Open File Explorer
    echo     2. Search your PC for:  org-netbeans-lib-awtextra.jar
    echo     3. Copy the full path and paste it below
    echo.
    echo   OR install NetBeans from: https://netbeans.apache.org/front/main/download/
    echo   Then re-run this script.
    echo.
    set /p "ABLAYOUT_JAR=  Paste path to jar here (or press Enter to exit): "
    if "!ABLAYOUT_JAR!"=="" (
        pause
        exit /b 1
    )
)
echo       Found: !ABLAYOUT_JAR!
echo.

:: ── Step 3: Compile ──────────────────────────────────────────────────────────
echo [3/4] Compiling all Java sources...

set "JARS=.;!ABLAYOUT_JAR!;%PROJECT%\TimingFramework-0.55.jar;%PROJECT%\miglayout-4.0.jar;%PROJECT%\djnativeswing.jar;%PROJECT%\djnativeswing-swt.jar;%PROJECT%\org.eclipse.swt.win32.win32.x86_64-4.3.jar"

IF NOT EXIST "%PROJECT%\out" mkdir "%PROJECT%\out"

:: Collect all .java source files
dir /s /b "%PROJECT%\src\*.java" > "%PROJECT%\sources.txt" 2>nul

javac -cp "!JARS!" -d "%PROJECT%\out" @"%PROJECT%\sources.txt"

IF ERRORLEVEL 1 (
    echo.
    echo ERROR: Compilation failed. Read the errors above.
    echo.
    echo Common fixes:
    echo   - Install JDK (not just JRE): https://adoptium.net/
    echo   - Make sure all .jar files are inside the project folder
    pause
    exit /b 1
)
echo       Compiled successfully. OK
echo.

:: Copy data and images to out folder for runtime
IF NOT EXIST "%PROJECT%\out\data" (
    xcopy /e /i /q "%PROJECT%\src\data" "%PROJECT%\out\data" >nul 2>&1
)
IF NOT EXIST "%PROJECT%\out\images" (
    xcopy /e /i /q "%PROJECT%\src\images" "%PROJECT%\out\images" >nul 2>&1
)

:: ── Step 4: Launch ───────────────────────────────────────────────────────────
echo [4/4] Launching the app...
echo ============================================================
echo.

java -cp "out;!JARS!" gui.Main

echo.
echo Application exited. Goodbye!
pause
endlocal