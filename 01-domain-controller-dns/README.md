# Lab 01: Domain Controller & DNS

To manage employee accounts and computers centrally, I deployed a Windows Server 2022 domain controller and created the `corp.local` domain. DNS was configured to allow workstations to locate the domain controller.

## Network configuration

| Setting | NAT Internet | AD-Lab Network |
|---|---|---|
| VirtualBox adapter | Adapter 1 | Adapter 2 |
| Attached to | NAT | Internal Network (`AD-Lab`) |
| IPv4 configuration | DHCP (`10.0.2.15`, mask `255.255.255.0`, gateway `10.0.2.2` in this lab) | Static (see Step 4) |
| Purpose | External connectivity | Domain services for lab clients |

---

## Step 1: Configure the VirtualBox network adapters

Use the VMs from [Environment Setup](../environment-setup/README.md).

1. With the server VM powered off, select `DC01` in **Oracle VirtualBox Manager** and select **Settings**.

   ![DC01 selected in VirtualBox with Settings highlighted](./screenshots/01-virtualbox-dc01-settings-entry.png)

2. Switch to **Expert** if needed. Open **Network > Adapter 1** and confirm that the adapter is enabled and attached to **NAT**. Select **Adapter 2** and configure:

   - **Enable Network Adapter:** Checked
   - **Attached to:** Internal Network
   - **Name:** `AD-Lab`
   - **Virtual Cable Connected:** Checked

   Select **OK**.

   ![DC01 Adapter 2 configured as Internal Network AD-Lab](./screenshots/02-dc01-adapter2-internal-network.png)

## Step 2: Rename the Windows server

1. Start `DC01`. At the lock screen, select **Input > Keyboard > Insert Ctrl-Alt-Del** in the VirtualBox menu.

   ![VirtualBox menu for sending Ctrl-Alt-Del to the server](./screenshots/03-dc01-lock-screen-ctrl-alt-delete.png)

2. Sign in with the local Administrator password. Open **Server Manager > Local Server**.

   ![Server Manager dashboard with Local Server highlighted](./screenshots/04-server-manager-dashboard-local-server-highlighted.png)

3. Locate **Computer name**. If the Windows computer name is already `DC01`, proceed to Step 3.

   ![Local Server page showing computer name before rename](./screenshots/05-local-server-computer-name-before-rename.png)

4. Select the current computer name, then select **Change** in **System Properties**.

   ![System Properties window with Change button highlighted](./screenshots/06-system-properties-change-button.png)

5. Enter `DC01` in **Computer name**, leave **Workgroup** selected, and select **OK**.

   ![Computer name changed to DC01](./screenshots/07-rename-server-to-dc01.png)

6. Select **OK** on the restart message, close **System Properties**, and select **Restart Now** when prompted.

   ![Restart required after renaming server](./screenshots/08-restart-required-after-rename.png)

7. After restarting, sign in as the local Administrator. Open **Server Manager > Local Server** and confirm **Computer name** shows `DC01`.

   ![Local Server page showing computer name after rename](./screenshots/09-local-server-computer-name-after-rename.png)

## Step 3: Identify and rename the network adapters

1. Search for `ncpa.cpl` from **Start** and open the matching Control Panel item.

   ![Start search showing ncpa.cpl Control Panel item](./screenshots/10-start-search-ncpa.png)

2. Confirm that two adapters appear in **Network Connections**.

   ![Network Connections window showing two adapters](./screenshots/11-network-connections-two-adapters.png)

3. Open **Command Prompt**.

   ![Start menu search for Command Prompt](./screenshots/12-start-menu-cmd-search.png)

4. Run:

   ```cmd
   ipconfig
   ```

   Identify the adapters using the addresses and gateways below.

   ![ipconfig before static IP configuration](./screenshots/13-ipconfig-before-static-ip.png)

   | Windows adapter | IPv4 address | Default IPv4 gateway |
   |---|---|---|
   | Ethernet (NAT) | `10.0.2.15` | `10.0.2.2` |
   | Ethernet 2 (Internal Network) | `169.254.9.79` | None |

   Windows uses an APIPA address (`169.254.x.x`) when DHCP fails. To identify an adapter by its MAC address, run `ipconfig /all` and compare **Physical Address** with the VirtualBox settings.

5. Return to **Network Connections**, right-click the NAT adapter (`Ethernet` in my lab), and select **Rename**.

   ![Network adapter rename option](./screenshots/14-network-adapter-rename-option.png)

6. Type `NAT Internet` and press **Enter**. Then right-click the internal adapter (`Ethernet 2` in my lab), select **Rename**, type `AD-Lab Network` and press **Enter**.

   ![Network adapters renamed to NAT Internet and AD-Lab Network](./screenshots/15-renamed-network-adapters.png)

## Step 4: Configure and verify the static IPv4 address

1. Right-click **AD-Lab Network**, select **Properties**, select **Internet Protocol Version 4 (TCP/IPv4)**, and select **Properties**.

   ![AD-Lab Network properties with IPv4 selected](./screenshots/16-ad-lab-network-properties-ipv4-selected.png)

2. Select **Use the following IP address** and **Use the following DNS server addresses**, then enter:

   | Setting | Value |
   |---|---|
   | IP address | `10.1.10.2` |
   | Subnet mask | `255.255.255.0` |
   | Default gateway | Leave blank |
   | Preferred DNS server | `10.1.10.2` |
   | Alternate DNS server | Leave blank |

   ![AD-Lab static IP settings](./screenshots/17-ad-lab-static-ip-settings.png)

   Leave the internal gateway blank. DC01 will provide DNS on the internal network.

3. Select **OK** and close the adapter properties. Run `ipconfig` again and confirm that `AD-Lab Network` shows `10.1.10.2` with the expected subnet mask and no gateway. The NAT adapter retains its DHCP configuration.

   ![ipconfig after static IP configuration](./screenshots/18-ipconfig-after-static-ip.png)

---

## Step 5: Install Active Directory Domain Services

1. In **Server Manager**, select **Manage > Add Roles and Features**.

   ![Server Manager Manage menu location](./screenshots/19-server-manager-manage-menu-location.png)

   ![Add Roles and Features menu option](./screenshots/20-add-roles-and-features-menu-option.png)

2. Review **Before you begin** and select **Next**.

   ![Add Roles and Features Wizard before you begin page](./screenshots/21-add-roles-and-features-before-you-begin.png)

3. Select the AD DS role on `DC01`.

   - **Installation Type** → **Role-based or feature-based installation** → **Next**.
   - **Server Selection** → choose `DC01` from the server pool → **Next**.
   - **Server Roles** → check **Active Directory Domain Services**.
   - Leave **Include management tools (if applicable)** checked and select **Add Features**.

   ![Add required features for Active Directory Domain Services](./screenshots/22-add-ad-ds-required-features.png)

4. Continue through **Features** with the defaults and the **Active Directory Domain Services** information page to **Confirmation**.

   ![Active Directory Domain Services information page](./screenshots/23-active-directory-domain-services-info-page.png)

5. On **Confirmation**, verify that AD DS and the management tools are listed, including Group Policy Management and the Active Directory module for Windows PowerShell. Leave **Restart the destination server automatically if required** unchecked and select **Install**.

   ![Confirm AD DS installation](./screenshots/24-confirm-ad-ds-installation.png)

6. Wait for the role installation to finish.

   ![AD DS installation progress](./screenshots/25-ad-ds-installation-progress.png)

7. When installation succeeds, select **Promote this server to a domain controller**.

   ![AD DS installation succeeded with promote link](./screenshots/26-ad-ds-installation-succeeded-promote-link.png)

   AD DS is installed; promotion configures DC01 as a domain controller.

## Step 6: Create the forest and promote DC01

1. In the **Active Directory Domain Services Configuration Wizard**, select **Add a new forest**, enter `corp.local` in **Root domain name**, and select **Next**.

   ![Add new forest with corp.local root domain name](./screenshots/27-add-new-forest-corp-local.png)

2. On **Domain Controller Options**, configure:

   - **Forest functional level:** Windows Server 2016
   - **Domain functional level:** Windows Server 2016
   - **Domain Name System (DNS) server:** Checked
   - **Global Catalog (GC):** Checked (required for the first domain controller)
   - **Read only domain controller (RODC):** Unchecked

   Set and securely store a unique Directory Services Restore Mode (DSRM) recovery password, then select **Next**.

   ![Domain Controller options showing Windows Server 2016 functional levels, DNS and Global Catalog](./screenshots/28-domain-controller-options.png)

   Functional levels control supported AD features and domain controller versions. Windows Server 2022 supports Windows Server 2016 as its highest functional level.

3. On **DNS Options**, leave **Create DNS delegation** unchecked and select **Next**.

   ![DNS delegation warning](./screenshots/29-dns-options-delegation-warning.png)

   This warning is expected because the lab is creating a new DNS domain without an existing parent zone.

4. On **Additional Options**, confirm the NetBIOS domain name is `CORP`, then select **Next**.

   ![Additional Options page showing NetBIOS name CORP](./screenshots/30-additional-options-netbios-corp.png)

5. On **Paths**, retain the default database, log and SYSVOL locations, then select **Next**. Review the configuration on **Review Options** and select **Next**.

6. Wait for **Prerequisites Check** to finish. Review the warnings and confirm the checks pass before selecting **Install**.

   ![Prerequisites check passed with warnings about cryptography, IP addressing and DNS delegation](./screenshots/31-prerequisites-check-passed.png)

   The prerequisite checks passed. One warning said that at least one adapter lacked static addressing and mentioned both IPv4 and IPv6. The wizard did not identify the adapter.

   Wait for DC01 to restart automatically.

## Step 7: Verify the domain controller

1. After restarting, send Ctrl+Alt+Del through VirtualBox and sign in as `CORP\Administrator` using the Administrator password from the initial server setup, not the DSRM password.

   ![Domain Administrator sign-in screen](./screenshots/32-domain-admin-sign-in-screen.png)

2. Open **Server Manager > Local Server**. Confirm that **Computer name** is `DC01` and **Domain** is `corp.local`.

   ![Local Server showing DC01 and corp.local](./screenshots/33-local-server-dc01-corp-local.png)

3. Open **Dashboard** and confirm **AD DS** and **DNS** appear in the navigation.

   ![Server Manager showing AD DS and DNS roles](./screenshots/34-server-manager-ad-ds-dns-roles.png)

4. Select **Tools > Active Directory Users and Computers** (ADUC).

   ![Tools menu showing Active Directory Users and Computers](./screenshots/35-tools-active-directory-users-and-computers.png)

5. Open `corp.local > Domain Controllers`. Follow the `DC01` row across to the **DC Type** column and confirm it shows **GC** (Global Catalog).

   ![Active Directory Users and Computers showing DC01 as a Global Catalog](./screenshots/36-aduc-domain-controllers-dc01.png)

---

## Step 8: Configure and verify DNS

1. In **Server Manager**, select **Tools > DNS**.

   ![Tools menu showing DNS Manager](./screenshots/37-tools-dns-manager.png)

2. In **DNS Manager**, expand **DC01 > Forward Lookup Zones** and confirm that `_msdcs.corp.local` and `corp.local` exist.

   ![DNS Forward Lookup Zones showing corp.local and _msdcs.corp.local](./screenshots/38-dns-forward-lookup-zone-corp-local.png)

3. Two DNS records for `DC01` pointed to the NAT address. I removed the stale records and configured DNS to listen on the internal address, `10.1.10.2`.

   If the NAT address reappears, check the DNS registration and server settings on `DC01`.

   - In `ncpa.cpl`, open **NAT Internet > Properties > IPv4 > Properties > Advanced > DNS**. Clear **Register this connection’s addresses in DNS** if selected.
   - In **DNS Manager**, check **DC01 > Properties > Interfaces** and **corp.local > Properties > Name Servers** for the unwanted NAT address.
   - Check the zone again after restarting `DC01`.

4. Run the forward lookups on `WIN11-CLIENT01` during [Lab 04, Step 5](../04-domain-join-remote-desktop/README.md#step-5-correct-dns-and-retest), after setting client DNS to `10.1.10.2`. Both `corp.local` and `dc01.corp.local` should resolve to that address.

   ![After a DNS cache flush, both corp.local and dc01.corp.local resolve to 10.1.10.2](./screenshots/44-client-nslookup-after-fix.png)

---

## Results

- Verified DC01 as the first domain controller and Global Catalog for `corp.local`.
- Verified that `corp.local` and `dc01.corp.local` both resolved to `10.1.10.2`.

## References

- [Install AD DS](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-)
- [DNS client settings](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/best-practices-for-dns-client-settings)
- [DNS registration on multihomed domain controllers](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/unwanted-nic-registered-dns-mulithomed-dc)
- [VirtualBox networking](https://docs.oracle.com/en/virtualization/virtualbox/7.2/user/networkingdetails.html)

[Next: Active Directory Users, Groups & OUs ➔](../02-active-directory-users-groups/README.md)
