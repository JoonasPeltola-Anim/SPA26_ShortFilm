@echo off
setlocal EnableExtensions
rem ---------------------------------------------------------------------------
rem  SetupGroup.bat - show only YOUR group's folder in this project.
rem
rem  Double-click and enter your group number, or run:  SetupGroup.bat 3
rem  Enter FULL (or run "SetupGroup.bat full") to show all groups again.
rem
rem  Other groups' folders are removed from your disk only. Their work is
rem  still in git, and "git pull" keeps working as normal, but no longer
rem  downloads other groups' files.
rem ---------------------------------------------------------------------------

cd /d "%~dp0"
set "STUDENT=Content/02_StudentWork"

where git >nul 2>&1 || (
    echo Git was not found. Install Git for Windows and try again.
    goto :fail
)
git rev-parse --is-inside-work-tree >nul 2>&1 || (
    echo This folder is not a git clone of the project.
    goto :fail
)

rem Unreal keeps files open, and Windows will not let git delete open files.
tasklist /fi "imagename eq UnrealEditor.exe" 2>nul | find /i "UnrealEditor.exe" >nul && (
    echo Unreal Editor is running. Save your work, close Unreal, then run this again.
    goto :fail
)

set "GROUP=%~1"
if not defined GROUP set /p "GROUP=Enter your group number, or FULL to show all groups: "
if not defined GROUP goto :fail

if /i "%GROUP%"=="FULL" (
    git sparse-checkout disable || goto :fail
    echo.
    echo All group folders are visible again.
    goto :done
)

echo %GROUP%| findstr /r "^[0-9][0-9]*$" >nul || (
    echo "%GROUP%" is not a group number.
    goto :fail
)

set "MINE=%STUDENT%/Group%GROUP%"
for /f %%i in ('git ls-tree -d --name-only HEAD "%MINE%"') do set "FOUND=1"
if not defined FOUND (
    echo There is no folder for Group %GROUP%. Available groups:
    for /f "delims=" %%d in ('git ls-tree -d --name-only HEAD "%STUDENT%/" ^| findstr /r /c:"/Group[0-9]"') do echo    %%~nxd
    goto :fail
)

rem Redirect before "echo" so no trailing spaces end up in the patterns.
set "PATTERNS=%TEMP%\sparse-group-%RANDOM%.txt"
 >"%PATTERNS%" echo /*
>>"%PATTERNS%" echo !/%STUDENT%/Group*/
>>"%PATTERNS%" echo /%MINE%/
>>"%PATTERNS%" echo !/Content/__ExternalActors__/02_StudentWork/Group*/
>>"%PATTERNS%" echo /Content/__ExternalActors__/02_StudentWork/Group%GROUP%/
>>"%PATTERNS%" echo !/Content/__ExternalObjects__/02_StudentWork/Group*/
>>"%PATTERNS%" echo /Content/__ExternalObjects__/02_StudentWork/Group%GROUP%/
git sparse-checkout set --no-cone --stdin <"%PATTERNS%"
set "RESULT=%ERRORLEVEL%"
del "%PATTERNS%" >nul 2>&1
if not "%RESULT%"=="0" goto :fail

rem From now on, "git pull" downloads only the files this computer shows.
rem Other groups' files are fetched only if they are needed (e.g. after FULL).
git remote get-url origin >nul 2>&1 && (
    git config remote.origin.promisor true
    git config remote.origin.partialclonefilter blob:none
)
rem After a pull, git normally prints how many lines changed in each file.
rem To count them it must download every changed file, other groups' too.
git config merge.stat false

rem Git reports success even when it had to leave folders behind (files you
rem changed or added there, or files another program has open). Check.
set "LEFT="
for %%r in ("Content\02_StudentWork" "Content\__ExternalActors__\02_StudentWork" "Content\__ExternalObjects__\02_StudentWork") do (
    for /d %%d in ("%%~r\Group*") do if /i not "%%~nxd"=="Group%GROUP%" call :leftover "%%~d"
)
if defined LEFT (
    echo.
    echo These folders from other groups are still on your disk:
    for %%r in ("Content\02_StudentWork" "Content\__ExternalActors__\02_StudentWork" "Content\__ExternalObjects__\02_StudentWork") do (
        for /d %%d in ("%%~r\Group*") do if /i not "%%~nxd"=="Group%GROUP%" echo    %%~d
    )
    echo.
    echo Files in them you have changed or added ^(empty list = none^):
    git status --short -- "Content/02_StudentWork" "Content/__ExternalActors__/02_StudentWork" "Content/__ExternalObjects__/02_StudentWork" | findstr /v /i /c:"/Group%GROUP%/"
    echo.
    echo If any of those files is YOUR work, answer N, move it into your own
    echo group folder, and run this again. Everything else is safe in git.
    set "ANSWER="
    set /p "ANSWER=Delete the other groups' folders from this computer? (Y/N): "
    call :deleteleft
    if errorlevel 1 goto :fail
)

echo.
echo You're set up as Group %GROUP%.
echo Only commit work inside %MINE%
echo (Run this again with FULL to see every group's folder.)
goto :done

:leftover
set "LEFT=1"
exit /b 0

:deleteleft
if /i not "%ANSWER%"=="Y" (
    echo Nothing was deleted.
    exit /b 1
)
for %%r in ("Content\02_StudentWork" "Content\__ExternalActors__\02_StudentWork" "Content\__ExternalObjects__\02_StudentWork") do (
    for /d %%d in ("%%~r\Group*") do if /i not "%%~nxd"=="Group%GROUP%" rd /s /q "%%~d"
)
git sparse-checkout reapply
set "STILL="
for %%r in ("Content\02_StudentWork" "Content\__ExternalActors__\02_StudentWork" "Content\__ExternalObjects__\02_StudentWork") do (
    for /d %%d in ("%%~r\Group*") do if /i not "%%~nxd"=="Group%GROUP%" (
        set "STILL=1"
        echo Could not delete %%~d
    )
)
if defined STILL (
    echo Another program has files open there. Close Unreal, Dropbox/OneDrive
    echo and File Explorer windows in this folder, or restart the computer,
    echo then run this again.
    exit /b 1
)
exit /b 0

:fail
echo.
echo Setup did not complete.
if "%~1"=="" pause
exit /b 1

:done
if "%~1"=="" pause
exit /b 0
