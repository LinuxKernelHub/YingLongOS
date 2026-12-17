@echo off
chcp 936 >nul
title 应龙镜像 - 分片合并并解压
setlocal enabledelayedexpansion

rem ============================================================
rem  脚本：只需把本 BAT、7z.exe 与 .7z.001~.268 放同一目录
rem  运行后自动：合并分片 -> 校验大小 -> 解压到本目录 -> 清理临时合并文件
rem ============================================================

set "DIR=%~dp0"
set "OUT=%DIR:~0,-1%"
set "SEVEN=%DIR%7z.exe"
set "BASE=YingLong-20261217.7z"
set "MERGED=%DIR%%BASE%"
set "FIRST=%DIR%%BASE%.001"
set "EXPECT=1400916843"

echo ==========================================
echo    应龙镜像 - 分片合并并解压
echo ==========================================
echo.

if not exist "%SEVEN%" (
  echo [错误] 同目录下找不到 7z.exe
  echo        请确认 7z.exe 与本 BAT 放在同一个目录
  echo.
  pause
  exit /b 1
)
if not exist "%FIRST%" (
  echo [错误] 找不到首个分片: %FIRST%
  echo        请确认所有 .7z.001 ~ .7z.268 分片都放在本 BAT 同目录
  echo.
  pause
  exit /b 1
)

set /a CNT=0
for %%F in ("%DIR%%BASE%.*") do set /a CNT+=1
echo 分片数量 : !CNT! 个 (应为 268)
if not "!CNT!"=="268" (
  echo [错误] 分片数量不对，可能缺失或被重复下载，已中止
  echo.
  pause
  exit /b 1
)

echo 工作目录 : %OUT%
echo.

echo [1/2] 正在合并分片 -^> %BASE% ...
if exist "%MERGED%" del /f /q "%MERGED%"
copy /b "%DIR%%BASE%.*" "%MERGED%" >nul
if errorlevel 1 (
  echo [错误] 合并失败，磁盘空间不足或分片被占用
  echo.
  pause
  exit /b 1
)

for %%A in ("%MERGED%") do set "SIZE=%%~zA"
echo       合并完成，大小 = !SIZE! 字节
if not "!SIZE!"=="%EXPECT%" (
  echo [错误] 合并后大小异常，应为 %EXPECT% 字节
  echo        分片可能在下载过程中损坏，请重新获取
  del /f /q "%MERGED%" >nul 2>nul
  echo.
  pause
  exit /b 1
)

echo.
echo [2/2] 正在解压到本目录，请稍候（约 1.5GB，需 1~3 分钟）...
"%SEVEN%" x "%MERGED%" -o"%OUT%" -y -aoa -bsp1
if errorlevel 1 (
  echo.
  echo [错误] 解压失败，请检查磁盘剩余空间（建议预留 3GB 以上）
  echo        临时文件保留为 %BASE%，排查后可直接手动再次解压
  echo.
  pause
  exit /b 1
)

del /f /q "%MERGED%" >nul 2>nul
echo.
echo ==========================================
echo   [完成] 合并与解压全部成功！
echo   输出目录: %OUT%
echo   临时合并文件 %BASE% 已自动删除
echo ==========================================
echo.
pause
exit /b 0
