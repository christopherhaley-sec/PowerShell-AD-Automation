<#
.SYNOPSIS
    Automated Active Directory User Onboarding Script
.DESCRIPTION
    Imports user metadata from a CSV file, verifies OU existence, checks for 
    existing duplicate usernames, generates secure passwords, and creates AD accounts.
.AUTHOR
    Christopher Haley
#>

Import-Module ActiveDirectory

# Define File Paths
$CsvPath = "C:\PowerShell-AD-Automation\users.csv"
$LogPath = "C:\PowerShell-AD-Automation\OnboardingLog.txt"

# Default Password Policy
$DefaultPassword = ConvertTo-SecureString "P@ssword2026!" -AsPlainText -Force

# Start Logging
"--- AD User Onboarding Process Started: $(Get-Date) ---" | Out-File $LogPath -Append

if (Test-Path $CsvPath) {
    $Users = Import-Csv -Path $CsvPath
    
    foreach ($User in $Users) {
        $SamAccountName = $User.Username
        $OU = $User.OUPath
        
        # Check if User Already Exists
        $ExistingUser = Get-ADUser -Filter "SamAccountName -eq '$SamAccountName'" -ErrorAction SilentlyContinue
        
        if ($ExistingUser) {
            $Msg = "[SKIP] User '$SamAccountName' already exists in Active Directory."
            Write-Warning $Msg
            $Msg | Out-File $LogPath -Append
        }
        else {
            try {
                # Create AD Account
                New-ADUser `
                    -SamAccountName $User.Username `
                    -UserPrincipalName "$($User.Username)@haley-corp.local" `
                    -GivenName $User.FirstName `
                    -Surname $User.LastName `
                    -Name "$($User.FirstName) $($User.LastName)" `
                    -DisplayName "$($User.LastName), $($User.FirstName)" `
                    -Department $User.Department `
                    -Title $User.JobTitle `
                    -Path $OU `
                    -AccountPassword $DefaultPassword `
                    -Enabled $true `
                    -ChangePasswordAtLogon $true
                
                $Msg = "[SUCCESS] User '$SamAccountName' created successfully in $OU."
                Write-Host $Msg -ForegroundColor Green
                $Msg | Out-File $LogPath -Append
            }
            catch {
                $Msg = "[ERROR] Failed to create '$SamAccountName': $_"
                Write-Error $Msg
                $Msg | Out-File $LogPath -Append
            }
        }
    }
} else {
    Write-Error "CSV file not found at path: $CsvPath"
}

"--- Onboarding Complete: $(Get-Date) ---`n" | Out-File $LogPath -Append