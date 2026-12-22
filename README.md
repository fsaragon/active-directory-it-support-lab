# Active Directory IT Support Lab Series

I built an Active Directory environment using Windows Server 2022 and Windows 11 Pro in Oracle VirtualBox to simulate IT support operations across five departments.

| Topic | Skills & Technologies |
|---|---|
| Active Directory Administration | Domain controller deployment, DNS configuration, OUs, security groups |
| Account Management | PowerShell user provisioning, password resets, account unlocks, disabling accounts |
| Desktop Support | Domain join, DNS troubleshooting, Remote Desktop (RDP) |
| Access Control | Group Policy (account lockout), AGDLP, SMB shares, NTFS permissions, file access troubleshooting |

---

## Part 1: Domain & Identity Administration

### 01. [Domain Controller & DNS ➔](01-domain-controller-dns/README.md)

\- Deployed AD DS and DNS on `DC01` with a static IP address of `10.1.10.2`. Verified that DNS Manager listed the `corp.local` and `_msdcs.corp.local` forward lookup zones.

<table>
  <tr>
    <th width="51%">AD DS and DNS roles</th>
    <th width="49%">Forward lookup zones</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="51%"><a href="01-domain-controller-dns/screenshots/34-server-manager-ad-ds-dns-roles.png"><img src="01-domain-controller-dns/screenshots/34-server-manager-ad-ds-dns-roles.png" width="100%" alt="Server Manager lists AD DS and DNS under Roles and Server Groups."></a></td>
    <td align="center" valign="middle" width="49%"><a href="01-domain-controller-dns/screenshots/38-dns-forward-lookup-zone-corp-local.png"><img src="01-domain-controller-dns/screenshots/38-dns-forward-lookup-zone-corp-local.png" width="100%" alt="DNS Manager shows _msdcs.corp.local and corp.local under Forward Lookup Zones on DC01."></a></td>
  </tr>
</table>

### 02. [Active Directory Users, Groups & OUs ➔](02-active-directory-users-groups/README.md)

\- Set up organizational units (OUs) for HR, IT, Finance, Sales and Operations, then manually created an HR account.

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

\- Created departmental security groups and verified Hana Kim’s membership in `HR-Users`.

<table>
  <tr>
    <th width="65%">Departmental groups</th>
    <th width="35%">HR group membership</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="65%"><a href="02-active-directory-users-groups/screenshots/21-department-security-groups-created.png"><img src="02-active-directory-users-groups/screenshots/21-department-security-groups-created.png" width="100%" alt="Five departmental groups listed in the Groups OU."></a></td>
    <td align="center" valign="middle" width="35%"><a href="02-active-directory-users-groups/screenshots/26-hana-kim-member-of-hr-users.png"><img src="02-active-directory-users-groups/screenshots/26-hana-kim-member-of-hr-users.png" width="100%" alt="Hana Kim belongs to Domain Users and HR-Users."></a></td>
  </tr>
</table>

### 03. [PowerShell & User Account Management ➔](03-powershell-account-management/README.md)

\- Used PowerShell to create accounts from a CSV file listing **24 employees** across five departments.

<table>
  <tr>
    <th width="50%">Employee list (CSV)</th>
    <th width="50%">PowerShell script</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="50%"><a href="03-powershell-account-management/screenshots/29-verify-bulk-users-csv-import.png"><img src="03-powershell-account-management/screenshots/29-verify-bulk-users-csv-import.png" width="100%" alt="PowerShell shows the department and group for each of the 24 employees."></a></td>
    <td align="center" valign="middle" width="50%"><a href="03-powershell-account-management/screenshots/32-invoke-bulk-user-script.png"><img src="03-powershell-account-management/screenshots/32-invoke-bulk-user-script.png" width="100%" alt="PowerShell runs the script that creates user accounts and adds them to groups."></a></td>
  </tr>
</table>

\- Reset Sarah Collins’s password. Disabled Austin Bell’s account and moved it to **Disabled Users**.

<table>
  <tr>
    <th width="50%">Password reset</th>
    <th width="50%">Account disabled</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="50%"><a href="03-powershell-account-management/screenshots/38-sarah-collins-password-reset-success.png"><img src="03-powershell-account-management/screenshots/38-sarah-collins-password-reset-success.png" width="100%" alt="Active Directory confirms that Sarah Collins’s password was reset."></a></td>
    <td align="center" valign="middle" width="50%"><a href="03-powershell-account-management/screenshots/41-austin-bell-account-disabled-success.png"><img src="03-powershell-account-management/screenshots/41-austin-bell-account-disabled-success.png" width="100%" alt="Active Directory confirms that Austin Bell’s account was disabled."></a></td>
  </tr>
</table>

\- Created the `svc_backup` service account and set Tyler Foster’s sign-in hours.

<table>
  <tr>
    <th width="47%">Backup service account</th>
    <th width="53%">Sign-in hours</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="47%"><a href="03-powershell-account-management/screenshots/49b-svc-backup-account.png"><img src="03-powershell-account-management/screenshots/49b-svc-backup-account.png" width="100%" alt="The Account tab for Service Backup shows the logon name svc_backup."></a></td>
    <td align="center" valign="middle" width="53%"><a href="03-powershell-account-management/screenshots/52-tyler-foster-logon-hours-saved.png"><img src="03-powershell-account-management/screenshots/52-tyler-foster-logon-hours-saved.png" width="100%" alt="Tyler Foster’s sign-in hours exclude Sundays from midnight to 6 AM."></a></td>
  </tr>
</table>

---

## Part 2: Windows Support & Access Control

### 04. [Windows Domain Join & Remote Desktop ➔](04-domain-join-remote-desktop/README.md)

\- Diagnosed a simulated domain join failure with `ipconfig /all` and `nslookup`. After changing the workstation’s DNS server from `8.8.8.8` to `10.1.10.2`, I verified that `corp.local` and `dc01.corp.local` both resolved to `10.1.10.2`.

<table>
  <tr>
    <th width="52%">Before the DNS fix</th>
    <th width="48%">After the DNS fix</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="52%"><a href="04-domain-join-remote-desktop/screenshots/16-nslookup-dc01-corp-local-fails-wrong-dns.png"><img src="04-domain-join-remote-desktop/screenshots/16-nslookup-dc01-corp-local-fails-wrong-dns.png" width="100%" alt="Both nslookup queries return No response from server with DNS set to 8.8.8.8."></a></td>
    <td align="center" valign="middle" width="48%"><a href="04-domain-join-remote-desktop/screenshots/23-client-nslookup-after-fix.png"><img src="04-domain-join-remote-desktop/screenshots/23-client-nslookup-after-fix.png" width="100%" alt="After the DNS change, nslookup resolves corp.local and dc01.corp.local to 10.1.10.2."></a></td>
  </tr>
</table>

\- Joined `WIN11-CLIENT01` to `corp.local` and verified domain sign-in as `CORP\hkim`.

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

\- Added `IT-Users` to Remote Desktop Users. Connected to `WIN11-CLIENT01` as `CORP\Administrator` and verified the remote session with `whoami` and `hostname`.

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
    <td align="center" valign="middle" width="63%"><a href="05-group-policy-account-lockout/screenshots/76-hkim-whoami-sign-in.png"><img src="05-group-policy-account-lockout/screenshots/76-hkim-whoami-sign-in.png" width="100%" alt="After the unlock, whoami returns corp\hkim on the Windows 11 client."></a></td>
  </tr>
</table>

### 06. [SMB File Shares & NTFS Permissions ➔](06-smb-ntfs-permissions/README.md)

\- Created **five departmental SMB shares** and used AGDLP to manage access. In a simulated support case, I traced an “Access Denied” error on the Finance share to a missing group membership. Adding `Finance-Users` to `DL-FS-Finance-Modify` restored the user’s access.

<table>
  <tr>
    <th width="50%">Before: no access</th>
    <th width="50%">After: read, write and delete</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="50%"><a href="06-smb-ntfs-permissions/screenshots/60-finance-user-effective-access-before-fix.png"><img src="06-smb-ntfs-permissions/screenshots/60-finance-user-effective-access-before-fix.png" width="100%" alt="Effective Access shows that Lauren Morgan has none of the listed permissions on the Finance folder, including List folder / read data."></a></td>
    <td align="center" valign="middle" width="50%"><a href="06-smb-ntfs-permissions/screenshots/70-finance-user-effective-access-after-fix.png"><img src="06-smb-ntfs-permissions/screenshots/70-finance-user-effective-access-after-fix.png" width="100%" alt="Lauren Morgan can read, write and delete files in Finance. Full control and Change permissions remain unavailable."></a></td>
  </tr>
</table>

\- Created, edited and deleted a file in the Finance share. Verified that the HR account could open the HR share but was denied access to the Finance share, consistent with the principle of least privilege.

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

\- Used PowerShell to verify group nesting and NTFS permissions across all five departments.

<table>
  <tr>
    <th width="48%">Departmental group nesting</th>
    <th width="52%">NTFS permissions</th>
  </tr>
  <tr>
    <td align="center" valign="middle" width="48%"><a href="06-smb-ntfs-permissions/screenshots/76-department-group-nesting-verified.png"><img src="06-smb-ntfs-permissions/screenshots/76-department-group-nesting-verified.png" width="100%" alt="Each department’s -Modify group contains its corresponding -Users group."></a></td>
    <td align="center" valign="middle" width="52%"><a href="06-smb-ntfs-permissions/screenshots/78-five-department-ntfs-acl-all-matches-verified.png"><img src="06-smb-ntfs-permissions/screenshots/78-five-department-ntfs-acl-all-matches-verified.png" width="100%" alt="PowerShell shows explicit Allow entries for Modify and Synchronize on all five department folders."></a></td>
  </tr>
</table>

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
