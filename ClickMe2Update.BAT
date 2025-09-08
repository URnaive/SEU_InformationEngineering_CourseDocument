@echo off
git add .
set /p msg=请输入本次提交说明（不填则使用默认）:
if "%msg%"=="" (
  set msg=自动提交：%date% %time%
)
git commit -m "%msg%"
git push
pause