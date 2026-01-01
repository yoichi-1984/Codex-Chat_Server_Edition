@echo off
setlocal enabledelayedexpansion

rem ====== 設定: ローカル環境に合わせて書き換えてください ======

rem 1. 秘密鍵ファイルのパス (絶対パス推奨)
set "ENV_FILE=C:\api\secrets\apikey.env"

rem 2. プロキシ設定 (不要なら空にする)
rem set "HTTP_PROXY= "
rem set "HTTPS_PROXY= "
set "HTTP_PROXY="
set "HTTPS_PROXY="

rem 3. 起動ポート (ローカル開発用)
set "STREAMLIT_SERVER_PORT=8501"
set "STREAMLIT_SERVER_ADDRESS=127.0.0.1"

rem ========================================================

rem カレントディレクトリをプロジェクトルートへ移動
pushd "%~dp0"

rem 仮想環境のアクティベート (必要に応じてパスを調整してください)
rem すでにアクティベート済みのターミナルで実行する場合はコメントアウト可
if exist "env\Scripts\activate.bat" (
    call "env\Scripts\activate.bat"
) else (
    echo [INFO] venv not found inside project. Assuming global python or pre-activated env.
)

rem 秘密鍵ファイルの読み込みテスト
if exist "%ENV_FILE%" (
    echo [INFO] Loading secret keys from "%ENV_FILE%" ...
    call :load_env "%ENV_FILE%"
) else (
    echo [ERROR] Secret env file not found at "%ENV_FILE%"
    echo Please create the file or update the path in local_run.bat
    pause
    exit /b 1
)

rem 起動
echo [INFO] Starting Codex-Chat-SE (Local Mode)...
streamlit run src\codex_chat_se\main.py
pause
exit /b 0

:load_env
rem KEY=VALUE 形式を環境変数へ読み込むサブルーチン
for /f "usebackq tokens=1* delims== eol=#" %%A in ("%~1") do (
    set "KEY=%%A"
    set "VALUE=%%B"
    for /f "tokens=* delims= " %%K in ("!KEY!") do set "KEY=%%K"
    for /f "tokens=* delims= " %%V in ("!VALUE!") do set "VALUE=%%V"
    if not "!KEY!"=="" set "!KEY!=!VALUE!"
)
exit /b 0
