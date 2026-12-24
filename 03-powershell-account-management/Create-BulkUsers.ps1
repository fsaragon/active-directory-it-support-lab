# Creates Active Directory users from a CSV file and adds each one to a department group.
# Prompts for a temporary password and stops on the first error.

Import-Module ActiveDirectory

$CsvPath = "C:\Lab03\bulk-users.csv"
$DefaultPassword = Read-Host "Enter temporary lab password" -AsSecureString
$Users = Import-Csv $CsvPath

foreach ($User in $Users) {
    $OUPath = "OU=$($User.Department),OU=Departments,OU=Company,DC=corp,DC=local"

    $UserProperties = @{
        Name                  = "$($User.FirstName) $($User.LastName)"
        GivenName             = $User.FirstName
        Surname               = $User.LastName
        SamAccountName        = $User.Username
        UserPrincipalName     = "$($User.Username)@corp.local"
        Path                  = $OUPath
        AccountPassword       = $DefaultPassword
        Enabled               = $true
        ChangePasswordAtLogon = $true
    }

    $NewUser = New-ADUser @UserProperties -PassThru -ErrorAction Stop
    Add-ADGroupMember -Identity $User.GroupName -Members $NewUser -ErrorAction Stop
}
