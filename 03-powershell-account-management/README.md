# Lab 03: PowerShell User Provisioning & Account Management

Using PowerShell and a CSV file, I created 24 employee accounts and assigned them to their respective OUs and security groups. Additional account management tasks included password resets, account disabling, service account creation and logon-hour restrictions.

---

## Step 1: Prepare the provisioning files

Use the OUs and groups from Lab 02 before importing the CSV accounts. Do not run the script on a production domain.

The screenshots show `C:\Lab02`; use `C:\Lab03` for the repository script.

1. Sign in to `DC01` as a domain administrator and open Windows PowerShell as Administrator.

   ![Open PowerShell as Administrator](./screenshots/27-open-powershell-as-administrator.png)

   Create the lab folder.

   ```powershell
   New-Item -ItemType Directory -Path 'C:\Lab03' -Force
   ```

2. Save [bulk-users.csv](bulk-users.csv) as `C:\Lab03\bulk-users.csv`. Review the five columns (`FirstName`, `LastName`, `Username`, `Department`, `GroupName`).

   <details>
   <summary>Original CSV creation</summary>

   ![Create bulk users CSV with PowerShell](./screenshots/28-create-bulk-users-csv-with-powershell.png)

   </details>

3. Verify the CSV imports correctly:
   
   ```powershell
   $rows = Import-Csv 'C:\Lab03\bulk-users.csv'
   $rows | Format-Table
   $rows.Count
   ($rows.Username | Sort-Object -Unique).Count
   ```

   Verify that the CSV contains 24 rows and 24 unique usernames.

   ![Verify bulk users CSV import](./screenshots/29-verify-bulk-users-csv-import.png)

4. Save [Create-BulkUsers.ps1](Create-BulkUsers.ps1) as `C:\Lab03\Create-BulkUsers.ps1`.

   <details>
   <summary>Original script creation</summary>

   ![Create bulk users script](./screenshots/30-create-bulk-users-script.png)

   </details>

5. Open the script and check how it uses `Department` to select the OU and `GroupName` to assign group membership. Each user must change their password at first sign-in.

   <details>
   <summary>PowerShell script used in the lab</summary>

   ![Review bulk users script](./screenshots/31-review-bulk-users-script.png)

   </details>

## Step 2: Provision and verify 24 users

1. Run the script in elevated PowerShell:
   
   ```powershell
   Set-Location C:\Lab03
   .\Create-BulkUsers.ps1
   ```
   
   Enter a temporary password that meets the domain policy. If the script stops, check which accounts and group memberships already exist before running it again.

   <details>
   <summary>Running the original script</summary>

   ![Original script invoked from the previous lab folder](./screenshots/32-bulk-users-created-successfully.png)

   </details>

   Run this check before disabling Austin Bell in Step 4.

   ```powershell
   $accounts = foreach ($row in (Import-Csv 'C:\Lab03\bulk-users.csv')) {
       Get-ADUser -Identity $row.Username -ErrorAction Stop
   }
   @($accounts).Count
   @($accounts | Where-Object { $_.Enabled }).Count
   ```

   Expected counts: `24` accounts found, `24` enabled.

2. Open **Active Directory Users and Computers (ADUC)** > **Company > Departments > HR**. Expect five users. The CSV added four, and Hana Kim was already there from Lab 02.

   ![HR users created in ADUC](./screenshots/33-hr-users-created-in-aduc.png)

3. Check the other department OUs for the users from the CSV. Here's the Finance OU as an example.

   ![Finance users created in ADUC](./screenshots/34-finance-users-created-in-aduc.png)

4. Open Sarah Collins (`scollins`) and select **Member Of**. Verify `Finance-Users` membership.

   ![Bulk user member of Finance-Users](./screenshots/35-bulk-user-member-of-finance-users.png)

---

## Step 3: Reset a user password

1. In the Finance OU, right-click Sarah Collins (`scollins`) and select **Reset Password**.

   ![Reset user password menu](./screenshots/36-reset-sarah-collins-password-menu.png)

2. Enter and confirm a temporary password. Select **User must change password at next logon**, then **OK**.

   ![Reset user password options](./screenshots/37-reset-sarah-collins-password-options.png)

3. Confirm ADUC reports a successful password reset.

   ![Password reset success](./screenshots/38-sarah-collins-password-reset-success.png)

4. Open Sarah Collins's properties and verify the password-change requirement on the **Account** tab.

   ![Password change required](./screenshots/39-sarah-collins-password-change-required.png)

## Step 4: Disable and move a user account

1. In Sales, right-click Austin Bell (`abell`) and select **Disable Account**.

   ![Disable account menu](./screenshots/40-disable-austin-bell-account-menu.png)

   Acknowledge the confirmation and verify the account is disabled.

   ![Account disabled success](./screenshots/41-austin-bell-account-disabled-success.png)

2. Right-click the disabled account and select **Move**.

   ![Move disabled account menu](./screenshots/42-move-austin-bell-menu.png)

   Select `Company > Disabled Users` and confirm the move.

   ![Move disabled account to Disabled Users](./screenshots/43-move-austin-bell-to-disabled-users.png)

3. Verify Austin Bell appears in the destination OU.

   ![Disabled account in Disabled Users OU](./screenshots/44-austin-bell-in-disabled-users-ou.png)

## Step 5: Create a backup service account

`svc_backup` is a lab account with a non-expiring password. No backup service was installed. Use managed service accounts in production where supported.

1. Right-click `Company > Service Accounts` and select **New > User**.

   ![Create service account menu](./screenshots/45-create-service-account-menu.png)

2. Enter first name `Service`, last name `Backup`, and logon name `svc_backup`. Select **Next**.

   ![Create service account user info](./screenshots/46-create-svc-backup-user-info.png)

3. Enter and confirm a unique lab password. Clear **User must change password at next logon** and enable **Password never expires**; leave the account enabled. Select **Next**.

   ![Create service account password options](./screenshots/47-create-svc-backup-password-options.png)

4. Review the account summary and select **Finish**.

   ![Create service account confirmation](./screenshots/48-create-svc-backup-confirmation.png)

5. In **Service Accounts**, double-click **Service Backup**. On the **Account** tab, verify that **User logon name** shows `svc_backup`.

   ![Service account created in Service Accounts OU](./screenshots/49-svc-backup-created-in-service-accounts-ou.png)

   The Account tab shows the `svc_backup` logon name.

   ![svc_backup Account tab](./screenshots/lab03-svc-backup-account.png)

## Step 6: Configure logon-hour restrictions

1. In Sales, open Tyler Foster (`tfoster`) properties and select **Account > Logon Hours**.

   ![Test user Account tab](./screenshots/50-tyler-foster-account-tab.png)

2. On the **Sunday** row, select the first six cells. Confirm the range reads **12:00 AM to 6:00 AM**.

   ![Sunday midnight to 6 AM selected in the Logon Hours dialog](./screenshots/51-tyler-foster-logon-hours-restriction.png)

3. Select **Logon Denied**, then **OK** and **Apply**.

4. Reopen **Logon Hours**. If Sunday from midnight to 6 AM is the only restriction, those six cells should be white and all other cells blue.

   ![Saved logon hours after reopening](./screenshots/52-tyler-foster-logon-hours-saved.png)

---

## Results

- Provisioned 24 accounts; verified sample OU placement and group membership.
- Verified password-reset settings and disabled-account placement; configured a service account and logon-hour restrictions.

Password-change and logon-hour settings were configured; enforcement was not tested. Disabling the account did not test active-session revocation.

## References

- [New-ADUser](https://learn.microsoft.com/en-us/powershell/module/activedirectory/new-aduser?view=windowsserver2022-ps)

[Next: Windows Domain Join & Remote Desktop ➔](../04-domain-join-remote-desktop/README.md)
