# Lab 05: Group Policy & Account Lockout

Group Policy was configured to lock domain accounts after three failed sign-in attempts. To test the policy, I triggered an account lockout, restored access through ADUC and verified successful sign-in.

The lockout test runs on `WIN11-CLIENT01` as `CORP\hkim`. The unlock runs in ADUC on `DC01`.

---

## Step 1: Open the domain policy

1. On `DC01`, open **Server Manager > Tools > Group Policy Management**.

   ![Open Group Policy Management from DC01](./screenshots/59-open-group-policy-management-from-dc01.png)

2. Expand the forest and open **Domains > corp.local**.

   ![Expand domain in Group Policy Management](./screenshots/60-expand-domain-in-group-policy-management.png)

3. Right-click **Default Domain Policy** and select **Edit**.

   ![Edit Default Domain Policy](./screenshots/61-edit-default-domain-policy.png)

## Step 2: Configure the account lockout policy

1. In Group Policy Management Editor, open **Account Lockout Policy**.
   
   ```text
   Computer Configuration
     Policies
       Windows Settings
         Security Settings
           Account Policies
             Account Lockout Policy
   ```

   ![Navigate to Account Lockout Policy](./screenshots/62-navigate-to-account-lockout-policy.png)

2. Record the original settings. The threshold was `0` (lockout disabled), and both time settings were **Not Defined**.

   ![Account lockout policy settings before change](./screenshots/63-account-lockout-policy-settings-before-change.png)

3. Open **Account lockout threshold**, enable **Define this policy setting** and set the threshold to `3` invalid attempts. Select **OK**.

   I chose three attempts so I could quickly trigger a lockout and test account recovery in the lab.

   ![Set account lockout threshold to 3](./screenshots/64-set-account-lockout-threshold-to-3.png)

4. In **Suggested Value Changes**, confirm both settings are **30 minutes** and select **OK**.

   ![Suggested lockout duration settings](./screenshots/65-suggested-lockout-duration-settings.png)

5. Verify the policy settings.
   
   - **Account lockout threshold:** 3 invalid attempts
   - **Account lockout duration:** 30 minutes
   - **Reset account lockout counter after:** 30 minutes

   ![Account lockout policy configured](./screenshots/66-account-lockout-policy-configured.png)

## Step 3: Refresh Group Policy

1. On `WIN11-CLIENT01`, sign in as `CORP\hkim`. Open Command Prompt and run the following command.
   
   ```cmd
   gpupdate /force
   ```

   ![gpupdate force after lockout policy](./screenshots/67-gpupdate-force-after-lockout-policy.png)

2. Run `gpupdate /force` in Command Prompt on `DC01`, which enforces the domain lockout policy. Verify that both **Computer Policy** and **User Policy** updated successfully on each machine.

   ![gpupdate force on DC01 after lockout policy](./screenshots/68-gpupdate-force-on-dc01-after-lockout-policy.png)

## Step 4: Test account lockout

Sign out of `WIN11-CLIENT01`. At the sign-in screen, select **Hana Kim** or choose **Other user** and enter `CORP\hkim`. Enter an incorrect password three times. The lockout message may appear on a subsequent sign-in attempt.

![hkim account locked after invalid passwords](./screenshots/69-hkim-account-locked-after-invalid-passwords.png)

## Step 5: Unlock the account

1. On `DC01`, open Hana Kim’s properties in **ADUC > Company > Departments > HR**.

   ![Open hkim properties for unlock](./screenshots/70-open-hkim-properties-for-unlock.png)

2. On the **Account** tab, check for the lockout message beside **Unlock account**.

   ![hkim account locked in ADUC](./screenshots/71-hkim-account-locked-in-aduc.png)

3. Select **Unlock account**, then **Apply** or **OK**.

   ![Unlock hkim account click Apply](./screenshots/72-unlock-hkim-account-click-apply.png)

## Step 6: Verify sign-in after recovery

1. On `WIN11-CLIENT01`, sign in as `CORP\hkim` with the correct password.

   ![hkim sign-in after unlock password entered](./screenshots/73-hkim-sign-in-after-unlock-password-entered.png)

2. In Command Prompt, verify that `whoami` returns `corp\hkim`.

   ![The whoami command returns corp\hkim after the unlock](./screenshots/76-hkim-whoami-sign-in.png)

---

## Results

- Configured a three-attempt lockout threshold, reproduced the lockout and unlocked Hana Kim’s account in ADUC.
- Confirmed the recovered session belonged to `corp\hkim` using `whoami`.

[Next: SMB File Shares & NTFS Permissions ➔](../06-smb-ntfs-permissions/README.md)
