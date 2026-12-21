# Lab 03: PowerShell User Provisioning & Account Management

I ran a PowerShell provisioning script for 24 employee records across five departments. The script uses the `Department` and `GroupName` fields in the CSV to select each user’s OU and security group.

---

## Step 1: Prepare the provisioning files

Run the script only in the lab domain, after creating the OUs and groups in Lab 02.

The original script used `C:\Lab02` and a hardcoded lab password. The published script uses `C:\Lab03` and prompts for the password with `Read-Host -AsSecureString`.

1. On `DC01`, sign in as a domain administrator and create `C:\Lab03` in elevated Windows PowerShell.

   ![Open PowerShell as Administrator](./screenshots/27-open-powershell-as-administrator.png)

   ```powershell
   New-Item -ItemType Directory -Path 'C:\Lab03' -Force
   ```

2. Save [bulk-users.csv](bulk-users.csv) as `C:\Lab03\bulk-users.csv`.

   <details>
   <summary>Original CSV creation</summary>

   ![Create bulk users CSV with PowerShell](./screenshots/28-create-bulk-users-csv-with-powershell.png)

   </details>

3. Check the CSV fields in PowerShell (`FirstName`, `LastName`, `Username`, `Department` and `GroupName`).

   ```powershell
   $rows = Import-Csv 'C:\Lab03\bulk-users.csv' -ErrorAction Stop
   $rows | Format-Table
   ```

   ![PowerShell lists 24 CSV records across HR, IT, Finance, Sales and Operations](./screenshots/29-verify-bulk-users-csv-import.png)

   Verify that the CSV contains 24 rows and 24 unique usernames.

   ```powershell
   $rows.Count
   ($rows.Username | Sort-Object -Unique).Count
   ```

4. Save [Create-BulkUsers.ps1](Create-BulkUsers.ps1) as `C:\Lab03\Create-BulkUsers.ps1`.

   <details>
   <summary>Original script creation</summary>

   ![Create bulk users script](./screenshots/30-create-bulk-users-script.png)

   </details>

5. Verify that the script uses `Department` for the OU and `GroupName` for group membership. Each user must change their password at first sign-in.

   <details>
   <summary>Review the original PowerShell script</summary>

   ![Review bulk users script](./screenshots/31-review-bulk-users-script.png)

   </details>

## Step 2: Run the provisioning script and verify accounts

1. Run the script in elevated PowerShell.
   
   ```powershell
   Set-Location C:\Lab03
   .\Create-BulkUsers.ps1
   ```
   
   Enter a temporary password that meets the domain policy. If the script stops, check which accounts and group memberships already exist before running it again.

   <details>
   <summary>Running the original script</summary>

   ![Original script invoked from the previous lab folder](./screenshots/32-invoke-bulk-user-script.png)

   </details>

   Check each CSV account’s status and OU in Active Directory.

   ```powershell
   $rows = Import-Csv 'C:\Lab03\bulk-users.csv' -ErrorAction Stop
   $accounts = foreach ($row in $rows) {
       Get-ADUser -Identity $row.Username -ErrorAction Stop
   }
   $accounts | Sort-Object SamAccountName |
       Format-Table SamAccountName, Enabled, DistinguishedName -AutoSize
   "Found: $(@($accounts).Count)"
   "Enabled: $(@($accounts | Where-Object { $_.Enabled }).Count)"
   ```

   Expect 24 accounts found and 24 enabled. Disabling Austin Bell in Step 4 reduces the enabled count to 23.

2. In **Active Directory Users and Computers (ADUC)**, open `Company > Departments > HR`. Expect five accounts, including Hana Kim and the four HR users from the CSV.

   ![The HR OU contains four CSV users and Hana Kim](./screenshots/33-hr-users-created-in-aduc.png)

3. Compare the remaining OUs with the CSV. Finance, IT, Operations and Sales should each contain five users.

   ![Five users in the Finance OU](./screenshots/34-finance-users-created-in-aduc.png)

4. In **Sarah Collins > Member Of**, verify `Finance-Users` membership.

   ![Sarah Collins belongs to Finance-Users](./screenshots/35-bulk-user-member-of-finance-users.png)

---

## Step 3: Reset a user password

1. In the Finance OU, right-click Sarah Collins (`scollins`) and select **Reset Password**.

   ![Reset user password menu](./screenshots/36-reset-sarah-collins-password-menu.png)

2. Set a temporary password and select **User must change password at next logon**.

   ![Reset user password options](./screenshots/37-reset-sarah-collins-password-options.png)

3. Verify that ADUC reports a successful reset.

   ![Password reset success](./screenshots/38-sarah-collins-password-reset-success.png)

4. In Sarah’s properties, verify the password-change requirement on the **Account** tab.

   ![Password change required](./screenshots/39-sarah-collins-password-change-required.png)

## Step 4: Disable and move a user account

1. In Sales, right-click Austin Bell (`abell`) and select **Disable Account**.

   ![Disable account menu](./screenshots/40-disable-austin-bell-account-menu.png)

   Verify the account is disabled.

   ![Account disabled success](./screenshots/41-austin-bell-account-disabled-success.png)

2. Right-click the disabled account, select **Move** and choose `Company > Disabled Users`.

   ![Move disabled account menu](./screenshots/42-move-austin-bell-menu.png)

   ![Move disabled account to Disabled Users](./screenshots/43-move-austin-bell-to-disabled-users.png)

3. Verify Austin Bell appears in **Disabled Users**.

   ![Disabled account in Disabled Users OU](./screenshots/44-austin-bell-in-disabled-users-ou.png)

## Step 5: Create a backup service account

I configured `svc_backup` as a lab service account with a non-expiring password. In production, use managed service accounts where supported.

1. Right-click `Company > Service Accounts` and select **New > User**.

   ![Create service account menu](./screenshots/45-create-service-account-menu.png)

2. Enter `Service` as the first name, `Backup` as the last name and `svc_backup` as the logon name.

   ![Create service account user info](./screenshots/46-create-svc-backup-user-info.png)

3. Set a unique lab password. Clear **User must change password at next logon**, enable **Password never expires** and leave the account enabled.

   ![Create service account password options](./screenshots/47-create-svc-backup-password-options.png)

   Select **Next**. Verify `svc_backup@corp.local` and **The password never expires** on the summary page, then select **Finish**.

   ![Create service account confirmation](./screenshots/48-create-svc-backup-confirmation.png)

4. Under **Service Accounts > Service Backup > Account**, verify the logon name is `svc_backup`.

   ![Service account created in Service Accounts OU](./screenshots/49-svc-backup-created-in-service-accounts-ou.png)

   ![svc_backup Account tab](./screenshots/49b-svc-backup-account.png)

## Step 6: Configure logon-hour restrictions

1. In Sales, open the properties for Tyler Foster (`tfoster`) and select **Account > Logon Hours**.

   ![Test user Account tab](./screenshots/50-tyler-foster-account-tab.png)

2. Start with all hours permitted (blue). Select the first six cells on Sunday and confirm the range is **12:00 AM to 6:00 AM**.

3. Select **Logon Denied**, then **OK** and **Apply**.

4. Reopen **Logon Hours**. Only the first six cells on Sunday should be white. All other hours should be blue.

   ![Tyler Foster’s logon hours show Sunday midnight to 6 AM denied and the rest of the week permitted](./screenshots/52-tyler-foster-logon-hours-saved.png)

---

## Results

- Checked the HR and Finance OUs after the import and confirmed Sarah Collins’s membership in `Finance-Users`.
- Verified Sarah’s password reset and next-sign-in requirement. Confirmed Austin Bell’s disabled account appeared in **Disabled Users**.
- Created `svc_backup` and set Tyler Foster’s logon hours to deny access on Sundays from midnight to 6 AM.

## References

- [New-ADUser](https://learn.microsoft.com/en-us/powershell/module/activedirectory/new-aduser?view=windowsserver2022-ps)

[Next: Windows Domain Join & Remote Desktop ➔](../04-domain-join-remote-desktop/README.md)
