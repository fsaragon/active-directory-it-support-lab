# Lab 03: PowerShell & User Account Management

I reduced manual data entry during onboarding by using PowerShell to create accounts and assign group memberships in one batch. The CSV file listed 24 employees across five departments. I also reset a password, disabled an account, created a backup service account and set sign-in hours.

---

## Step 1: Prepare the files

Run the script only in the `corp.local` lab.

1. Sign in to `DC01` as a domain administrator. Right-click **Windows PowerShell** and select **Run as administrator**.

   ![Open PowerShell as Administrator](./screenshots/27-open-powershell-as-administrator.png)

2. Create the `C:\Lab03` folder.

   ```powershell
   New-Item -ItemType Directory -Path 'C:\Lab03' -Force
   ```

3. Save [bulk-users.csv](bulk-users.csv) and [Create-BulkUsers.ps1](Create-BulkUsers.ps1) in `C:\Lab03`. Older screenshots show `C:\Lab02`.

   <details>
   <summary>Creating the original CSV file</summary>

   ![PowerShell saves the original employee list as a CSV file](./screenshots/28-create-bulk-users-csv-with-powershell.png)

   </details>

4. Display the employee list in PowerShell.

   ```powershell
   $rows = Import-Csv 'C:\Lab03\bulk-users.csv' -ErrorAction Stop
   $rows | Format-Table
   ```

   ![PowerShell lists 24 employees across five departments](./screenshots/29-verify-bulk-users-csv-import.png)

   Count the rows and unique usernames. Both commands should return `24`.

   ```powershell
   $rows.Count
   ($rows.Username | Sort-Object -Unique).Count
   ```

## Step 2: Create and check the accounts

1. Review the downloaded script and its source. If you trust it, unblock it and run it in PowerShell.

   ```powershell
   Set-Location C:\Lab03
   Unblock-File .\Create-BulkUsers.ps1
   .\Create-BulkUsers.ps1
   ```

   Enter a temporary password when prompted. Each new user must change it at first sign-in.

   If you see an error, check which accounts and group memberships already exist before trying again.

   <details>
   <summary>Original script screenshots</summary>

   The script linked above asks for a password. The original version stored it in the script.

   ![Creating the PowerShell script](./screenshots/30-create-bulk-users-script.png)

   ![The script uses each employee’s department and group from the CSV file](./screenshots/31-review-bulk-users-script.png)

   ![Running the original script from C:\Lab02](./screenshots/32-invoke-bulk-user-script.png)

   </details>

2. Open **Active Directory Users and Computers** and navigate to **Company > Departments**. Compare the users in each department with the CSV.

   - **HR** should contain Hana Kim from Lab 02 and four new users.
   - **Finance**, **IT**, **Operations** and **Sales** should each contain five new users.

   *Examples of user placement in two departments*

   ![The HR OU contains four CSV users and Hana Kim](./screenshots/33-hr-users-created-in-aduc.png)

   ![Five users in the Finance OU](./screenshots/34-finance-users-created-in-aduc.png)

3. Compare one user’s group membership with the CSV. For example, double-click **Sarah Collins** in **Finance** and confirm that the **Member Of** tab lists `Finance-Users`.

   ![Sarah Collins belongs to Finance-Users](./screenshots/35-bulk-user-member-of-finance-users.png)

   <details>
   <summary>Optional PowerShell check for all 24 accounts</summary>

   Run this before Step 4. The last two lines should show `Found: 24` and `Enabled: 24`.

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

   The table shows each account’s username, status and location. After you disable Austin Bell in Step 4, expect `Enabled: 23`.

   </details>

---

## Step 3: Reset Sarah Collins’s password

1. In **Finance**, right-click **Sarah Collins** (`scollins`) and select **Reset Password**.

   ![Reset Password on Sarah Collins’s account](./screenshots/36-reset-sarah-collins-password-menu.png)

2. Enter a new temporary password twice. Select **User must change password at next logon**, then **OK**.

   ![Sarah must change her password at next sign-in](./screenshots/37-reset-sarah-collins-password-options.png)

3. Confirm the reset succeeded.

   ![Active Directory confirms the password reset](./screenshots/38-sarah-collins-password-reset-success.png)

4. Double-click **Sarah Collins** and open **Account**. Confirm **User must change password at next logon** is still checked.

   ![The Account tab shows that Sarah must change her password](./screenshots/39-sarah-collins-password-change-required.png)

## Step 4: Disable Austin Bell’s account

1. In **Sales**, right-click **Austin Bell** (`abell`) and select **Disable Account**.

   ![Disable Account on Austin Bell’s account](./screenshots/40-disable-austin-bell-account-menu.png)

   Look for the confirmation message.

   ![Active Directory confirms that Austin’s account is disabled](./screenshots/41-austin-bell-account-disabled-success.png)

2. Right-click his account again and select **Move**.

   ![Move on Austin Bell’s account](./screenshots/42-move-austin-bell-menu.png)

3. Choose **Company > Disabled Users** and select **OK**.

   ![Disabled Users selected under Company](./screenshots/43-move-austin-bell-to-disabled-users.png)

4. Open **Disabled Users** and look for **Austin Bell**.

   ![Austin Bell listed in Disabled Users](./screenshots/44-austin-bell-in-disabled-users-ou.png)

## Step 5: Create a backup service account

A service account lets a program run tasks like scheduled backups.

1. Under **Company**, right-click **Service Accounts** and select **New > User**.

   ![New user in Service Accounts](./screenshots/45-create-service-account-menu.png)

2. Enter these details and select **Next**.

   | First name | Last name | User logon name |
   |---|---|---|
   | `Service` | `Backup` | `svc_backup` |

   ![Service Backup with the logon name svc_backup](./screenshots/46-create-svc-backup-user-info.png)

3. Set a unique lab password.

   - Clear **User must change password at next logon**.
   - For this lab only, select **Password never expires**.
   - Leave the account enabled and select **Next**.

   ![Password never expires selected for the lab account](./screenshots/47-create-svc-backup-password-options.png)

4. Confirm `svc_backup@corp.local` and **The password never expires**, then select **Finish**.

   ![Service Backup account summary](./screenshots/48-create-svc-backup-confirmation.png)

5. In **Service Accounts**, double-click **Service Backup**.

   ![Service Backup listed in Service Accounts](./screenshots/49-svc-backup-created-in-service-accounts-ou.png)

   On the **Account** tab, check that **User logon name** is `svc_backup`.

   ![The Account tab shows svc_backup as the logon name](./screenshots/49b-svc-backup-account.png)

## Step 6: Set Tyler Foster’s sign-in hours

1. In **Sales**, double-click **Tyler Foster** (`tfoster`). Select **Account > Logon Hours**.

   ![Logon Hours on Tyler Foster’s Account tab](./screenshots/50-tyler-foster-account-tab.png)

2. Select the first six boxes in the **Sunday** row. The dialog should show **Sunday from 12:00 AM to 6:00 AM**.

3. Select **Logon Denied**, then **OK** and **Apply**.

4. Reopen **Logon Hours**. Those six boxes should be white (denied) and all others blue (allowed).

   ![Tyler Foster’s logon hours show Sunday midnight to 6 AM denied and the rest of the week permitted](./screenshots/52-tyler-foster-logon-hours-saved.png)

---

## Results

| Account or department | What I verified |
|---|---|
| HR and Finance | Five users in each department |
| Sarah Collins | Member of `Finance-Users` with a password change required at next sign-in |
| Austin Bell | Account disabled and moved to **Disabled Users** |
| Service Backup | Logon name `svc_backup` |
| Tyler Foster | Sunday sign-ins set to **Logon Denied** from midnight to 6 AM |

## References

- [New-ADUser](https://learn.microsoft.com/en-us/powershell/module/activedirectory/new-aduser?view=windowsserver2022-ps)

[Next: Windows Domain Join & Remote Desktop ➔](../04-domain-join-remote-desktop/README.md)
