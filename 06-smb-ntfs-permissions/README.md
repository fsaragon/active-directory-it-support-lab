# Lab 06: SMB File Shares & NTFS Permissions

To manage file access across five departments, I implemented the AGDLP model with SMB shares and NTFS permissions. This allows IT staff to manage employee access through group membership without modifying folder permissions.

```text
User account → Global department group → Domain Local resource group → NTFS permission
```

## Configuration

`DC01` hosts the lab shares under `C:\Shares\Departments`. Apply these permissions only to new, empty lab folders. Use a separate member file server in production.

| Department | Global group | Domain Local permission group | SMB path |
|---|---|---|---|
| HR | HR-Users | DL-FS-HR-Modify | `\\DC01\HR$` |
| Finance | Finance-Users | DL-FS-Finance-Modify | `\\DC01\Finance$` |
| IT | IT-Users | DL-FS-IT-Modify | `\\DC01\IT$` |
| Operations | Operations-Users | DL-FS-Operations-Modify | `\\DC01\Operations$` |
| Sales | Sales-Users | DL-FS-Sales-Modify | `\\DC01\Sales$` |

---

## Step 1: Create resource permission groups

1. On `DC01`, open ADUC as an administrator. Right-click **Company > Groups** and select **New > Group**.

   ![Create HR resource group menu](./screenshots/05-create-hr-resource-group-menu.png)

2. Create `DL-FS-HR-Modify` with **Domain local** scope and **Security** type.

   ![Configure DL-FS-HR-Modify group](./screenshots/06-configure-dl-fs-hr-modify-group.png)

3. In **Properties > General**, set the description to `Grants Modify access to \\DC01\HR$`.

   ![Open DL-FS-HR-Modify properties](./screenshots/07-open-dl-fs-hr-modify-properties.png)

   ![Add DL-FS-HR-Modify description](./screenshots/08-add-dl-fs-hr-modify-description.png)

4. Create `DL-FS-Finance-Modify`, `DL-FS-IT-Modify`, `DL-FS-Operations-Modify` and `DL-FS-Sales-Modify` with the same scope and type.

   <details>
   <summary>View security group settings for Finance, IT, Operations and Sales</summary>

   ![DL-FS-Finance-Modify with Domain local scope and Security type](./screenshots/09-configure-dl-fs-finance-modify-group.png)

   ![DL-FS-IT-Modify with Domain local scope and Security type](./screenshots/10-configure-dl-fs-it-modify-group.png)

   ![DL-FS-Operations-Modify with Domain local scope and Security type](./screenshots/11-configure-dl-fs-operations-modify-group.png)

   ![DL-FS-Sales-Modify with Domain local scope and Security type](./screenshots/12-configure-dl-fs-sales-modify-group.png)

   </details>

5. **Optional.** Create the Domain Local security group `DL-FS-CorpAssets-Read` for a future `\\DC01\CorpAssets$` share.

   ![Creating the optional DL-FS-CorpAssets-Read security group](./screenshots/13-configure-dl-fs-corpassets-read-group.png)

6. Match each description to its department’s share. For Finance, use `Grants Modify access to \\DC01\Finance$`.

   ![Add DL-FS-Finance-Modify description](./screenshots/14-add-dl-fs-finance-modify-description.png)

7. In the **Type** column, verify **Security Group - Global** for all five `-Users` groups and **Security Group - Domain Local** for all five `-Modify` groups.

   ![ADUC lists the five Global department groups, five Domain Local Modify groups and optional CorpAssets group](./screenshots/15-resource-permission-groups-with-descriptions.png)

## Step 2: Nest Global groups into resource groups

1. Open **Properties > Members** for `DL-FS-HR-Modify` and confirm the list is empty.

   ![Open DL-FS-HR-Modify properties](./screenshots/16-open-dl-fs-hr-modify-properties.png)

   ![DL-FS-HR-Modify members before add](./screenshots/17-dl-fs-hr-modify-members-before-add.png)

2. Select **Add**, enter `HR-Users` and select **Check Names**. Confirm the group name, then select **OK**.

   ![Add HR-Users to DL-FS-HR-Modify typed](./screenshots/18-add-hr-users-to-dl-fs-hr-modify-typed.png)

   ![Add HR-Users Check Names](./screenshots/19-add-hr-users-check-names.png)

3. Verify that `HR-Users` appears under **Members**, then select **Apply**.

   ![HR-Users added to DL-FS-HR-Modify](./screenshots/20-hr-users-added-to-dl-fs-hr-modify.png)

4. Repeat for IT, Operations and Sales. **Leave `DL-FS-Finance-Modify` empty until Step 7** to reproduce the access issue.

### Optional: CorpAssets resource group

1. In `DL-FS-CorpAssets-Read`, open **Properties > Members > Add**. Enter the five departmental `-Users` groups, separated by semicolons.

   ![Add department groups to CorpAssets Read typed](./screenshots/21-add-department-groups-to-corpassets-read-typed.png)

2. Select **Check Names**, verify that all five names resolve and select **OK**.

   ![Department groups CorpAssets Check Names](./screenshots/22-department-groups-corpassets-check-names.png)

3. Apply the change and verify all five memberships.

   ![Department groups added to CorpAssets Read](./screenshots/23-department-groups-added-to-corpassets-read.png)

---

## Step 3: Create the folder structure

1. On `DC01`, create `C:\Shares\Departments` in File Explorer.

   ![Shares folder created on DC01](./screenshots/24-shares-folder-created-on-dc01.png)

   ![Departments folder created in Shares](./screenshots/25-departments-folder-created-in-shares.png)

2. Under `Departments`, create `Finance`, `HR`, `IT`, `Operations` and `Sales`.

   ![Department folders created](./screenshots/26-department-folders-created.png)

## Step 4: Configure departmental NTFS permissions

1. Right-click `C:\Shares\Departments\HR` and select **Properties**.

   ![Open HR folder properties](./screenshots/29-open-hr-folder-properties.png)

2. Open **Security > Advanced** and review the folder path and inherited entries.

   ![HR folder Security before permission change](./screenshots/30-hr-folder-security-before-permission-change.png)

   ![HR Advanced Security before inheritance change](./screenshots/31-hr-advanced-security-before-inheritance-change.png)

3. Select **Disable inheritance**, then **Convert inherited permissions into explicit permissions on this object**.

   ![Disable HR inheritance options](./screenshots/32-disable-hr-inheritance-options.png)

4. Verify **Inherited from** shows `None`.

   ![HR inherited permissions converted to explicit](./screenshots/33-hr-inherited-permissions-converted-to-explicit.png)

5. Select the following entries one at a time and click **Remove**.

   - `CORP\Users` (**Read & execute**)
   - `CREATOR OWNER` (**Full control**)
   - `CORP\Users` (**Special**)

   <details>
   <summary>View the three NTFS entries to remove from the HR folder</summary>

   ![The Read & execute entry for CORP\Users is selected for removal](./screenshots/34-select-corp-users-read-execute-permission.png)

   ![The Full control entry for CREATOR OWNER is selected for removal](./screenshots/35-select-creator-owner-permission.png)

   ![The Special entry for CORP\Users is selected for removal](./screenshots/36-select-corp-users-special-permission.png)

   </details>

6. Verify that only SYSTEM and Administrators remain, both with **Full control**.

   ![Only SYSTEM and Administrators remain on the HR folder, both with Full control](./screenshots/37-hr-broad-user-permissions-removed.png)

7. Choose **Add > Select a principal**. Enter `DL-FS-HR-Modify`, select **Check Names** and confirm the group with **OK**.

    ![Select principal for HR NTFS permission](./screenshots/38-select-principal-for-hr-ntfs-permission.png)

    ![Enter DL-FS-HR-Modify principal](./screenshots/39-enter-dl-fs-hr-modify-principal.png)

    ![DL-FS-HR-Modify principal resolved](./screenshots/40-dl-fs-hr-modify-principal-resolved.png)

8. Set **Type** to **Allow**. Under **Applies to**, choose **This folder, subfolders and files**. Select **Modify**, then **OK**.

    ![Configure DL-FS-HR-Modify NTFS permission](./screenshots/41-configure-dl-fs-hr-modify-ntfs-permission.png)

9. Verify that SYSTEM and Administrators have **Full control** and `DL-FS-HR-Modify` has **Modify**. All three entries should show **None** under **Inherited from**. Select **Apply**, then **OK**.

    ![HR NTFS permissions before apply](./screenshots/42-hr-ntfs-permissions-before-apply.png)

10. Repeat for Finance, IT, Operations and Sales with each department’s `-Modify` group. The Finance group gets NTFS Modify permission while its membership remains empty.

    ![Finance NTFS permissions before apply](./screenshots/43-finance-ntfs-permissions-before-apply.png)

## Step 5: Create and verify SMB shares

1. On the HR folder, open **Properties > Sharing > Advanced Sharing**.

   ![Open HR Advanced Sharing](./screenshots/44-open-hr-advanced-sharing.png)

2. Enable **Share this folder**, name the share `HR$` and open **Permissions**. The `$` suffix hides the share from browsing without restricting access.

   ![Configure HR hidden share](./screenshots/45-configure-hr-hidden-share.png)

3. Remove the default **Everyone** Read entry.

   ![HR share permissions before change](./screenshots/46-hr-share-permissions-before-change.png)

4. Add `Authenticated Users`.

   ![Authenticated Users Check Names](./screenshots/47-authenticated-users-check-names.png)

5. Add `Administrators` and allow **Full Control**.

   ![HR share Administrators Full Control](./screenshots/48-hr-share-administrators-full-control.png)

6. Allow **Change** and **Read** for `Authenticated Users`. NTFS permissions restrict access by department.

   ![HR share Authenticated Users Change Read](./screenshots/49-hr-share-authenticated-users-change-read.png)

7. Apply Advanced Sharing and verify the UNC path `\\DC01\HR$`.

   ![HR hidden share created](./screenshots/50-hr-hidden-share-created.png)

8. Repeat for Finance, IT, Operations and Sales using the share names in the table. Verify `\\DC01\Finance$` exists.

   ![Finance hidden share created](./screenshots/51-finance-hidden-share-created.png)

9. On `DC01`, open PowerShell as administrator and run these commands.

   ```powershell
   Get-SmbShare
   Get-SmbShareAccess -Name "Finance$"
   icacls "C:\Shares\Departments\Finance"
   ```

10. Verify the share paths, SMB permissions and NTFS permissions before testing Finance access.

    - Each of the five departmental shares points to its folder under `C:\Shares\Departments`.
    - On the **Finance share**, Administrators have Full access and Authenticated Users have Change access.
    - On the **Finance folder**, SYSTEM and Administrators have Full Control `(F)` and `CORP\DL-FS-Finance-Modify` has Modify `(M)`.

    ![PowerShell lists all five departmental shares and their paths, then shows the Finance SMB and NTFS permissions](./screenshots/53-finance-share-and-ntfs-permissions-verified.png)

---

## Step 6: Reproduce and diagnose Finance Access Denied

1. On `WIN11-CLIENT01`, sign in as `CORP\lmorgan` and complete the initial password change if prompted.

   ![Finance user domain sign-in](./screenshots/54-finance-user-domain-sign-in.png)

   ![Finance user required password change](./screenshots/55-finance-user-required-password-change.png)

2. Open `\\DC01\Finance$` from **Run**.

   ![Open Finance hidden share path](./screenshots/56-open-finance-hidden-share-path.png)

3. Confirm the **Network Error** that says you do not have permission to access `\\DC01\Finance$`. The share exists, so check the user’s identity and group membership before changing permissions.

   ![Network Error reports that the Finance user lacks permission to access the Finance share.](./screenshots/57-finance-user-access-denied.png)

4. Check the current session in Command Prompt.
   
   ```cmd
   whoami
   whoami /groups | findstr /i "Finance"
   ```
   
   `corp\lmorgan` belongs to `CORP\Finance-Users`, but `DL-FS-Finance-Modify` is missing from the session.

   ![Finance user identity and group membership verified](./screenshots/58-finance-user-identity-and-group-membership-verified.png)

   The share allows authenticated users to make changes. Check the Finance folder’s NTFS permissions to see why Lauren is still blocked.

5. On `DC01`, open **Properties > Security > Advanced > Effective Access** for the Finance folder.

   - Choose **Select a user**, enter `lmorgan` and select **Check Names**.
   - Confirm Lauren Morgan, then select **OK > View effective access**.

   ![Select Finance user for Effective Access](./screenshots/59-select-finance-user-for-effective-access.png)

6. Verify that all 14 permissions show a red X. Lauren Morgan has **no effective permissions** on the Finance folder.

   ![All 14 permissions show a red X for Lauren Morgan on the Finance folder](./screenshots/60-finance-user-effective-access-before-fix.png)

## Step 7: Correct the missing Finance group nesting

1. In ADUC, open `DL-FS-Finance-Modify > Properties > Members`. The group has NTFS Modify permission on the folder, but its member list is empty.

   ![DL-FS-Finance-Modify members before fix](./screenshots/61-dl-fs-finance-modify-members-before-fix.png)

2. Select **Add** and enter `Finance-Users`.

   ![Enter Finance-Users for group nesting](./screenshots/62-enter-finance-users-for-group-nesting.png)

3. Select **Check Names**, then **OK**. Verify `Finance-Users` appears under **Members** and select **Apply**.

   ![Finance-Users appears in the Members list for DL-FS-Finance-Modify with Apply highlighted](./screenshots/63-finance-users-added-to-dl-fs-finance-modify.png)

## Step 8: Verify restored Finance access

Sign out of `WIN11-CLIENT01` and sign back in as `CORP\lmorgan` to refresh group membership.

1. Verify that Lauren can open `\\DC01\Finance$`.

   ![Enter Finance share path after fix](./screenshots/64-enter-finance-share-path-after-fix.png)

   ![Finance share access restored](./screenshots/65-finance-share-access-restored.png)

2. In File Explorer, enable **View > Show > File name extensions**. In the share, select **New > Text Document** and name the file `finance-access-test.txt`.

   ![Finance user create text document](./screenshots/66-finance-user-create-text-document.png)

3. Add text, save the file and verify that its size is greater than zero.

   ![Finance user create and edit access verified](./screenshots/67-finance-user-create-and-edit-access-verified.png)

4. Delete `finance-access-test.txt`, confirm permanent deletion and verify that the file disappears from the share.

   ![Finance user delete access test](./screenshots/68-finance-user-delete-access-test.png)

   ![Finance user delete access verified](./screenshots/69-finance-user-delete-access-verified.png)

5. On `DC01`, check Lauren Morgan’s **Effective Access** again.

   - Lauren now has **List folder / read data**, **Create files / write data** and **Delete**.
   - Lauren deleted the test file. Windows allows deletion with **Delete** on the file or **Delete subfolders and files** on its parent folder.
   - **Change permissions** and **Take ownership** remain unavailable.

   ![Lauren Morgan can read, write and delete files, while Full control and Change permissions remain unavailable](./screenshots/70-finance-user-effective-access-after-fix.png)

## Step 9: Test cross-department access

1. On `WIN11-CLIENT01`, sign out of the Finance account and sign in as `CORP\hkim`.

   ![HR user domain sign-in](./screenshots/71-hr-user-domain-sign-in.png)

2. Verify that `\\DC01\HR$` opens.

   ![Enter HR share path](./screenshots/72-enter-hr-share-path.png)

   ![HR user authorized share access](./screenshots/73-hr-user-authorized-share-access.png)

3. With the same account, open `\\DC01\Finance$` and verify the same permission error.

   ![Enter Finance share path as HR user](./screenshots/74-enter-finance-share-path-as-hr-user.png)

   ![Network Error reports that the HR user lacks permission to access the Finance share.](./screenshots/75-hr-user-finance-share-access-denied.png)

## Step 10: Validate the final configuration

Run these checks in Windows PowerShell on `DC01`.

1. Verify that each `-Modify` group contains the matching departmental `-Users` group.

   ```powershell
   $groups = @(
       "DL-FS-HR-Modify",
       "DL-FS-Finance-Modify",
       "DL-FS-IT-Modify",
       "DL-FS-Operations-Modify",
       "DL-FS-Sales-Modify"
   )

   $groups | ForEach-Object {
       $group = $_

       [PSCustomObject]@{
           PermissionGroup = $group
           NestedGroup = (
               Get-ADGroupMember -Identity $group |
               Select-Object -ExpandProperty SamAccountName
           ) -join ", "
       }
   } | Format-Table -AutoSize
   ```

   ![Department group nesting verified](./screenshots/76-department-group-nesting-verified.png)

2. Verify that all five shares grant Administrators Full and Authenticated Users Change. No share should list `Everyone`.

   ```powershell
   $shares = @(
       "HR$",
       "Finance$",
       "IT$",
       "Operations$",
       "Sales$"
   )

   $shares | ForEach-Object {
       $share = $_

       Get-SmbShareAccess -Name $share | ForEach-Object {
           [PSCustomObject]@{
               Share   = $share
               Account = $_.AccountName
               Access  = $_.AccessRight
               Type    = $_.AccessControlType
           }
       }
   } | Sort-Object Share, Account | Format-Table -AutoSize
   ```

   Expect two Allow entries per share, ten in total.

   ![Five department share permissions verified](./screenshots/77-five-department-share-permissions-verified.png)

3. Check each department’s NTFS entry for `Modify, Synchronize` rights, `Inherited = False` and `Type = Allow`.

   ```powershell
   $folders = 'HR','Finance','IT','Operations','Sales'
   $folders | ForEach-Object {
       $folder = $_
       $path = Join-Path 'C:\Shares\Departments' $folder
       $group = "CORP\DL-FS-$folder-Modify"
       $entries = @((Get-Acl -LiteralPath $path -ErrorAction Stop).Access |
           Where-Object { $_.IdentityReference.Value -eq $group })
       if ($entries.Count -eq 0) {
           Write-Warning "Missing $group on $path"
       }
       foreach ($entry in $entries) {
           [pscustomobject]@{
               Folder = $folder
               Principal = $entry.IdentityReference.Value
               Rights = $entry.FileSystemRights
               Inherited = $entry.IsInherited
               Type = $entry.AccessControlType
           }
       }
   } | Format-Table -AutoSize
   ```

   Each folder should appear once with its matching `-Modify` group.

   ![Five department NTFS permissions verified](./screenshots/78-five-department-ntfs-acl-all-matches-verified.png)

---

## Results

| Test | Result |
|---|---|
| Finance before fix | Access Denied |
| Root cause | Missing Finance-Users membership in DL-FS-Finance-Modify |
| Resolution | Added `Finance-Users` to the group that already had NTFS Modify access, then signed back in |
| Finance after fix | Open, create, edit, save and delete succeeded |
| HR after fix | Opened the HR share and received Access Denied on the Finance share |

PowerShell confirmed the expected group nesting, SMB permissions and explicit NTFS Modify entries across all five departments.

## References

- [AD security groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-security-groups)
- [SMB share permissions](https://learn.microsoft.com/en-us/powershell/module/smbshare/new-smbshare?view=windowsserver2022-ps)
