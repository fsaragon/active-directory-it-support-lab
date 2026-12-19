# Lab 05: Group Policy & Account Lockout

Group Policy was configured to lock domain accounts after three failed sign-in attempts. To test the policy, I triggered an account lockout, restored access through ADUC and verified successful sign-in.

---

## Step 1: Open the domain policy

Use the domain-joined client from Lab 04. Have a separate administrator account and the test user's current password ready.

1. On `DC01`, open **Server Manager > Tools > Group Policy Management**.

   ![Open Group Policy Management from DC01](./screenshots/59-open-group-policy-management-from-dc01.png)

2. Expand the forest and **Domains > corp.local**.

   ![Expand domain in Group Policy Management](./screenshots/60-expand-domain-in-group-policy-management.png)

3. Right-click **Default Domain Policy** and select **Edit**.

   ![Edit Default Domain Policy](./screenshots/61-edit-default-domain-policy.png)

## Step 2: Configure the account lockout policy

1. In Group Policy Management Editor, navigate to:
   
   ```text
   Computer Configuration
     Policies
       Windows Settings
         Security Settings
           Account Policies
             Account Lockout Policy
   ```

   ![Navigate to Account Lockout Policy](./screenshots/62-navigate-to-account-lockout-policy.png)

2. Record the current settings. My threshold was `0 invalid logon attempts` (disabled). **Account lockout duration** and **Reset account lockout counter after** both showed **Not Defined**.

   ![Account lockout policy settings before change](./screenshots/63-account-lockout-policy-settings-before-change.png)

3. Open **Account lockout threshold**, check **Define this policy setting** if needed, then enter `3` invalid logon attempts and select **OK** or **Apply**.

   ![Set account lockout threshold to 3](./screenshots/64-set-account-lockout-threshold-to-3.png)

4. Accept the suggested 30-minute lockout duration and counter reset interval.

   ![Suggested lockout duration settings](./screenshots/65-suggested-lockout-duration-settings.png)

5. Verify the resulting policy:
   
   - **Account lockout threshold:** 3 invalid attempts
   - **Account lockout duration:** 30 minutes
   - **Reset account lockout counter after:** 30 minutes

   ![Account lockout policy configured](./screenshots/66-account-lockout-policy-configured.png)

The threshold sets the number of failed attempts allowed before lockout. The duration sets how long the account stays locked. The reset interval clears the failed-attempt counter after a period without failures.

## Step 3: Refresh Group Policy

1. On `WIN11-CLIENT01`, open Command Prompt and run:
   
   ```cmd
   gpupdate /force
   ```

   ![gpupdate force after lockout policy](./screenshots/67-gpupdate-force-after-lockout-policy.png)

2. Repeat on `DC01` and confirm the update completes.

   ![gpupdate force on DC01 after lockout policy](./screenshots/68-gpupdate-force-on-dc01-after-lockout-policy.png)

The domain controller enforces domain account lockout policy.

## Step 4: Test account lockout

On the client, attempt to sign in as `CORP\hkim` using an incorrect password three times. The third failed attempt reaches the threshold. The lockout message may appear on a subsequent sign-in attempt.

![hkim account locked after invalid passwords](./screenshots/69-hkim-account-locked-after-invalid-passwords.png)

## Step 5: Unlock the account

1. On `DC01`, open ADUC, locate `Company > Departments > HR > Hana Kim`, and open **Properties**.

   ![Open hkim properties for unlock](./screenshots/70-open-hkim-properties-for-unlock.png)

2. Select **Account** and verify the account is locked.

   ![hkim account locked in ADUC](./screenshots/71-hkim-account-locked-in-aduc.png)

3. Select **Unlock account**, then **Apply** or **OK**.

   ![Unlock hkim account click Apply](./screenshots/72-unlock-hkim-account-click-apply.png)

## Step 6: Verify sign-in after recovery

1. Return to the client and sign in as `CORP\hkim` using the correct password.

   ![hkim sign-in after unlock password entered](./screenshots/73-hkim-sign-in-after-unlock-password-entered.png)

2. Wait for the user profile to load.

   ![hkim welcome after unlock](./screenshots/74-hkim-welcome-after-unlock.png)

   Once the desktop loads, run `whoami` in Command Prompt to confirm `corp\hkim`.

   ![hkim desktop after unlock](./screenshots/75-hkim-desktop-after-unlock.png)

Investigate repeated lockouts before unlocking again. Restore the previous policy after testing if needed.

---

## Results

- Verified a three-attempt lockout and successful sign-in after manual recovery in ADUC.

The three-attempt threshold is for the lab. Only manual recovery was tested; automatic unlocking, counter reset timing and event logs were not.

Identity check: `whoami` returned `corp\hkim`.

![whoami sign-in check](./screenshots/76-hkim-whoami-sign-in.png)

## References

- [Account lockout threshold guidance](https://learn.microsoft.com/en-us/services-hub/health/remediation-steps-ad/set-the-account-lockout-threshold-to-the-recommended-value)

[Next: SMB File Shares & NTFS Permissions ➔](../06-smb-ntfs-permissions/README.md)
