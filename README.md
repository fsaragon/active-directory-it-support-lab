# Active Directory IT Support Lab Series

I built an Active Directory environment using Windows Server 2022 and Windows 11 Pro in Oracle VirtualBox to simulate IT support operations across five departments.

The lab series covers:

| Topic | Skills & Technologies |
|---|---|
| Active Directory Administration | Domain controller deployment, DNS configuration, OUs, security groups |
| Account Management | PowerShell user provisioning, password resets, account unlocks, disabling accounts |
| Desktop Support | Domain join, DNS troubleshooting, Remote Desktop (RDP) |
| Access Control | Group Policy (account lockout), AGDLP, SMB shares, NTFS permissions, file access troubleshooting |

> [!NOTE]
> **Click any lab title below** for step-by-step instructions, annotated screenshots and verification results.

---

## Part 1: Domain & Identity Administration

### 01. [Domain Controller & DNS ➔](01-domain-controller-dns/README.md)

\- Deployed AD DS and DNS on `DC01` with a static IP address. Verified name resolution from Windows 11 using `nslookup`.

<table>
  <tr>
    <th width="51%">AD DS and DNS roles</th>
    <th width="49%">Client DNS lookups</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="51%"><a href="01-domain-controller-dns/screenshots/34-server-manager-ad-ds-dns-roles.png"><img src="01-domain-controller-dns/screenshots/34-server-manager-ad-ds-dns-roles.png" width="100%" alt="Server Manager lists AD DS and DNS under Roles and Server Groups."></a></td>
    <td align="center" valign="middle" width="49%"><a href="01-domain-controller-dns/screenshots/44-client-nslookup-after-fix.png"><img src="01-domain-controller-dns/screenshots/44-client-nslookup-after-fix.png" width="100%" alt="After the DNS cache is cleared, nslookup resolves corp.local and dc01.corp.local to 10.1.10.2."></a></td>
  </tr>
</table>

### 02. [Active Directory Users, Groups & OUs ➔](02-active-directory-users-groups/README.md)

\- Set up organizational units (OUs) for HR, IT, Finance, Sales, and Operations, then manually created an HR account.

<table>
  <tr>
    <th width="50%">Departmental OUs</th>
    <th width="50%">Domain user verification</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="50%"><a href="02-active-directory-users-groups/screenshots/11-department-ous-created.png"><img src="02-active-directory-users-groups/screenshots/11-department-ous-created.png" width="100%" alt="ADUC shows five departmental OUs under Company and Departments."></a></td>
    <td align="center" valign="middle" width="50%"><a href="02-active-directory-users-groups/screenshots/18-net-user-hkim-domain-verification.png"><img src="02-active-directory-users-groups/screenshots/18-net-user-hkim-domain-verification.png" width="100%" alt="The net user hkim /domain command confirms Hana Kim is an active domain account before HR group assignment."></a></td>
  </tr>
</table>

\- Created departmental global security groups and verified Hana Kim’s membership in `HR-Users`.

<table>
  <tr>
    <th width="65%">Departmental security groups</th>
    <th width="35%">HR group membership</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="65%"><a href="02-active-directory-users-groups/screenshots/21-department-security-groups-created.png"><img src="02-active-directory-users-groups/screenshots/21-department-security-groups-created.png" width="100%" alt="ADUC shows five departmental security groups in the Groups OU."></a></td>
    <td align="center" valign="middle" width="35%"><a href="02-active-directory-users-groups/screenshots/26-hana-kim-member-of-hr-users.png"><img src="02-active-directory-users-groups/screenshots/26-hana-kim-member-of-hr-users.png" width="100%" alt="Hana Kim belongs to Domain Users and HR-Users."></a></td>
  </tr>
</table>

### 03. [PowerShell User Provisioning & Account Management ➔](03-powershell-account-management/README.md)

\- Provisioned **24 employee accounts** from a CSV file with PowerShell. Verified OU placement and group membership for a sample of users.

<table>
  <tr>
    <th width="50%">24 CSV records</th>
    <th width="50%">PowerShell provisioning script</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="50%"><a href="03-powershell-account-management/screenshots/29-verify-bulk-users-csv-import.png"><img src="03-powershell-account-management/screenshots/29-verify-bulk-users-csv-import.png" width="100%" alt="PowerShell lists all 24 input records across five departments."></a></td>
    <td align="center" valign="middle" width="50%"><a href="03-powershell-account-management/screenshots/32-bulk-users-created-successfully.png"><img src="03-powershell-account-management/screenshots/32-bulk-users-created-successfully.png" width="100%" alt="PowerShell displays and invokes the CSV-driven provisioning script without visible errors."></a></td>
  </tr>
</table>

\- Reset a password and required a change at next sign-in. Disabled a separate account and moved it to the Disabled Users OU.

<table>
  <tr>
    <th width="50%">Password reset confirmed</th>
    <th width="50%">Account disabled confirmed</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="50%"><a href="03-powershell-account-management/screenshots/38-sarah-collins-password-reset-success.png"><img src="03-powershell-account-management/screenshots/38-sarah-collins-password-reset-success.png" width="100%" alt="Active Directory confirms the password change for Sarah Collins."></a></td>
    <td align="center" valign="middle" width="50%"><a href="03-powershell-account-management/screenshots/41-austin-bell-account-disabled-success.png"><img src="03-powershell-account-management/screenshots/41-austin-bell-account-disabled-success.png" width="100%" alt="Active Directory confirms that Austin Bell’s test account was disabled."></a></td>
  </tr>
</table>

\- Created a lab backup service account and configured logon-hour restrictions for a test user.

---

## Part 2: Windows Support & Access Control

### 04. [Windows Domain Join & Remote Desktop ➔](04-domain-join-remote-desktop/README.md)

\- Resolved a simulated domain join failure by diagnosing incorrect client DNS with `ipconfig /all` and `nslookup`. Changed DNS from `8.8.8.8` to `10.1.10.2`, joined `corp.local` and verified domain sign-in.

<table>
  <tr>
    <th width="63%">Domain join failed</th>
    <th width="37%">Domain joined</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="63%"><a href="04-domain-join-remote-desktop/screenshots/20-domain-join-failure-dns-error.png"><img src="04-domain-join-remote-desktop/screenshots/20-domain-join-failure-dns-error.png" width="100%" alt="Windows could not contact a domain controller for corp.local."></a></td>
    <td align="center" valign="middle" width="37%"><a href="04-domain-join-remote-desktop/screenshots/29-domain-join-success-message.png"><img src="04-domain-join-remote-desktop/screenshots/29-domain-join-success-message.png" width="100%" alt="Windows welcomes the workstation to the corp.local domain."></a></td>
  </tr>
</table>

\- Added `IT-Users` to Remote Desktop Users. Tested RDP as a domain administrator and verified the remote hostname.

<table>
  <tr>
    <th width="30%">IT-Users added</th>
    <th width="70%">Administrator RDP session</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="30%"><a href="04-domain-join-remote-desktop/screenshots/51-it-users-added-to-remote-desktop-users.png"><img src="04-domain-join-remote-desktop/screenshots/51-it-users-added-to-remote-desktop-users.png" width="100%" alt="CORP\IT-Users appears in the Remote Desktop Users list."></a></td>
    <td align="center" valign="middle" width="70%"><a href="04-domain-join-remote-desktop/screenshots/57-rdp-whoami-hostname-verification.png"><img src="04-domain-join-remote-desktop/screenshots/57-rdp-whoami-hostname-verification.png" width="100%" alt="In the remote session, whoami returns corp\administrator and hostname returns WIN11-CLIENT01."></a></td>
  </tr>
</table>

### 05. [Group Policy & Account Lockout ➔](05-group-policy-account-lockout/README.md)

\- Configured domain accounts to lock after **3 failed sign-in attempts**, with a 30-minute lockout duration and counter reset interval.

<table>
  <tr>
    <th width="51%">Account lockout policy</th>
    <th width="49%">Sign-in blocked</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="51%"><a href="05-group-policy-account-lockout/screenshots/66-account-lockout-policy-configured.png"><img src="05-group-policy-account-lockout/screenshots/66-account-lockout-policy-configured.png" width="100%" alt="Default Domain Policy shows a three-attempt threshold, 30-minute lockout and 30-minute counter reset interval."></a></td>
    <td align="center" valign="middle" width="49%"><a href="05-group-policy-account-lockout/screenshots/69-hkim-account-locked-after-invalid-passwords.png"><img src="05-group-policy-account-lockout/screenshots/69-hkim-account-locked-after-invalid-passwords.png" width="100%" alt="Windows reports that Hana Kim’s account is locked out."></a></td>
  </tr>
</table>

\- Triggered a lockout, unlocked the account in ADUC and verified sign-in recovery.

<table>
  <tr>
    <th width="37%">Manual account unlock</th>
    <th width="63%">Successful sign-in after unlock</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="37%"><a href="05-group-policy-account-lockout/screenshots/72-unlock-hkim-account-click-apply.png"><img src="05-group-policy-account-lockout/screenshots/72-unlock-hkim-account-click-apply.png" width="100%" alt="Hana Kim’s Account tab shows Unlock account checked and Apply highlighted."></a></td>
    <td align="center" valign="middle" width="63%"><a href="05-group-policy-account-lockout/screenshots/74-hkim-welcome-after-unlock.png"><img src="05-group-policy-account-lockout/screenshots/74-hkim-welcome-after-unlock.png" width="100%" alt="Windows displays the Welcome screen for Hana Kim after the manual unlock."></a></td>
  </tr>
</table>

### 06. [SMB File Shares & NTFS Permissions ➔](06-smb-ntfs-permissions/README.md)

\- Created **five departmental SMB shares** using AGDLP and department-specific NTFS Modify permissions. Diagnosed a simulated Access Denied error for Finance and restored access by nesting `Finance-Users` in `DL-FS-Finance-Modify` without changing folder permissions.

<table>
  <tr>
    <th width="50%">Before: no write access</th>
    <th width="50%">After: write and delete</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="50%"><a href="06-smb-ntfs-permissions/screenshots/60-finance-user-effective-access-before-fix.png"><img src="06-smb-ntfs-permissions/screenshots/60-finance-user-effective-access-before-fix.png" width="100%" alt="Effective Access shows that Lauren Morgan lacks Create files / write data and Delete on the Finance folder."></a></td>
    <td align="center" valign="middle" width="50%"><a href="06-smb-ntfs-permissions/screenshots/70-finance-user-effective-access-after-fix.png"><img src="06-smb-ntfs-permissions/screenshots/70-finance-user-effective-access-after-fix.png" width="100%" alt="Lauren Morgan gains Create files / write data and Delete. Full control and Change permissions remain unavailable."></a></td>
  </tr>
</table>

\- Verified Finance file creation, editing and deletion while HR remained restricted from the Finance share.

<table>
  <tr>
    <th width="40%">Finance test file saved</th>
    <th width="60%">HR denied access to Finance</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="40%"><a href="06-smb-ntfs-permissions/screenshots/67-finance-user-create-and-edit-access-verified.png"><img src="06-smb-ntfs-permissions/screenshots/67-finance-user-create-and-edit-access-verified.png" width="100%" alt="File Explorer shows a 1 KB finance-access-test.txt file in finance$ with its contents open in Notepad."></a></td>
    <td align="center" valign="middle" width="60%"><a href="06-smb-ntfs-permissions/screenshots/75-hr-user-finance-share-access-denied.png"><img src="06-smb-ntfs-permissions/screenshots/75-hr-user-finance-share-access-denied.png" width="100%" alt="Windows denies access to \\DC01\Finance$ during the HR test."></a></td>
  </tr>
</table>

\- Used PowerShell to verify group nesting, SMB permissions and NTFS entries across all five departments.

---

## Lab Environment

| Component | Configuration |
|---|---|
| Virtualization | Oracle VirtualBox |
| Domain Controller | Windows Server 2022 (`DC01`) |
| Client Workstation | Windows 11 Pro (`WIN11-CLIENT01`) |
| Active Directory Domain | `corp.local` |
| Private Network | `AD-Lab` · `10.1.10.0/24` |
| Domain Controller / DNS IP | `10.1.10.2` |
| Client IP | `10.1.10.3` |

[View Environment Setup ➔](environment-setup/README.md)
