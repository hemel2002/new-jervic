@echo off
setlocal enabledelayedexpansion
title MARK XXXIX - JARVIS Windows Setup Wizard

echo =====================================================================
echo                MARK XXXIX - JARVIS Windows Setup Wizard              
echo =====================================================================
echo.
echo This script will set up the JARVIS assistant on your Windows PC.
echo.

:: 1. Check if Python is installed
echo [1/4] Checking for Python installation...
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Python was not found in your PATH or is not installed.
    echo.
    echo -----------------------------------------------------------------
    echo Option A: Auto-install Python 3.12 via Windows Package Manager (winget)
    echo Option B: Download and install Python manually from python.org
    echo -----------------------------------------------------------------
    echo.
    set /p install_opt="Would you like to try auto-installing (A) or download manually (M)? [A/M]: "
    
    if /i "!install_opt!"=="A" (
        echo [i] Running winget to install Python 3.12...
        winget install --id Python.Python.3.12 --exact --silent --accept-source-agreements --accept-package-agreements
        if !errorlevel! equ 0 (
            echo.
            echo [^/] Python installed successfully!
            echo [IMPORTANT] Windows requires you to close this Command Prompt window
            echo             and open a new one for Python to work in your PATH.
            echo             Please reopen this setup script in a new Command Prompt.
            echo.
            pause
            exit /b 0
        ) else (
            echo [X] Auto-install failed or winget is not available on your system.
        )
    )
    
    echo.
    echo [i] Opening browser to Python download page...
    echo [IMPORTANT] When installing Python, make sure to check the box that says:
    echo             "Add python.exe to PATH" at the bottom of the installer window!
    echo.
    start "" "https://www.python.org/downloads/"
    echo After installing Python, please restart this Command Prompt and run setup.bat again.
    pause
    exit /b 1
)

:: Get Python version
for /f "tokens=2" %%v in ('python --version') do set py_ver=%%v
echo [^/] Python %py_ver% detected.

:: 2. Create Virtual Environment
echo.
echo [2/4] Setting up Python Virtual Environment (venv)...
if not exist venv (
    python -m venv venv
    if !errorlevel! neq 0 (
        echo [X] Failed to create virtual environment. Make sure you have permission to write to this folder.
        pause
        exit /b 1
    )
    echo [^/] Virtual environment created.
) else (
    echo [^/] Virtual environment already exists.
)

:: 3. Install Requirements
echo.
echo [3/4] Installing dependencies from requirements.txt...
call venv\Scripts\activate.bat
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
if !errorlevel! neq 0 (
    echo [X] Dependency installation failed.
    pause
    exit /b 1
)
echo [^/] Dependencies installed successfully.

:: Install Playwright browsers for web control tools
echo.
echo [i] Pre-installing Playwright browser binaries...
call venv\Scripts\playwright install chromium
if !errorlevel! neq 0 (
    echo [!] Note: Playwright browser installation skipped or failed.
    echo     Web control actions may not function.
) else (
    echo [^/] Playwright browsers installed.
)

:: 4. Configure API Keys
echo.
echo [4/4] Configuring API Keys...
if not exist config mkdir config
if not exist config\api_keys.json (
    echo Let's create your configuration file.
    echo.
    set /p gemini_key="Enter your Gemini API Key: "
    set /p openrouter_key="Enter your OpenRouter API Key (Optional - press Enter to skip): "
    
    (
        echo {
        echo     "gemini_api_key": "!gemini_key!",
        echo     "openrouter_api_key": "!openrouter_key!",
        echo     "os_system": "windows"
        echo }
    ) > config\api_keys.json
    echo [^/] API keys saved to config\api_keys.json
) else (
    echo [^/] API keys are already configured in config\api_keys.json.
)

:: Create run.bat shortcut
if not exist run.bat (
    (
        echo @echo off
        echo call venv\Scripts\activate.bat
        echo python main.py
        echo pause
    ) > run.bat
    echo [^/] Created run.bat shortcut in this directory.
)

echo.
echo =====================================================================
echo                JARVIS Setup Completed Successfully!                  
echo =====================================================================
echo.
echo You can now start the assistant by double-clicking "run.bat"
echo or typing "run" in the Command Prompt.
echo.
pause
