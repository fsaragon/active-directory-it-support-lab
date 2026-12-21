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

2. Verify that **AD-Lab Network** uses `10.1.10.2`. After promotion, `DC01` used loopback (`::1` and `127.0.0.1`) for its own DNS queries. Clients use `10.1.10.2`.

   ![DC01 uses 10.1.10.2 on AD-Lab and lists the loopback addresses for DNS](./screenshots/02-dc01-ad-lab-ipconfig-verification.png)

## Step 2: Connect the client to AD-Lab

1. Power off `WIN11-CLIENT01` and open its VirtualBox **Settings**.

   ![WIN11 client powered off before network check](./screenshots/05-win11-client-powered-off-before-network-check.png)

2. Under **Network > Adapter 1**, change **Attached to** from **NAT** to **Internal Network**.

   ![WIN11 network adapter using NAT from initial VM setup](./screenshots/06-win11-network-adapter-nat-before-ad-lab-change.png)

   ![WIN11 select internal network dropdown](./screenshots/07-win11-select-internal-network-dropdown.png)

3. Set **Name** to `AD-Lab`. Keep **Enable Network Adapter** and **Virtual Cable Connected** checked.

   ![WIN11 network adapter connected to AD-Lab internal network](./screenshots/08-win11-network-adapter-ad-lab-after-change.png)

## Step 3: Configure the client IPv4 settings

1. Sign in as `localadmin` and run `ipconfig /all`. The client initially had a self-assigned `169.254.x.x` address.

   ![WIN11 ipconfig before static IP](./screenshots/09-win11-ipconfig-before-static-ip.png)

2. Run `ncpa.cpl`.

   ![WIN11 open network connections command](./screenshots/10-win11-open-network-connections-command.png)

3. Open **Ethernet > Properties**.

   ![WIN11 Ethernet properties menu](./screenshots/11-win11-ethernet-properties-menu.png)

4. Select **Internet Protocol Version 4 (TCP/IPv4)**, then **Properties**.

   ![WIN11 select IPv4 properties](./screenshots/12-win11-select-ipv4-properties.png)

5. Set the IP address to `10.1.10.3` and the subnet mask to `255.255.255.0`. Use `8.8.8.8` as the preferred DNS server to reproduce the failure.

   ![IPv4 settings show 10.1.10.3 as the client IP and 8.8.8.8 as the preferred DNS server](./screenshots/13-win11-static-ip-wrong-dns-8888.png)

6. Run `ipconfig /all` and confirm the address is `10.1.10.3` and DNS is `8.8.8.8`.

   ![WIN11 ipconfig shows wrong DNS](./screenshots/14-win11-ipconfig-shows-wrong-dns.png)

---

## Step 4: Reproduce the DNS and domain join failure

1. Run `nslookup corp.local`.

   ![nslookup corp.local fails wrong DNS](./screenshots/15-nslookup-corp-local-fails-wrong-dns.png)

2. Run `nslookup dc01.corp.local`. Both lookups returned `No response from server`.

   ![nslookup dc01.corp.local fails wrong DNS](./screenshots/16-nslookup-dc01-corp-local-fails-wrong-dns.png)

### Attempt the domain join

1. Run `sysdm.cpl` on the client.

   ![WIN11 open system properties command](./screenshots/17-win11-open-system-properties-command.png)

2. On **Computer Name**, confirm the client is still in a workgroup, then select **Change**.

   ![WIN11 computer name before domain join](./screenshots/18-win11-computer-name-before-domain-join.png)

3. Under **Member of**, select **Domain** and enter `corp.local`.

   ![Enter corp.local domain with wrong DNS](./screenshots/19-enter-corp-local-domain-with-wrong-dns.png)

4. Verify that Windows reports it cannot contact a domain controller for `corp.local`.

   ![Windows could not contact a domain controller for corp.local](./screenshots/20-domain-join-failure-dns-error.png)

The client had no default gateway to reach `8.8.8.8`. It needed the internal DNS server on `DC01` to locate `corp.local`.

## Step 5: Correct DNS and retest

1. In Ethernet IPv4 properties, change preferred DNS to `10.1.10.2`. Leave alternate DNS blank and keep the static IP.

   ![WIN11 DNS corrected to DC01](./screenshots/21-win11-dns-corrected-to-dc01.png)

2. Verify the DNS change with `ipconfig /all`.

   ![WIN11 ipconfig shows correct DNS](./screenshots/22-win11-ipconfig-shows-correct-dns.png)

3. On `WIN11-CLIENT01`, flush the DNS cache and repeat both lookups in PowerShell.

   ```powershell
   ipconfig /flushdns
   nslookup corp.local
   nslookup dc01.corp.local
   ```

   **Server** identifies the DNS resolver. For each query, verify that the **Address** below **Name** is `10.1.10.2`. If either answer includes the NAT address, recheck the `DC01` records in [Lab 01, Step 8](../01-domain-controller-dns/README.md#step-8-configure-and-verify-dns).

   ![PowerShell shows both names resolving to 10.1.10.2 after the DNS correction](../01-domain-controller-dns/screenshots/44-client-nslookup-after-fix.png)

4. If the join still fails after both names resolve, run `ping /4 dc01.corp.local`. For timeouts, check network connectivity and ICMP rules.

## Step 6: Join the domain

1. Reopen `sysdm.cpl` and select **Computer Name > Change**.

   ![WIN11 open system properties click Change](./screenshots/26-win11-open-system-properties-click-change.png)

2. Select **Domain** and enter `corp.local`.

   ![Enter corp.local domain after DNS fix](./screenshots/27-enter-corp-local-domain-after-dns-fix.png)

3. Enter credentials for an account authorized to join the computer to the domain.

   ![Domain join credentials after DNS fix](./screenshots/28-domain-join-credentials-after-dns-fix.png)

4. Verify the welcome message for `corp.local`.

   ![Domain join success message](./screenshots/29-domain-join-success-message.png)

5. Restart `WIN11-CLIENT01` to complete the join.

   ![Restart required after domain join](./screenshots/30-restart-required-after-domain-join.png)

   ![Restart now prompt after domain join](./screenshots/31-restart-now-prompt-after-domain-join.png)

## Step 7: Verify domain authentication

1. Select **Other user** and sign in as `CORP\hkim`. Change the password if prompted.

   ![Domain user sign-in hkim](./screenshots/32-domain-user-sign-in-hkim.png)

2. In Command Prompt, verify that `whoami` returns `corp\hkim`.

   ![whoami domain user verification](./screenshots/35-whoami-domain-user-verification.png)

3. Verify that `hostname` returns `WIN11-CLIENT01`.

   ![hostname WIN11-CLIENT01 verification](./screenshots/36-hostname-win11-client01-verification.png)

4. Run `systeminfo`. Verify that **Domain** shows `corp.local` and **Logon Server** shows `\\DC01`.

   ![systeminfo command start](./screenshots/37-systeminfo-command-start.png)

   ![systeminfo domain verification](./screenshots/38-systeminfo-domain-verification.png)

## Step 8: Verify the computer object

1. On `DC01`, open **Server Manager > Tools > Active Directory Users and Computers**.

   ![Open ADUC from Server Manager](../02-active-directory-users-groups/screenshots/01-open-aduc-from-server-manager.png)

2. Expand `corp.local`, select **Computers** and verify that `WIN11-CLIENT01` appears.

   ![ADUC WIN11-CLIENT01 computer object](./screenshots/40-aduc-win11-client01-computer-object.png)

---

## Step 9: Enable Remote Desktop

1. On `WIN11-CLIENT01`, stay signed in as Hana Kim and open **Settings**.

   ![Right-click Start open Settings menu](./screenshots/41-right-click-start-open-settings-menu.png)

2. Under **System > Remote Desktop**, turn on **Remote Desktop**.

   ![System settings click Remote Desktop](./screenshots/42-system-settings-click-remote-desktop.png)

   ![Remote Desktop off before enable](./screenshots/43-remote-desktop-off-before-enable.png)

3. Enter administrator credentials at the User Account Control (UAC) prompt and confirm the change.

   ![UAC admin credentials enable Remote Desktop](./screenshots/44-uac-admin-credentials-enable-remote-desktop.png)

   ![Confirm enable Remote Desktop](./screenshots/45-confirm-enable-remote-desktop.png)

4. Open **Remote Desktop users**.

   ![Remote Desktop enabled click users](./screenshots/46-remote-desktop-enabled-click-users.png)

## Step 10: Authorize the IT security group

1. Select **Add** and approve the UAC prompt with administrator credentials.

   ![Remote Desktop Users click Add](./screenshots/47-remote-desktop-users-click-add.png)

   ![UAC admin credentials Remote Desktop Users](./screenshots/48-uac-admin-credentials-remote-desktop-users.png)

2. With `corp.local` selected, enter `CORP\IT-Users` and select **Check Names**.

   ![Enter IT-Users click Check Names](./screenshots/49-enter-it-users-click-check-names.png)

   When Windows underlines `IT-Users`, select **OK**.

   ![Windows resolves the IT-Users group name in corp.local](./screenshots/50-it-users-name-resolved.png)

3. Verify that `CORP\IT-Users` appears in **Remote Desktop Users**, then select **OK**.

   ![IT-Users added to Remote Desktop Users](./screenshots/51-it-users-added-to-remote-desktop-users.png)

## Step 11: Test Remote Desktop from DC01

1. On `DC01`, open **Remote Desktop Connection**.

   ![Open Remote Desktop Connection from DC01](./screenshots/52-open-remote-desktop-connection-from-dc01.png)

2. Connect to `WIN11-CLIENT01.corp.local`.

   ![Enter WIN11-CLIENT01 RDP target](./screenshots/53-enter-win11-client01-rdp-target.png)

3. Sign in as `CORP\Administrator`.

   ![RDP admin credentials entered](./screenshots/54-rdp-admin-credentials-entered.png)

4. Review the session warning. Select **Yes** only if it’s safe to disconnect the signed-in lab user.

   ![RDP another user signed in warning](./screenshots/55-rdp-another-user-signed-in-warning.png)

5. In the remote session, run both commands in Command Prompt.
   
   ```cmd
   whoami
   hostname
   ```
   
   Confirm `corp\administrator` and `WIN11-CLIENT01`.

   ![RDP whoami hostname verification](./screenshots/57-rdp-whoami-hostname-verification.png)

6. Disconnect the RDP session.

   ![RDP disconnect confirmation](./screenshots/58-rdp-disconnect-confirmation.png)

## Step 12: Move the computer into Workstations

1. On `DC01`, locate `WIN11-CLIENT01` in **ADUC > Computers**.

   ![WIN11-CLIENT01 in Computers container before move](./screenshots/59-win11-client01-in-computers-container-before-move.png)

2. Right-click `WIN11-CLIENT01`, select **Move** and choose `Company > Workstations`.

   ![Move WIN11-CLIENT01 menu](./screenshots/60-move-win11-client01-menu.png)

   ![Select Workstations move destination](./screenshots/61-select-workstations-move-destination.png)

3. Verify `WIN11-CLIENT01` appears in the Workstations OU.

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
