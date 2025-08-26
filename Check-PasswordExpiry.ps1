<#
.SYNOPSIS
    PowerShell script to check user password expiration status

.DESCRIPTION
    This script can check password expiration status for local users or Active Directory users
    Supports querying single user or all users

.PARAMETER UserName
    Specify the username to query, if not specified, query all users

.PARAMETER Domain
    Specify whether to query Active Directory users (default is local users)

.EXAMPLE
    .\Check-PasswordExpiry.ps1
    Query password expiration status for all local users

.EXAMPLE
    .\Check-PasswordExpiry.ps1 -UserName "john"
    Query password expiration status for specific user john

.EXAMPLE
    .\Check-PasswordExpiry.ps1 -Domain
    Query password expiration status for all Active Directory users
#>

param(
    [Parameter(Mandatory=$false)]
    [string]$UserName,
    
    [Parameter(Mandatory=$false)]
    [switch]$Domain
)

# Function: Format output results
function Format-PasswordInfo {
    param(
        [string]$User,
        [datetime]$LastSet,
        [datetime]$Expires,
        [bool]$NeverExpires,
        [int]$DaysUntilExpiry
    )
    
    $status = if ($NeverExpires) {
        "Never Expires"
    } elseif ($DaysUntilExpiry -lt 0) {
        "Expired"
    } elseif ($DaysUntilExpiry -eq 0) {
        "Expires Today"
    } elseif ($DaysUntilExpiry -le 7) {
        "Expires Soon"
    } else {
        "Normal"
    }
    
    [PSCustomObject]@{
        'UserName' = $User
        'PasswordLastSet' = $LastSet.ToString("yyyy-MM-dd HH:mm:ss")
        'PasswordExpires' = if ($NeverExpires) { "Never" } else { $Expires.ToString("yyyy-MM-dd HH:mm:ss") }
        'DaysRemaining' = if ($NeverExpires) { "N/A" } else { $DaysUntilExpiry }
        'Status' = $status
    }
}

# Function: Query local user password information
function Get-LocalUserPasswordInfo {
    param([string]$UserName)
    
    try {
        if ($UserName) {
            $users = Get-LocalUser -Name $UserName -ErrorAction Stop
        } else {
            $users = Get-LocalUser | Where-Object { $_.Enabled -eq $true }
        }
        
        $results = @()
        foreach ($user in $users) {
            try {
                # Get user detailed information
                $userInfo = Get-LocalUser -Name $user.Name
                
                # Calculate password expiration information
                $passwordLastSet = $userInfo.PasswordLastSet
                $passwordNeverExpires = $userInfo.PasswordNeverExpires
                
                if ($passwordNeverExpires -or !$passwordLastSet) {
                    $passwordExpires = [datetime]::MaxValue
                    $daysUntilExpiry = [int]::MaxValue
                    $neverExpires = $true
                } else {
                    # Get maximum password age from local security policy
                    $maxPasswordAge = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\Netlogon\Parameters" -Name MaximumPasswordAge -ErrorAction SilentlyContinue).MaximumPasswordAge
                    if (!$maxPasswordAge -or $maxPasswordAge -eq 0) {
                        $maxPasswordAge = 42 # Default 42 days
                    }
                    
                    $passwordExpires = $passwordLastSet.AddDays($maxPasswordAge)
                    $daysUntilExpiry = [math]::Floor(($passwordExpires - (Get-Date)).TotalDays)
                    $neverExpires = $false
                }
                
                $results += Format-PasswordInfo -User $user.Name -LastSet $passwordLastSet -Expires $passwordExpires -NeverExpires $neverExpires -DaysUntilExpiry $daysUntilExpiry
                
            } catch {
                Write-Warning "Cannot get password information for user $($user.Name): $($_.Exception.Message)"
            }
        }
        
        return $results
        
    } catch {
        Write-Error "Error querying local users: $($_.Exception.Message)"
        return $null
    }
}

# Function: Query Active Directory user password information
function Get-ADUserPasswordInfo {
    param([string]$UserName)
    
    try {
        # Check if Active Directory module is available
        if (!(Get-Module -ListAvailable -Name ActiveDirectory)) {
            Write-Error "Active Directory PowerShell module not installed. Please install RSAT tools."
            return $null
        }
        
        Import-Module ActiveDirectory -ErrorAction Stop
        
        if ($UserName) {
            $users = Get-ADUser -Identity $UserName -Properties PasswordLastSet, PasswordNeverExpires, msDS-UserPasswordExpiryTimeComputed -ErrorAction Stop
        } else {
            $users = Get-ADUser -Filter {Enabled -eq $true} -Properties PasswordLastSet, PasswordNeverExpires, msDS-UserPasswordExpiryTimeComputed
        }
        
        $results = @()
        foreach ($user in $users) {
            try {
                $passwordLastSet = [datetime]::FromFileTime($user.PasswordLastSet)
                $passwordNeverExpires = $user.PasswordNeverExpires
                
                if ($passwordNeverExpires) {
                    $passwordExpires = [datetime]::MaxValue
                    $daysUntilExpiry = [int]::MaxValue
                    $neverExpires = $true
                } else {
                    $passwordExpires = [datetime]::FromFileTime($user."msDS-UserPasswordExpiryTimeComputed")
                    $daysUntilExpiry = [math]::Floor(($passwordExpires - (Get-Date)).TotalDays)
                    $neverExpires = $false
                }
                
                $results += Format-PasswordInfo -User $user.SamAccountName -LastSet $passwordLastSet -Expires $passwordExpires -NeverExpires $neverExpires -DaysUntilExpiry $daysUntilExpiry
                
            } catch {
                Write-Warning "Cannot get password information for user $($user.SamAccountName): $($_.Exception.Message)"
            }
        }
        
        return $results
        
    } catch {
        Write-Error "Error querying Active Directory users: $($_.Exception.Message)"
        return $null
    }
}

# Main program logic
Write-Host "=== User Password Expiration Status Check ===" -ForegroundColor Green
Write-Host ""

if ($Domain) {
    Write-Host "Querying Active Directory users..." -ForegroundColor Yellow
    $results = Get-ADUserPasswordInfo -UserName $UserName
} else {
    Write-Host "Querying local users..." -ForegroundColor Yellow
    $results = Get-LocalUserPasswordInfo -UserName $UserName
}

if ($results) {
    Write-Host ""
    $results | Format-Table -AutoSize
    
    # Statistics
    $totalUsers = $results.Count
    $expiredUsers = ($results | Where-Object { $_.Status -eq "Expired" }).Count
    $expiringUsers = ($results | Where-Object { $_.Status -eq "Expires Soon" -or $_.Status -eq "Expires Today" }).Count
    $neverExpireUsers = ($results | Where-Object { $_.Status -eq "Never Expires" }).Count
    $normalUsers = $totalUsers - $expiredUsers - $expiringUsers - $neverExpireUsers
    
    Write-Host ""
    Write-Host "=== Statistics ===" -ForegroundColor Green
    Write-Host "Total Users: $totalUsers" -ForegroundColor White
    Write-Host "Expired: $expiredUsers" -ForegroundColor Red
    Write-Host "Expiring Soon: $expiringUsers" -ForegroundColor Yellow
    Write-Host "Never Expires: $neverExpireUsers" -ForegroundColor Cyan
    Write-Host "Normal: $normalUsers" -ForegroundColor Green
    
    # Show warning if there are expired or expiring users
    if ($expiredUsers -gt 0 -or $expiringUsers -gt 0) {
        Write-Host ""
        Write-Host "WARNING: Some user passwords have expired or will expire soon!" -ForegroundColor Red
    }
} else {
    Write-Host "No users found or query failed." -ForegroundColor Red
}

Write-Host ""
Write-Host "Query completed." -ForegroundColor Green
