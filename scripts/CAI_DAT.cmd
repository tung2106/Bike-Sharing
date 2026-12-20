@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Bike Rental - Cai dat
set "RC=1"
set "VENV=website\.venv"
set "PY=website\.venv\Scripts\python.exe"
set "PYTHONHOME="
set "PYTHONPATH="
set "OMP_NUM_THREADS=4"
set "CHECK=import sys, struct; sys.exit(0 if sys.version_info[:2] in ((3,12),(3,13)) and struct.calcsize('P') == 8 else 1)"

pushd "%~dp0.." || exit /b 1
echo [1/3] Kiem tra Python va moi truong cua Bike Rental...
if not exist "website\requirements.txt" goto incomplete
if not exist "website\app.py" goto incomplete
if not exist "data\raw\hour.csv" goto incomplete
if exist "%PY%" goto verify
if exist "%VENV%" goto broken

py -3.12 -c "%CHECK%" >nul 2>&1
if not errorlevel 1 goto py312
py -3.13 -c "%CHECK%" >nul 2>&1
if not errorlevel 1 goto py313
python -c "%CHECK%" >nul 2>&1
if errorlevel 1 goto missing
python -m venv "%VENV%"
goto created

:py312
py -3.12 -m venv "%VENV%"
goto created

:py313
py -3.13 -m venv "%VENV%"
:created
if errorlevel 1 goto broken

:verify
"%PY%" -c "%CHECK%" >nul 2>&1
if errorlevel 1 goto broken
"%PY%" -c "import sys; sys.exit(sys.prefix == sys.base_prefix)" >nul 2>&1
if errorlevel 1 goto broken
"%PY%" --version
echo [2/3] Cai thu vien vao website\.venv...
"%PY%" -m pip install --disable-pip-version-check --only-binary=:all: -r "website\requirements.txt"
if errorlevel 1 goto packages
"%PY%" -m pip check
if errorlevel 1 goto packages

echo [3/3] Kiem tra website, du lieu va mo hinh HGB 400 vong...
"%PY%" -B -m unittest discover -s website/tests -p "test_*.py"
if errorlevel 1 goto checks
echo.
echo Cai dat thanh cong. Mo scripts\MO_WEBSITE.cmd de chay Bike Rental.
echo Dia chi sau khi mo: http://127.0.0.1:8002/
set "RC=0"
goto done

:missing
echo Can Python 3.12 hoac 3.13 ban 64-bit.
echo Tai Python tu https://www.python.org/downloads/windows/ va chon Add Python to PATH.
echo Sau do dong cua so nay va chay lai CAI_DAT.cmd.
goto done

:incomplete
echo Thieu tep du an. Hay clone hoac giai nen toan bo du an truoc khi cai.
goto done

:broken
echo Khong dung duoc website\.venv. Kiem tra Python 3.12 hoac 3.13 ban 64-bit.
echo Hay dong website, doi ten thu muc website\.venv cu neu co va chay lai.
goto done

:packages
echo Cai thu vien that bai. Kiem tra Internet va thong bao pip o tren roi thu lai.
goto done

:checks
echo Kiem thu that bai. Kiem tra loi o tren va cac thu muc data, experiments, website.
:done
popd
if /i not "%~1"=="--no-pause" pause
exit /b %RC%
