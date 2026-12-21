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

1. On `DC01`, sign in as a domain administrator and open **Server Manager > Tools > Active Directory Users and Computers** (ADUC). Expand `corp.local`.

   ![Open ADUC from Server Manager](./screenshots/01-open-aduc-from-server-manager.png)

   ![corp.local before OU creation](./screenshots/02-corp-local-before-ou-creation.png)

2. Right-click `corp.local` and select **New > Organizational Unit**.

   ![Create Company OU menu](./screenshots/03-create-company-ou-menu.png)

3. Create `Company`. Keep **Protect container from accidental deletion** enabled for all lab OUs.

   ![Create Company OU dialog](./screenshots/04-create-company-ou-dialog.png)

   ![Company OU created](./screenshots/05-company-ou-created.png)

### Child and departmental OUs

1. Under `Company`, select **New > Organizational Unit** and name it `Departments`.

   ![Create Departments OU menu](./screenshots/06-create-departments-ou-menu.png)

   ![Create Departments OU dialog](./screenshots/07-create-departments-ou-dialog.png)

2. Add `Groups`, `Service Accounts`, `Workstations` and `Disabled Users` under `Company`.

   ![Main child OUs created](./screenshots/08-main-child-ous-created.png)

3. Under `Departments`, create the `HR` OU.

   ![Create HR OU menu](./screenshots/09-create-hr-ou-menu.png)

   ![Create HR OU dialog](./screenshots/10-create-hr-ou-dialog.png)

4. Add `Finance`, `IT`, `Operations` and `Sales` alongside `HR`. Verify all five OUs appear under `Company > Departments`.

   ![Department OUs created](./screenshots/11-department-ous-created.png)

## Step 2: Create and verify an employee account

1. Right-click `Company > Departments > HR` and select **New > User**.

   ![Create manual user menu](./screenshots/12-create-manual-user-menu.png)

2. Enter Hana Kim’s account details.

   - **First name:** Hana
   - **Last name:** Kim
   - **User logon name:** `hkim` with suffix `@corp.local`
   - **User logon name (pre-Windows 2000):** `CORP\hkim`

   ![Create manual user info](./screenshots/13-create-hana-kim-user-info.png)

3. Set a temporary password that meets domain policy. Check only **User must change password at next logon**.

   ![Create manual user password options](./screenshots/14-create-hana-kim-password-options.png)

4. Select **Finish** and verify that Hana Kim appears in the HR OU.

   ![Create manual user confirmation](./screenshots/15-create-hana-kim-confirmation.png)

   ![Manual user created in HR](./screenshots/16-hana-kim-created-in-hr.png)

5. Check the account in Command Prompt on `DC01`.

   ![Open Command Prompt](./screenshots/17-open-command-prompt.png)

   ```cmd
   net user hkim /domain
   ```

   Verify that `hkim` belongs to Hana Kim, **Account active** is **Yes** and **Global Group memberships** includes `Domain Users`.

   ![Verify manual user with net user](./screenshots/18-net-user-hkim-domain-verification.png)

## Step 3: Create departmental security groups

1. Right-click `Company > Groups` and select **New > Group**.

   ![Create HR-Users group menu](./screenshots/19-create-hr-users-group-menu.png)

2. Configure `HR-Users`.

   - **Group name:** `HR-Users`
   - **Group scope:** Global
   - **Group type:** Security

   ![Create HR-Users group dialog](./screenshots/20-create-hr-users-group-dialog.png)

3. Use the same settings for `Finance-Users`, `IT-Users`, `Operations-Users` and `Sales-Users`. Widen the **Name** and **Type** columns to verify that all five are Global security groups.

   ![Five departmental groups listed in the Groups OU](./screenshots/21-department-security-groups-created.png)

## Step 4: Assign and verify group membership

1. Double-click `HR-Users` in the Groups OU and select **Members > Add**.

   ![HR-Users members tab before add](./screenshots/22-hr-users-members-tab-before-add.png)

2. With `corp.local` selected, enter `hkim`.

   ![Add manual user to HR-Users typed](./screenshots/23-add-hkim-to-hr-users-typed.png)

   Select **Check Names**. Confirm that `hkim` resolves to Hana Kim (`hkim@corp.local`), then select **OK**.

   ![Check names for manual user](./screenshots/24-add-hkim-to-hr-users-check-names.png)

3. Verify that Hana Kim appears under **Members**, then save the change.

   ![Manual user added to HR-Users](./screenshots/25-hana-kim-added-to-hr-users.png)

4. In the HR OU, open **Hana Kim > Member Of** and verify `Domain Users` and `HR-Users`.

   ![Manual user member of HR-Users](./screenshots/26-hana-kim-member-of-hr-users.png)

---

## Results

- Verified the OU hierarchy, Hana Kim's account and `HR-Users` membership.

![Final Lab 02 ADUC structure](./screenshots/58-final-lab02-aduc-structure.png)

## References

- [Active Directory security groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-security-groups)
- [Organizational unit design](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/Creating-an-Organizational-Unit-Design)

[Next: PowerShell User Provisioning & Account Management ➔](../03-powershell-account-management/README.md)
