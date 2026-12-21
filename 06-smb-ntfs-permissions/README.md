# Lab 06: SMB File Shares & NTFS Permissions

To manage file access across five departments, I implemented the AGDLP model with SMB shares and NTFS permissions. This allows IT staff to manage employee access through group membership without modifying folder permissions.

```text
User account → Global department group → Domain Local resource group → NTFS permission
```

## Configuration

The shares are hosted on DC01 under `C:\Shares\Departments`. Apply these permissions only to new, empty lab folders. In production, use a separate member file server rather than a domain controller.

| Department | Global group | Domain Local permission group | SMB path |
|---|---|---|---|
| HR | HR-Users | DL-FS-HR-Modify | `\\DC01\HR$` |
| Finance | Finance-Users | DL-FS-Finance-Modify | `\\DC01\Finance$` |
| IT | IT-Users | DL-FS-IT-Modify | `\\DC01\IT$` |
| Operations | Operations-Users | DL-FS-Operations-Modify | `\\DC01\Operations$` |
| Sales | Sales-Users | DL-FS-Sales-Modify | `\\DC01\Sales$` |

---

## Step 1: Create resource permission groups

1. On `DC01`, sign in as an authorized administrator, open ADUC and right-click **Company > Groups**. Select **New > Group**.

   ![Create HR resource group menu](./screenshots/05-create-hr-resource-group-menu.png)

2. Enter `DL-FS-HR-Modify`, choose **Domain Local** scope and **Security** type, then select **OK**.

   ![Configure DL-FS-HR-Modify group](./screenshots/06-configure-dl-fs-hr-modify-group.png)

3. Open the new group's **Properties**.

   ![Open DL-FS-HR-Modify properties](./screenshots/07-open-dl-fs-hr-modify-properties.png)

4. On **General**, enter the description `Grants Modify access to \\DC01\HR$` and select **Apply**.

   ![Add DL-FS-HR-Modify description](./screenshots/08-add-dl-fs-hr-modify-description.png)

5. Repeat the group creation for `DL-FS-Finance-Modify`.

   ![Configure DL-FS-Finance-Modify group](./screenshots/09-configure-dl-fs-finance-modify-group.png)

6. Create `DL-FS-IT-Modify`.

   ![Configure DL-FS-IT-Modify group](./screenshots/10-configure-dl-fs-it-modify-group.png)

7. Create `DL-FS-Operations-Modify`.

   ![Configure DL-FS-Operations-Modify group](./screenshots/11-configure-dl-fs-operations-modify-group.png)

8. Create `DL-FS-Sales-Modify`.

   ![Configure DL-FS-Sales-Modify group](./screenshots/12-configure-dl-fs-sales-modify-group.png)

9. **Optional.** Create the Domain Local security group `DL-FS-CorpAssets-Read`. I reserved it for a future `\\DC01\CorpAssets$` share.

   ![Creating the optional DL-FS-CorpAssets-Read security group](./screenshots/13-configure-dl-fs-corpassets-read-group.png)

10. Give each department’s resource group the matching description. For Finance, enter `Grants Modify access to \\DC01\Finance$`.

    ![Add DL-FS-Finance-Modify description](./screenshots/14-add-dl-fs-finance-modify-description.png)

11. In the **Groups** OU, check the **Type** column. The five `-Users` groups should be Global security groups and the five `-Modify` groups should be Domain Local security groups.

    ![ADUC lists the five Global department groups, five Domain Local Modify groups and optional CorpAssets group](./screenshots/15-resource-permission-groups-with-descriptions.png)

## Step 2: Nest Global groups into resource groups

1. Open `DL-FS-HR-Modify` properties.

   ![Open DL-FS-HR-Modify properties](./screenshots/16-open-dl-fs-hr-modify-properties.png)

2. Select **Members** and verify the initial list is empty.

   ![DL-FS-HR-Modify members before add](./screenshots/17-dl-fs-hr-modify-members-before-add.png)

3. Select **Add** and enter `HR-Users`.

   ![Add HR-Users to DL-FS-HR-Modify typed](./screenshots/18-add-hr-users-to-dl-fs-hr-modify-typed.png)

4. Select **Check Names** and verify the resolved group.

   ![Add HR-Users Check Names](./screenshots/19-add-hr-users-check-names.png)

5. Select **OK**, then **Apply**. Verify HR-Users is a member of DL-FS-HR-Modify.

   ![HR-Users added to DL-FS-HR-Modify](./screenshots/20-hr-users-added-to-dl-fs-hr-modify.png)

6. Repeat for IT, Operations and Sales. **Leave `DL-FS-Finance-Modify` empty until Step 7** to reproduce the access issue.

### Optional: CorpAssets resource group

1. If you created `DL-FS-CorpAssets-Read` in Step 1, open **Properties > Members > Add** for that group. Enter all five department Global group names, separated by semicolons.

   ![Add department groups to CorpAssets Read typed](./screenshots/21-add-department-groups-to-corpassets-read-typed.png)

2. Select **Check Names** and confirm all five resolve.

   ![Department groups CorpAssets Check Names](./screenshots/22-department-groups-corpassets-check-names.png)

3. Select **OK**, then **Apply** and verify the five memberships.

   ![Department groups added to CorpAssets Read](./screenshots/23-department-groups-added-to-corpassets-read.png)

---

## Step 3: Create the folder structure

1. On DC01, open File Explorer and create `C:\Shares`.

   ![Shares folder created on DC01](./screenshots/24-shares-folder-created-on-dc01.png)

   Inside Shares, create `Departments`.

   ![Departments folder created in Shares](./screenshots/25-departments-folder-created-in-shares.png)

   Create `Finance`, `HR`, `IT`, `Operations` and `Sales` inside Departments. Verify all five folders are under `C:\Shares\Departments`.

   ![Department folders created](./screenshots/26-department-folders-created.png)

## Step 4: Configure departmental NTFS permissions

1. Right-click `C:\Shares\Departments\HR` and select **Properties**.

   ![Open HR folder properties](./screenshots/29-open-hr-folder-properties.png)

2. Select **Security** and review all existing inherited entries before removing any permissions.

   ![HR folder Security before permission change](./screenshots/30-hr-folder-security-before-permission-change.png)

   Select **Advanced** and verify the folder path before changing permissions.

   ![HR Advanced Security before inheritance change](./screenshots/31-hr-advanced-security-before-inheritance-change.png)

3. Select **Disable inheritance**, then **Convert inherited permissions into explicit permissions on this object**.

   ![Disable HR inheritance options](./screenshots/32-disable-hr-inheritance-options.png)

4. Verify **Inherited from** shows `None`.

   ![HR inherited permissions converted to explicit](./screenshots/33-hr-inherited-permissions-converted-to-explicit.png)

5. Select the `CORP\Users` Read and execute entry and select **Remove**.

   ![Select CORP Users Read Execute permission](./screenshots/34-select-corp-users-read-execute-permission.png)

   Remove the `CREATOR OWNER` entry.

   ![Select CREATOR OWNER permission](./screenshots/35-select-creator-owner-permission.png)

   Remove the remaining `CORP\Users` Special entry.

   ![Select CORP Users special permission](./screenshots/36-select-corp-users-special-permission.png)

6. Verify SYSTEM and Administrators retain Full Control. Do not remove these entries.

   ![HR broad user permissions removed](./screenshots/37-hr-broad-user-permissions-removed.png)

7. Select **Add > Select a principal**.

    ![Select principal for HR NTFS permission](./screenshots/38-select-principal-for-hr-ntfs-permission.png)

   Enter `DL-FS-HR-Modify`.

    ![Enter DL-FS-HR-Modify principal](./screenshots/39-enter-dl-fs-hr-modify-principal.png)

   Select **Check Names** and **OK**.

    ![DL-FS-HR-Modify principal resolved](./screenshots/40-dl-fs-hr-modify-principal-resolved.png)

8. Set **Type** to Allow, **Applies to** to This folder, subfolders and files, and select **Modify** under Basic permissions. Select **OK**.

    ![Configure DL-FS-HR-Modify NTFS permission](./screenshots/41-configure-dl-fs-hr-modify-ntfs-permission.png)

9. Verify the explicit entries: SYSTEM Full Control, Administrators Full Control and DL-FS-HR-Modify Modify. Select **Apply** and **OK**.

    ![HR NTFS permissions before apply](./screenshots/42-hr-ntfs-permissions-before-apply.png)

10. Repeat for Finance, IT, Operations and Sales, substituting the matching Domain Local group. Grant `DL-FS-Finance-Modify` NTFS Modify access, but leave its membership empty until Step 7.

    ![Finance NTFS permissions before apply](./screenshots/43-finance-ntfs-permissions-before-apply.png)

## Step 5: Create and verify SMB shares

1. On the HR folder, open **Properties > Sharing > Advanced Sharing**.

   ![Open HR Advanced Sharing](./screenshots/44-open-hr-advanced-sharing.png)

2. Enable **Share this folder**, set **Share name** to `HR$`, and open **Permissions**. The dollar suffix hides the share from ordinary browsing; it does not secure access.

   ![Configure HR hidden share](./screenshots/45-configure-hr-hidden-share.png)

3. Remove the default **Everyone** Read entry.

   ![HR share permissions before change](./screenshots/46-hr-share-permissions-before-change.png)

4. Select **Add**, enter `Authenticated Users`, select **Check Names**, then **OK**.

   ![Authenticated Users Check Names](./screenshots/47-authenticated-users-check-names.png)

5. Select **Add**, enter `Administrators`, then select **Check Names > OK**. Select **Administrators** and check **Allow** for **Full Control**.

   ![HR share Administrators Full Control](./screenshots/48-hr-share-administrators-full-control.png)

6. Grant Authenticated Users **Allow: Change** and **Read**. Apply the share permissions. NTFS permissions still restrict department access.

   ![HR share Authenticated Users Change Read](./screenshots/49-hr-share-authenticated-users-change-read.png)

7. Apply Advanced Sharing and verify the UNC path `\\DC01\HR$`.

   ![HR hidden share created](./screenshots/50-hr-hidden-share-created.png)

8. Repeat for Finance, IT, Operations and Sales with the names in the configuration table. Verify `\\DC01\Finance$` exists.

   ![Finance hidden share created](./screenshots/51-finance-hidden-share-created.png)

9. Open elevated PowerShell on DC01 and run:
   
   ```powershell
   Get-SmbShare
   ```
   
   Match `Finance$`, `HR$`, `IT$`, `Operations$` and `Sales$` to their respective folders under `C:\Shares\Departments`.

   ![Five department SMB shares verified](./screenshots/52-five-department-smb-shares-verified.png)

10. Before testing the Finance user, inspect the share permissions and folder ACL:
    
    ```powershell
    Get-SmbShareAccess -Name "Finance$"
    ```
    
    ```cmd
    icacls "C:\Shares\Departments\Finance"
    ```
    
    - **SMB** grants Administrators Full and Authenticated Users Change.

    - **NTFS** grants SYSTEM and Administrators Full Control `(F)` and `CORP\DL-FS-Finance-Modify` Modify `(M)`.

    ![Finance share and NTFS permissions verified](./screenshots/53-finance-share-and-ntfs-permissions-verified.png)

---

## Step 6: Reproduce and diagnose Finance Access Denied

1. On WIN11-CLIENT01, sign in as `CORP\lmorgan`.

   ![Finance user domain sign-in](./screenshots/54-finance-user-domain-sign-in.png)

2. Complete the initial password change if prompted.

   ![Finance user required password change](./screenshots/55-finance-user-required-password-change.png)

3. Press **Windows + R** to open Run, enter `\\DC01\Finance$` and select **OK**.

   ![Open Finance hidden share path](./screenshots/56-open-finance-hidden-share-path.png)

4. Confirm the Access Denied message. Since the share exists, check the user's identity and permissions before changing the ACL.

   ![Finance user Access Denied](./screenshots/57-finance-user-access-denied.png)

5. Open Command Prompt and run:
   
   ```cmd
   whoami
   whoami /groups | findstr /i "Finance"
   ```
   
   The output identifies `corp\lmorgan` as a member of `CORP\Finance-Users`. The resource group `DL-FS-Finance-Modify` is missing from the list. Check its membership in ADUC.

   ![Finance user identity and group membership verified](./screenshots/58-finance-user-identity-and-group-membership-verified.png)

6. On DC01, open the Finance folder's **Properties > Security > Advanced > Effective Access**.

   - Click **Select a user**, enter `lmorgan` and click **Check Names**.
   - Confirm the name resolves to Lauren Morgan, then select **OK > View effective access**.

   ![Select Finance user for Effective Access](./screenshots/59-select-finance-user-for-effective-access.png)

7. **Effective Access** shows a red X for every permission on the Finance folder. Lauren Morgan cannot list its contents or read, create or delete files.

   ![All 14 permissions show a red X for Lauren Morgan on the Finance folder](./screenshots/60-finance-user-effective-access-before-fix.png)

## Step 7: Correct the missing Finance group nesting

1. In ADUC, open `DL-FS-Finance-Modify > Properties > Members`. The Members list is empty. `Finance-Users` is missing from the resource group, which already has NTFS Modify access.

   ![DL-FS-Finance-Modify members before fix](./screenshots/61-dl-fs-finance-modify-members-before-fix.png)

2. Select **Add** and enter `Finance-Users`.

   ![Enter Finance-Users for group nesting](./screenshots/62-enter-finance-users-for-group-nesting.png)

3. Select **Check Names**, confirm the resolved group and select **OK**. In the **Members** tab, verify that `Finance-Users` appears and select **Apply**.

   ![Finance-Users appears in the Members list for DL-FS-Finance-Modify with Apply highlighted](./screenshots/63-finance-users-added-to-dl-fs-finance-modify.png)

## Step 8: Verify restored Finance access

Sign out of `WIN11-CLIENT01` and sign back in as `CORP\lmorgan` to refresh group membership.

1. Open **Run**, enter `\\DC01\Finance$` and select **OK**.

   ![Enter Finance share path after fix](./screenshots/64-enter-finance-share-path-after-fix.png)

2. Verify the folder opens without Access Denied.

   ![Finance share access restored](./screenshots/65-finance-share-access-restored.png)

3. Before creating the file, enable **View > Show > File name extensions** in File Explorer. Then right-click inside the share and select **New > Text Document**.

   ![Finance user create text document](./screenshots/66-finance-user-create-text-document.png)

4. Name the file `finance-access-test.txt`. If `.txt` is already there, keep the extension. Open the file, enter some text and press **Ctrl + S**. Confirm the file size is greater than zero.

   ![Finance user create and edit access verified](./screenshots/67-finance-user-create-and-edit-access-verified.png)

5. Select the test file and delete it. Review the permanent deletion confirmation.

   ![Finance user delete access test](./screenshots/68-finance-user-delete-access-test.png)

   Confirm deletion and verify the file disappears.

   ![Finance user delete access verified](./screenshots/69-finance-user-delete-access-verified.png)

6. On DC01, repeat **Effective Access** for Lauren Morgan. Compare the rows with the results in Step 6.

   - **List folder / read data**, **Create files / write data** and **Delete** now show green checks.
   - **Delete subfolders and files** still shows a red X. The Finance user could still delete the test file.
   - **Change permissions** and **Take ownership** remain unavailable.

   ![Lauren Morgan can read, write and delete files, while Full control and Change permissions remain unavailable](./screenshots/70-finance-user-effective-access-after-fix.png)

## Step 9: Test cross-department access

1. Sign out of the Finance account and sign in as `CORP\hkim`.

   ![HR user domain sign-in](./screenshots/71-hr-user-domain-sign-in.png)

2. Open Run, enter `\\DC01\HR$` and select **OK**.

   ![Enter HR share path](./screenshots/72-enter-hr-share-path.png)

3. Verify HR access succeeds.

   ![HR user authorized share access](./screenshots/73-hr-user-authorized-share-access.png)

4. While signed in as `CORP\hkim`, open **Run**, enter `\\DC01\Finance$` and select **OK**.

   ![Enter Finance share path as HR user](./screenshots/74-enter-finance-share-path-as-hr-user.png)

5. Verify Access Denied.

   ![HR user Finance share access denied](./screenshots/75-hr-user-finance-share-access-denied.png)

## Step 10: Validate the final configuration

Run these checks in Windows PowerShell on `DC01`.

1. Verify each Domain Local group contains its matching Global group.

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

2. Use `Get-SmbShareAccess` to verify the five shares each grant Administrators Full and Authenticated Users Change. Everyone should be absent.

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

   Check the **Share**, **Account**, **Access** and **Type** columns. Each share should have two Allow entries, for a total of ten.

   ![Five department share permissions verified](./screenshots/77-five-department-share-permissions-verified.png)

3. Use `Get-Acl` to check the entry for each department’s Modify group. Look for `Modify, Synchronize` under **Rights**, `False` under **Inherited** and `Allow` under **Type**.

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

   Verify that each of the five folders appears once with the correct department group.

   ![Five department NTFS permissions verified](./screenshots/78-five-department-ntfs-acl-all-matches-verified.png)

---

## Results

| Test | Result |
|---|---|
| Finance before fix | Access Denied |
| Root cause | Missing Finance-Users membership in DL-FS-Finance-Modify |
| Resolution | Added `Finance-Users` to the group that already had NTFS Modify access, then signed back in |
| Finance after fix | Open, create, edit, save and delete succeeded |
| HR after the fix | Opened the HR share and received Access Denied on the Finance share |

PowerShell confirmed the expected group nesting, SMB permissions and explicit NTFS Modify entries across all five departments.

## References

- [AD security groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-security-groups)
- [SMB share permissions](https://learn.microsoft.com/en-us/powershell/module/smbshare/new-smbshare?view=windowsserver2022-ps)
