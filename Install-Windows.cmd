@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0" || goto failed
echo Collage Office Records - Windows Docker setup
echo [1/6] Checking Docker Desktop and Compose
if not exist "compose.yaml" goto extract
if not exist "web\Dockerfile" goto extract
docker context show
if errorlevel 1 goto failed
docker compose version
if errorlevel 1 goto failed
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; if($env:DOCKER_HOST){throw 'DOCKER_HOST override detected. Select the local Docker Desktop context first.'}; $context=(docker context inspect | ConvertFrom-Json); if($LASTEXITCODE -ne 0 -or $context[0].Endpoints.docker.Host -notlike 'npipe://*'){throw 'Expected a local Docker Desktop named pipe.'}; $os=docker info --format '{{.OSType}}'; if($LASTEXITCODE -ne 0 -or $os -ne 'linux'){throw 'Start Docker Desktop using Linux containers.'}"
if errorlevel 1 goto failed
echo [2/6] Checking Collage Office Records settings
set "COLLEGE_STATE=%LOCALAPPDATA%\CollegeOfficeV1"
set "ENVFILE=%COLLEGE_STATE%\office.env"
if exist "%ENVFILE%" goto validate
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $vol=docker volume ls --filter name=collegeoffice1_data -q; if($LASTEXITCODE -ne 0 -or $vol){throw 'Could not confirm a fresh database. Check for an existing office.env before continuing.'}; $dir=Join-Path $env:COLLEGE_STATE 'backups'; [void][IO.Directory]::CreateDirectory($dir); $rng=[Security.Cryptography.RandomNumberGenerator]::Create(); $lines=foreach($name in 'ROOT_PASSWORD','OFFICE_KEY','DB_PASSWORD','VAULT_KEY'){ $n=48; if($name -eq 'VAULT_KEY'){$n=32}; $b=New-Object byte[] $n; $rng.GetBytes($b); $name+'='+[Convert]::ToBase64String($b).Replace('+','-').Replace('/','_') }; $lines+=('BACKUP_DIR='+$dir.Replace([char]92,[char]47)); [IO.File]::WriteAllLines($env:ENVFILE,[string[]]$lines)"
if errorlevel 1 goto failed
:validate
echo [3/6] Validating compose.yaml without printing passwords
docker compose -p collegeoffice1 --env-file "%ENVFILE%" -f compose.yaml config --quiet
if errorlevel 1 goto failed
if "%~1"=="--stop" goto stop
if "%~1"=="--backup" goto backup
if "%~1"=="--start" goto startapp
if "%~1"=="--faculty" goto faculty
if not "%~1"=="--update" goto build
docker compose -p collegeoffice1 --env-file "%ENVFILE%" -f compose.yaml exec -T vault python manage.py vault now
if errorlevel 1 goto failed
:build
echo [4/6] Building the application. First download may take several minutes.
docker compose --progress plain -p collegeoffice1 --env-file "%ENVFILE%" -f compose.yaml build web vault
if errorlevel 1 goto failed
:startapp
echo [5/6] Starting PostgreSQL, Collage Office Records and backup service
docker compose -p collegeoffice1 --env-file "%ENVFILE%" -f compose.yaml up -d --no-build --wait --wait-timeout 300
if errorlevel 1 goto logs
echo [6/6] Checking the local web service and administrator
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $res=Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:8790/health/' -TimeoutSec 15; if($res.StatusCode -ne 200){throw 'Unexpected application response'}"
if errorlevel 1 goto logs
docker compose -p collegeoffice1 --env-file "%ENVFILE%" -f compose.yaml exec web python manage.py staff
if errorlevel 1 goto failed
echo Ready at http://127.0.0.1:8790/
start "" "http://127.0.0.1:8790/"
pause
exit /b 0
:faculty
docker compose -p collegeoffice1 --env-file "%ENVFILE%" -f compose.yaml exec web python manage.py staff --faculty
exit /b %errorlevel%
:stop
docker compose -p collegeoffice1 --env-file "%ENVFILE%" -f compose.yaml stop
exit /b %errorlevel%
:backup
docker compose -p collegeoffice1 --env-file "%ENVFILE%" -f compose.yaml exec -T vault python manage.py vault now
exit /b %errorlevel%
:logs
docker compose -p collegeoffice1 --env-file "%ENVFILE%" -f compose.yaml ps -a
docker compose -p collegeoffice1 --env-file "%ENVFILE%" -f compose.yaml logs --tail 12 db web vault
goto failed
:extract
echo Extract the entire ZIP first. Run Install-Windows.cmd next to compose.yaml.
:failed
echo Setup stopped. Check the first error above. Do not share office.env or passwords.
pause
exit /b 1
