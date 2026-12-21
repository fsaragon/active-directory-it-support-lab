# Lab 04: Windows Domain Join & Remote Desktop

Incorrect DNS settings prevented the Windows 11 workstation from joining `corp.local` during a simulated failure. After correcting the DNS configuration, I joined the workstation to the domain, verified user sign-in and configured Remote Desktop access for the IT security group.

## Client configuration

| Setting | Value |
|---|---|
| IP address | `10.1.10.3` |
| Subnet mask | `255.255.255.0` |
| Default gateway / alternate DNS | Blank |
| Preferred DNS (simulated failure) | `8.8.8.8` |
| Preferred DNS (corrected) | `10.1.10.2` |

---

## Step 1: Verify DC01 networking and DNS

1. On `DC01`, open Command Prompt and run `ipconfig /all`.

   ![DC01 ipconfig command](./screenshots/01-dc01-ipconfig-command.png)

   ![DC01 uses 10.1.10.2 on AD-Lab and lists the loopback addresses for DNS](./screenshots/02-dc01-ad-lab-ipconfig-verification.png)

2. Verify that **AD-Lab Network** has the IPv4 address `10.1.10.2`. I initially set DC01’s preferred DNS server to `10.1.10.2`. After promotion, DC01 used the loopback addresses `::1` and `127.0.0.1` to query its own DNS service. The workstation reaches that service at `10.1.10.2`.

3. On `DC01`, run `nslookup corp.local` and `nslookup dc01.corp.local`. Both names should resolve to `10.1.10.2`. If either lookup returns the NAT address, review [Lab 01, Step 8](../01-domain-controller-dns/README.md#step-8-configure-and-verify-dns).

## Step 2: Connect the client to AD-Lab

1. Power off `WIN11-CLIENT01` and open its VirtualBox **Settings**.

   ![WIN11 client powered off before network check](./screenshots/05-win11-client-powered-off-before-network-check.png)

2. Open **Network > Adapter 1**. Confirm the initial attachment is NAT.

   ![WIN11 network adapter using NAT from initial VM setup](./screenshots/06-win11-network-adapter-nat-before-ad-lab-change.png)

3. Change **Attached to** to **Internal Network**.

   ![WIN11 select internal network dropdown](./screenshots/07-win11-select-internal-network-dropdown.png)

4. Set **Name** to `AD-Lab`, then confirm **Enable Network Adapter** and **Virtual Cable Connected** are both checked. Select **OK**.

   ![WIN11 network adapter connected to AD-Lab internal network](./screenshots/08-win11-network-adapter-ad-lab-after-change.png)

## Step 3: Configure the client IPv4 settings

1. Sign in as `localadmin` and run `ipconfig /all` in Command Prompt. Before I assigned a static IP, Windows gave the client a `169.254.x.x` address.

   ![WIN11 ipconfig before static IP](./screenshots/09-win11-ipconfig-before-static-ip.png)

2. Open **Command Prompt**, type `ncpa.cpl` and press Enter.

   ![WIN11 open network connections command](./screenshots/10-win11-open-network-connections-command.png)

3. Right-click **Ethernet** and select **Properties**.

   ![WIN11 Ethernet properties menu](./screenshots/11-win11-ethernet-properties-menu.png)

4. Select **Internet Protocol Version 4 (TCP/IPv4)**, then **Properties**.

   ![WIN11 select IPv4 properties](./screenshots/12-win11-select-ipv4-properties.png)

5. Set the static IP from the table and use `8.8.8.8` for the simulated DNS failure. Select **OK**, then **Close**.

   ![WIN11 static IP wrong DNS 8888](./screenshots/13-win11-static-ip-wrong-dns-8888.png)

6. Run `ipconfig /all` and confirm the address is `10.1.10.3` and DNS is `8.8.8.8`.

   ![WIN11 ipconfig shows wrong DNS](./screenshots/14-win11-ipconfig-shows-wrong-dns.png)

---

## Step 4: Reproduce the DNS and domain join failure

1. Run `nslookup corp.local`. Expect the query to fail with the incorrect DNS configuration.

   ![nslookup corp.local fails wrong DNS](./screenshots/15-nslookup-corp-local-fails-wrong-dns.png)

2. Run `nslookup dc01.corp.local`. This query should also fail; the internal network may not reach the public DNS server.

   ![nslookup dc01.corp.local fails wrong DNS](./screenshots/16-nslookup-dc01-corp-local-fails-wrong-dns.png)

### Attempt the domain join

1. On the client, open **Command Prompt**, type `sysdm.cpl` and press Enter.

   ![WIN11 open system properties command](./screenshots/17-win11-open-system-properties-command.png)

2. On **Computer Name**, confirm the client is still in a workgroup, then select **Change**.

   ![WIN11 computer name before domain join](./screenshots/18-win11-computer-name-before-domain-join.png)

3. Under **Member of**, select **Domain**, enter `corp.local` and select **OK**.

   ![Enter corp.local domain with wrong DNS](./screenshots/19-enter-corp-local-domain-with-wrong-dns.png)

4. Verify Windows reports that an Active Directory domain controller cannot be contacted. Select **OK** to dismiss the error.

   ![Domain join failure DNS error](./screenshots/20-domain-join-failure-dns-error.png)

**Diagnosis:** The client could not locate the domain controller because it was using the wrong DNS server.

## Step 5: Correct DNS and retest

1. Return to Ethernet IPv4 properties. Set preferred DNS to `10.1.10.2` and leave alternate DNS blank. Apply the change without altering the static IP.

   ![WIN11 DNS corrected to DC01](./screenshots/21-win11-dns-corrected-to-dc01.png)

2. Run `ipconfig /all` and verify the corrected DNS address.

   ![WIN11 ipconfig shows correct DNS](./screenshots/22-win11-ipconfig-shows-correct-dns.png)

3. On `WIN11-CLIENT01`, run these commands in PowerShell or Command Prompt. The **Server** line identifies the DNS resolver. Check that both answers return `10.1.10.2`.

   ```cmd
   ipconfig /flushdns
   nslookup corp.local
   nslookup dc01.corp.local
   ```

   ![PowerShell shows both names resolving to 10.1.10.2 after the DNS correction](../01-domain-controller-dns/screenshots/44-client-nslookup-after-fix.png)

4. If both names resolve but the domain join still fails, check connectivity with `ping /4 dc01.corp.local`. If the requests time out, check the network connection and ICMP rules.

## Step 6: Join the domain

1. Reopen `sysdm.cpl` and select **Computer Name > Change**.

   ![WIN11 open system properties click Change](./screenshots/26-win11-open-system-properties-click-change.png)

2. Select **Domain**, enter `corp.local` and select **OK**.

   ![Enter corp.local domain after DNS fix](./screenshots/27-enter-corp-local-domain-after-dns-fix.png)

3. Enter authorized domain credentials when prompted.

   ![Domain join credentials after DNS fix](./screenshots/28-domain-join-credentials-after-dns-fix.png)

4. Confirm the welcome message for `corp.local` and select **OK**.

   ![Domain join success message](./screenshots/29-domain-join-success-message.png)

5. Select **OK** on the restart prompt.

   ![Restart required after domain join](./screenshots/30-restart-required-after-domain-join.png)

   Select **Restart Now** to complete the join.

   ![Restart now prompt after domain join](./screenshots/31-restart-now-prompt-after-domain-join.png)

## Step 7: Verify domain authentication

1. At the sign-in screen, select **Other user** if necessary and sign in as `CORP\hkim` using the current lab password. Complete a required password change if prompted.

   ![Domain user sign-in hkim](./screenshots/32-domain-user-sign-in-hkim.png)

2. Wait for the domain profile to load and the Windows desktop to appear.

   ![Domain user welcome hkim](./screenshots/33-domain-user-welcome-hkim.png)

   ![Domain user desktop hkim](./screenshots/34-domain-user-desktop-hkim.png)

3. Open Command Prompt and run `whoami`. Expect `corp\hkim`.

   ![whoami domain user verification](./screenshots/35-whoami-domain-user-verification.png)

4. Run `hostname`. Expect `WIN11-CLIENT01`.

   ![hostname WIN11-CLIENT01 verification](./screenshots/36-hostname-win11-client01-verification.png)

5. Run `systeminfo`.

   ![systeminfo command start](./screenshots/37-systeminfo-command-start.png)

   ![systeminfo domain verification](./screenshots/38-systeminfo-domain-verification.png)

Confirm the domain is `corp.local` and the logon server is `DC01`.

## Step 8: Verify the computer object

1. On `DC01`, open **Server Manager > Tools > Active Directory Users and Computers**.

   ![Open ADUC from Server Manager](../02-active-directory-users-groups/screenshots/01-open-aduc-from-server-manager.png)

2. Expand `corp.local > Computers` and verify `WIN11-CLIENT01` exists.

   ![ADUC WIN11-CLIENT01 computer object](./screenshots/40-aduc-win11-client01-computer-object.png)

---

## Step 9: Enable Remote Desktop

1. On `WIN11-CLIENT01`, stay signed in as Hana Kim. Right-click **Start** and select **Settings**.

   ![Right-click Start open Settings menu](./screenshots/41-right-click-start-open-settings-menu.png)

2. Open **System > Remote Desktop**.

   ![System settings click Remote Desktop](./screenshots/42-system-settings-click-remote-desktop.png)

3. Turn on **Remote Desktop**.

   ![Remote Desktop off before enable](./screenshots/43-remote-desktop-off-before-enable.png)

4. Enter authorized administrator credentials at the User Account Control (UAC) prompt to enable Remote Desktop.

   ![UAC admin credentials enable Remote Desktop](./screenshots/44-uac-admin-credentials-enable-remote-desktop.png)

5. Select **Confirm** when prompted to enable Remote Desktop.

   ![Confirm enable Remote Desktop](./screenshots/45-confirm-enable-remote-desktop.png)

6. Open **Remote Desktop users**.

   ![Remote Desktop enabled click users](./screenshots/46-remote-desktop-enabled-click-users.png)

## Step 10: Authorize the IT security group

1. Select **Add** in Remote Desktop Users.

   ![Remote Desktop Users click Add](./screenshots/47-remote-desktop-users-click-add.png)

2. Approve the UAC prompt with administrator credentials if prompted.

   ![UAC admin credentials Remote Desktop Users](./screenshots/48-uac-admin-credentials-remote-desktop-users.png)

3. Confirm **From this location** shows `corp.local`. Enter `CORP\IT-Users` and select **Check Names**.

   ![Enter IT-Users click Check Names](./screenshots/49-enter-it-users-click-check-names.png)

   Confirm the resolved domain group and select **OK**.

   ![Windows resolves the IT-Users group name in corp.local](./screenshots/50-it-users-name-resolved.png)

4. Verify `CORP\IT-Users` appears in the Remote Desktop Users list. Confirm the dialog.

   ![IT-Users added to Remote Desktop Users](./screenshots/51-it-users-added-to-remote-desktop-users.png)

## Step 11: Test Remote Desktop from DC01

1. On `DC01`, open **Remote Desktop Connection**.

   ![Open Remote Desktop Connection from DC01](./screenshots/52-open-remote-desktop-connection-from-dc01.png)

2. Enter `WIN11-CLIENT01.corp.local` as the computer and select **Connect**.

   ![Enter WIN11-CLIENT01 RDP target](./screenshots/53-enter-win11-client01-rdp-target.png)

3. Authenticate as `CORP\Administrator` using the lab password.

   ![RDP admin credentials entered](./screenshots/54-rdp-admin-credentials-entered.png)

4. Review the session warning before continuing. RDP may disconnect the signed-in user.

   ![RDP another user signed in warning](./screenshots/55-rdp-another-user-signed-in-warning.png)

5. Verify the remote desktop loads.

   ![RDP session established WIN11-CLIENT01](./screenshots/56-rdp-session-established-win11-client01.png)

6. Inside the RDP session, open Command Prompt and run:
   
   ```cmd
   whoami
   hostname
   ```
   
   Confirm `corp\administrator` and `WIN11-CLIENT01`.

   ![RDP whoami hostname verification](./screenshots/57-rdp-whoami-hostname-verification.png)

7. Disconnect the session and confirm when prompted.

   ![RDP disconnect confirmation](./screenshots/58-rdp-disconnect-confirmation.png)

## Step 12: Move the computer into Workstations

1. On `DC01`, open ADUC and locate `WIN11-CLIENT01` in **Computers**.

   ![WIN11-CLIENT01 in Computers container before move](./screenshots/59-win11-client01-in-computers-container-before-move.png)

2. Right-click `WIN11-CLIENT01` and select **Move**.

   ![Move WIN11-CLIENT01 menu](./screenshots/60-move-win11-client01-menu.png)

3. Select `Company > Workstations` and confirm.

   ![Select Workstations move destination](./screenshots/61-select-workstations-move-destination.png)

4. Verify the computer appears in the destination OU.

   ![WIN11-CLIENT01 moved to Workstations OU](./screenshots/62-win11-client01-moved-to-workstations-ou.png)

---

## Results

- Corrected DNS, joined `WIN11-CLIENT01` to `corp.local` and verified domain sign-in.
- Added `IT-Users` to Remote Desktop Users and confirmed the remote session ran as `CORP\Administrator` on `WIN11-CLIENT01`.
- Verified that the computer object appeared in the Workstations OU.

## References

- [Domain join troubleshooting](https://learn.microsoft.com/en-us/troubleshoot/windows-server/identity/active-directory-domain-join-troubleshooting-guidance)
- [DNS configuration for the first domain controller](https://learn.microsoft.com/en-us/powershell/module/addsdeployment/install-addsforest?view=windowsserver2022-ps#notes)
- [Enable Remote Desktop](https://learn.microsoft.com/en-us/windows-server/remote/remote-desktop-services/remotepc/remote-desktop-allow-access)

[Next: Group Policy & Account Lockout ➔](../05-group-policy-account-lockout/README.md)
