@echo off
setlocal
pushd "%~dp0" || exit /b 1

if defined VALHALLA_GODOT_EXE if exist "%VALHALLA_GODOT_EXE%" goto launch
if exist "%~dp0build\Breakwater\Valhalla.exe" if exist "%~dp0build\Breakwater\libterrain.windows.release.x86_64.dll" goto packaged
set "VALHALLA_GODOT_EXE=%~dp0Godot_v4.4.1-stable_win64.exe"
if exist "%VALHALLA_GODOT_EXE%" goto launch
set "VALHALLA_GODOT_EXE=%USERPROFILE%\Downloads\Godot_v4.4.1-stable_win64.exe\Godot_v4.4.1-stable_win64.exe"
if exist "%VALHALLA_GODOT_EXE%" goto launch
for /f "delims=" %%G in ('where Godot_v4.4.1-stable_win64.exe 2^>nul') do if exist "%%G" (
    set "VALHALLA_GODOT_EXE=%%G"
    goto launch
)

echo Godot 4.4.1 was not found. Set VALHALLA_GODOT_EXE to its full executable path.
popd
pause
exit /b 1

:packaged
start "" /d "%~dp0build\Breakwater" "%~dp0build\Breakwater\Valhalla.exe" %*
set "VALHALLA_LAUNCH_STATUS=%ERRORLEVEL%"
popd
exit /b %VALHALLA_LAUNCH_STATUS%

:launch
if not exist ".godot\extension_list.cfg" goto import-assets
if not exist ".godot\imported\Kestrel.glb-*.scn" goto import-assets
:play
start "" "%VALHALLA_GODOT_EXE%" --path "%CD%" --fullscreen --resolution 1920x1080 --rendering-method forward_plus --rendering-driver vulkan %*
set "VALHALLA_LAUNCH_STATUS=%ERRORLEVEL%"
popd
exit /b %VALHALLA_LAUNCH_STATUS%

:import-assets
echo Importing Project Valhalla assets for the first launch...
start "" /wait "%VALHALLA_GODOT_EXE%" --path "%CD%" --rendering-method forward_plus --rendering-driver vulkan --import
if not errorlevel 1 goto play
echo Godot could not finish importing the project.
popd
pause
exit /b 1
