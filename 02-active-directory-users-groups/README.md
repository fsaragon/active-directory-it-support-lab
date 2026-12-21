# Lab 02: Active Directory Users, Groups & OUs

The directory was organized into five departments, each with its own OU and security group. Before automating account creation, I manually created an HR user and assigned group membership.

## Directory structure

```text
corp.local
└── Company
    ├── Departments
    │   ├── Finance
    │   ├── HR
    │   ├── IT
    │   ├── Operations
    │   └── Sales
    ├── Groups
    ├── Service Accounts
    ├── Workstations
    └── Disabled Users
```

---

## Step 1: Create the OU hierarchy

1. On `DC01`, sign in as a domain administrator and open **Server Manager > Tools > Active Directory Users and Computers** (ADUC).

   ![Open ADUC from Server Manager](./screenshots/01-open-aduc-from-server-manager.png)

2. Expand `corp.local` to view the existing containers.

   ![corp.local before OU creation](./screenshots/02-corp-local-before-ou-creation.png)

3. Right-click `corp.local` and select **New > Organizational Unit**.

   ![Create Company OU menu](./screenshots/03-create-company-ou-menu.png)

4. Enter `Company`, leave **Protect container from accidental deletion** checked and select **OK**.

   ![Create Company OU dialog](./screenshots/04-create-company-ou-dialog.png)

5. Confirm that `Company` appears under the domain.

   ![Company OU created](./screenshots/05-company-ou-created.png)

### Child and departmental OUs

1. Right-click `Company` and select **New > Organizational Unit**.

   ![Create Departments OU menu](./screenshots/06-create-departments-ou-menu.png)

2. Enter `Departments`, keep accidental-deletion protection checked and select **OK**.

   ![Create Departments OU dialog](./screenshots/07-create-departments-ou-dialog.png)

3. Repeat under `Company` for `Groups`, `Service Accounts`, `Workstations` and `Disabled Users`.

   ![Main child OUs created](./screenshots/08-main-child-ous-created.png)

4. Right-click `Departments` and select **New > Organizational Unit**.

   ![Create HR OU menu](./screenshots/09-create-hr-ou-menu.png)

5. Enter `HR`, keep accidental-deletion protection checked and select **OK**.

   ![Create HR OU dialog](./screenshots/10-create-hr-ou-dialog.png)

6. Repeat under `Departments` for `Finance`, `IT`, `Operations` and `Sales`. Confirm the layout matches the directory structure above.

   ![Department OUs created](./screenshots/11-department-ous-created.png)

## Step 2: Create and verify an employee account

1. Right-click `Company > Departments > HR` and select **New > User**.

   ![Create manual user menu](./screenshots/12-create-manual-user-menu.png)

2. Enter the following details and select **Next**:

   - **First name:** Hana
   - **Last name:** Kim
   - **User logon name:** `hkim` with suffix `@corp.local`
   - **User logon name (pre-Windows 2000):** `CORP\hkim`

   ![Create manual user info](./screenshots/13-create-hana-kim-user-info.png)

3. Enter and confirm a temporary lab password that meets the domain password policy. Check **User must change password at next logon**, leave the other options unchecked and select **Next**.

   ![Create manual user password options](./screenshots/14-create-hana-kim-password-options.png)

4. Review the summary and select **Finish**.

   ![Create manual user confirmation](./screenshots/15-create-hana-kim-confirmation.png)

5. Verify Hana Kim appears in the HR OU.

   ![Manual user created in HR](./screenshots/16-hana-kim-created-in-hr.png)

6. Open **Command Prompt** on DC01.

   ![Open Command Prompt](./screenshots/17-open-command-prompt.png)

7. Run:

   ```cmd
   net user hkim /domain
   ```

   Verify the account name is `hkim`, the full name is `Hana Kim` and **Account active** shows **Yes**. Under **Global Group memberships**, look for `Domain Users`.

   ![Verify manual user with net user](./screenshots/18-net-user-hkim-domain-verification.png)

## Step 3: Create departmental security groups

1. Right-click `Company > Groups` and select **New > Group**.

   ![Create HR-Users group menu](./screenshots/19-create-hr-users-group-menu.png)

2. Configure the group and select **OK**:

   - **Group name:** `HR-Users`
   - **Group scope:** Global
   - **Group type:** Security

   ![Create HR-Users group dialog](./screenshots/20-create-hr-users-group-dialog.png)

3. Repeat for `Finance-Users`, `IT-Users`, `Operations-Users` and `Sales-Users`. Widen the **Name** and **Type** columns to verify all five groups are Global security groups.

   ![Five departmental groups listed in the Groups OU](./screenshots/21-department-security-groups-created.png)

   The [full group list from Lab 06](../06-smb-ntfs-permissions/screenshots/15-resource-permission-groups-with-descriptions.png) shows the scope of all five `-Users` groups alongside the Domain Local groups created later.

## Step 4: Assign and verify group membership

1. Double-click `HR-Users` in the Groups OU and select **Members > Add**.

   ![HR-Users members tab before add](./screenshots/22-hr-users-members-tab-before-add.png)

2. Confirm the location is `corp.local` and enter `hkim`.

   ![Add manual user to HR-Users typed](./screenshots/23-add-hkim-to-hr-users-typed.png)

   Select **Check Names** and confirm Hana Kim (`hkim@corp.local`), then select **OK**.

   ![Check names for manual user](./screenshots/24-add-hkim-to-hr-users-check-names.png)

3. Confirm Hana Kim appears in the **Members** list and select **OK** to save.

   ![Manual user added to HR-Users](./screenshots/25-hana-kim-added-to-hr-users.png)

4. Return to the HR OU, double-click Hana Kim and select **Member Of**. Verify `Domain Users` and `HR-Users` appear.

   ![Manual user member of HR-Users](./screenshots/26-hana-kim-member-of-hr-users.png)

---

## Results

- Verified the OU hierarchy, Hana Kim's account and `HR-Users` membership.

![Final Lab 02 ADUC structure](./screenshots/58-final-lab02-aduc-structure.png)

## References

- [Active Directory security groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-security-groups)
- [Organizational unit design](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/Creating-an-Organizational-Unit-Design)

[Next: PowerShell User Provisioning & Account Management ➔](../03-powershell-account-management/README.md)
