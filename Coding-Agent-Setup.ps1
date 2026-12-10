<# 
================================================================================================================
Name:     Coding-Agent-Setup.ps1
Subject:  This script will breeze you through the setup of GenAI.mil API key + PI coding Agent + Deep-Wiki Skill
Author:   Joshua Dean
================================================================================================================
#>
$ErrorActionPreference = "Stop"


#Configuration
$RepoRoot             = $PSScriptRoot

$PiBin                = Join-Path $HOME ".pi\agent\bin"
$PiCmd                = Join-Path $PiBin "pi.cmd"
$PiConfigDir          = Join-Path $HOME ".pi\agent"
$PiSkillsDir          = Join-Path $HOME ".pi\agent\skills"

$UserPath             = [Environment]::GetEnvironmentVariable("Path", "User")
$PathEntries          = @($UserPath -split ";" | Where-Object { $_ -and $_.Trim() })



$ModelsTemplatePath    = Join-Path $RepoRoot "template-models.json"
$PiModelsPath         = Join-Path $PiConfigDir "models.json"

$SettingsTemplatePath = Join-Path $RepoRoot "template-settings.json"
$PiSettingsPath       = Join-Path $PiConfigDir "settings.json"

$gitName = git config --global user.name 2>$null
$gitEmail = git config --global user.email 2>$null

$DeepWikiDir          = Join-Path $PiSkillsDir "deep-wiki"




Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  Dev AI Agent Setup (Pi + GenAI.mil API + Deep Wiki)" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

Write-Host "Installing then verifying Pi Coding Agent" -ForegroundColor Red
## This command will find the installed PI directory and then permentaly add it to the PowerShell PATH for future use on this specific VM
# Pi installation directory
# Confirm Pi is installed if it isnt it will install

if (-not (Test-Path $PiCmd)) {
    Write-Host "Pi was not found at installing now:"
    powershell -c "irm https://pi.dev/install.ps1 | iex"
}
else {
    Write-Host "Pi is already installed at: $PiCmd"
}

if (-not (Test-Path -LiteralPath $PiCmd)) {
    throw "Pi executable was not found at expected location: $PiCmd"
}


# Add Pi folder to the current PowerShell session PATH
if (($env:Path -split ";") -notcontains $PiBin) {
    $env:Path = "$PiBin;$env:Path"
    Write-Host "Added Pi to current PowerShell session PATH."
}

# Add Pi folder permanently to the user's PATH
if ($PathEntries -notcontains $PiBin) {
    $NewUserPath = ($PathEntries + $PiBin) -join ";"
    [Environment]::SetEnvironmentVariable("Path", $NewUserPath, "User")
    Write-Host "Added Pi to the permanent user PATH: $PiBin" -ForegroundColor Green
}
else {
    Write-Host "Pi is already in the permanent user PATH." -ForegroundColor Yellow
}


# Verify Pi works in the current session
pi --version
Write-Host "Pi is installed and configured." -ForegroundColor Green




# ------------------------------------------------------------------
# 3. Capture GenAI.mil API Key (Session-Only)
# ------------------------------------------------------------------

Write-Host "    Enter your GenAI.mil or Other API key." -ForegroundColor Yellow
Write-Host "    It is stored ONLY in `$env:API_KEY for this terminal session" -ForegroundColor Red
Write-Host "    and will NEVER be written to disk, scripts, or models.json." -ForegroundColor Red

$SecureKey = Read-Host "API key" -AsSecureString
$BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureKey)

try {
    $env:API_KEY = [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($BSTR).Trim()
}
finally {
    [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($BSTR)
}

if ([string]::IsNullOrWhiteSpace($env:API_KEY)) {
    throw "No API key was entered"
}

# ------------------------------------------------------------------
# 4. Copy Pi Configuration Templates (models.json & settings.json)
# ------------------------------------------------------------------
New-Item -ItemType Directory -Force -Path $PiConfigDir | Out-Null

if  (Test-Path $ModelsTemplatePath){
Write-Host "Deploying Models configuration files to $PiConfigDir"


Copy-Item -LiteralPath $ModelsTemplatePath -Destination $PiModelsPath -Force
if (-not (Test-Path -LiteralPath $PiModelsPath)) {
    throw "Failed to create Pi models configuration: $PiModelsPath"
}
Write-Host "Deployed models.json: $PiModelsPath" -ForegroundColor Green
}
else{
    Write-Host "template-models.json not found! Copy example-models.json to template-models.json or drop in your team's config file" -ForegroundColor Yellow -BackgroundColor Red
    Read-Host "Hit Enter to Continue"
}

if (Test-Path $SettingsTemplatePath){
Copy-Item -LiteralPath $SettingsTemplatePath -Destination $PiSettingsPath -Force
if (-not (Test-Path -LiteralPath $PiSettingsPath)) {
    throw "Failed to create Pi settings configuration: $PiSettingsPath"
}

Write-Host "Deployed settings.json: $PiSettingsPath" -ForegroundColor Green
}
else{
    Write-Host "template-settings.json not found! Copy example-settings.json to template-settings.json or drop in your team's config file" -ForegroundColor Yellow -BackgroundColor Red
    Read-Host "Hit Enter to Continue"
}


# ------------------------------------------------------------------
# 5. Install / Update Deep Wiki Skill
# ------------------------------------------------------------------

New-Item -ItemType Directory -Force -Path $PiSkillsDir | Out-Null
## Verify the Skills directory was created
if (-not (Test-Path -LiteralPath $PiSkillsDir)) {
    throw "Failed to create Pi skills directory: $PiSkillsDir"
}
Write-Host "Skills directory created in Pi directory." -Foreground Green


Write-Host "Updating git config:" -Foreground Yellow


 
   if ([string]::IsNullOrWhiteSpace($gitName)) {
       $gitName = (Read-Host "Type in your git --global user.name").Trim()
       if ($gitName) { git config --global user.name $gitName }
   }

   
   if ([string]::IsNullOrWhiteSpace($gitEmail)) {
       $gitEmail = (Read-Host "Type in your git --global user.email").Trim()
       if ($gitEmail) { git config --global user.email $gitEmail }
   }

   git config --global core.longpaths true


Write-Host "Cloning Deep-Wiki Repo to skills Directory:" -Foreground Yellow

if (-not (Test-Path -LiteralPath $DeepWikiDir)) {
       Write-Host "Cloning Deep-Wiki into $DeepWikiDir..." -ForegroundColor Yellow
       git clone https://github.com/amb007/deep-wiki.git $DeepWikiDir
       Write-Host "Deep-Wiki cloned to Pi skills directory!" -ForegroundColor Green
   }
   else {
       Write-Host "Deep-Wiki is already installed at: $DeepWikiDir" -ForegroundColor Green
   }
Write-Host "Deep-Wiki Github is inside the Pi Skills directory!" -Foreground Green


Write-Host "`n============================================================" -ForegroundColor Green
Write-Host "  Setup Complete!" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
Write-Host "Next steps:" -ForegroundColor White
Write-Host "  1. Move into a cloned code repository:" -ForegroundColor White
Write-Host "       Set-Location <PATH_TO_YOUR_REPO>" -ForegroundColor Gray
Write-Host "  2. Launch Pi Coding Agent:" -ForegroundColor White
Write-Host "       pi" -ForegroundColor Gray
Write-Host "  3. Switch models inside Pi if desired:" -ForegroundColor White
Write-Host "       /model" -ForegroundColor Gray
Write-Host "  4. Use Deep Wiki for documentation or codebase research:" -ForegroundColor White
Write-Host "       /skill:deep-wiki" -ForegroundColor Gray
Write-Host ""
Read-Host "Press Enter to Exit Script"


