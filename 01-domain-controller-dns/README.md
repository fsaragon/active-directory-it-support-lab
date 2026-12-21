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

1. Power off `DC01` and open its **Settings** in VirtualBox Manager.

   ![DC01 selected in VirtualBox with Settings highlighted](./screenshots/01-virtualbox-dc01-settings-entry.png)

2. Under **Network**, keep **Adapter 1** enabled on **NAT**. Configure **Adapter 2** for the lab network.

   - **Enable Network Adapter:** Checked
   - **Attached to:** Internal Network
   - **Name:** `AD-Lab`
   - **Virtual Cable Connected:** Checked

   ![DC01 Adapter 2 configured as Internal Network AD-Lab](./screenshots/02-dc01-adapter2-internal-network.png)

## Step 2: Rename the Windows server

1. Start `DC01`. In VirtualBox, select **Input > Keyboard > Insert Ctrl-Alt-Del** and sign in as the local Administrator.

   ![VirtualBox menu for sending Ctrl-Alt-Del to the server](./screenshots/03-dc01-lock-screen-ctrl-alt-delete.png)

2. In **Server Manager > Local Server**, check **Computer name**. Skip the rename if it already shows `DC01`.

   ![Server Manager dashboard with Local Server highlighted](./screenshots/04-server-manager-dashboard-local-server-highlighted.png)

   ![Local Server page showing computer name before rename](./screenshots/05-local-server-computer-name-before-rename.png)

3. Select the current computer name, then **Change** in **System Properties**.

   ![System Properties window with Change button highlighted](./screenshots/06-system-properties-change-button.png)

4. Set **Computer name** to `DC01` and leave **Workgroup** selected.

   ![Computer name changed to DC01](./screenshots/07-rename-server-to-dc01.png)

5. Restart the server.

   ![Restart required after renaming server](./screenshots/08-restart-required-after-rename.png)

6. Verify **Computer name** shows `DC01` in **Server Manager > Local Server**.

   ![Local Server page showing computer name after rename](./screenshots/09-local-server-computer-name-after-rename.png)

## Step 3: Identify and rename the network adapters

1. Open `ncpa.cpl` from **Start** and confirm that **Network Connections** shows two adapters.

   ![Start search showing ncpa.cpl Control Panel item](./screenshots/10-start-search-ncpa.png)

   ![Network Connections window showing two adapters](./screenshots/11-network-connections-two-adapters.png)

2. In Command Prompt, identify the two adapters by IPv4 address and gateway.

   ![Start menu search for Command Prompt](./screenshots/12-start-menu-cmd-search.png)

   ```cmd
   ipconfig
   ```

   ![ipconfig before static IP configuration](./screenshots/13-ipconfig-before-static-ip.png)

   | Windows adapter | IPv4 address | Default IPv4 gateway |
   |---|---|---|
   | Ethernet (NAT) | `10.0.2.15` | `10.0.2.2` |
   | Ethernet 2 (Internal Network) | `169.254.9.79` | None |

   Without a DHCP lease, Windows assigned the internal adapter an APIPA address (`169.254.x.x`).

3. In **Network Connections**, right-click the NAT adapter (`Ethernet`) and select **Rename**.

   ![Network adapter rename option](./screenshots/14-network-adapter-rename-option.png)

4. Name it `NAT Internet`. Rename the internal adapter (`Ethernet 2`) to `AD-Lab Network`.

   ![Network adapters renamed to NAT Internet and AD-Lab Network](./screenshots/15-renamed-network-adapters.png)

## Step 4: Configure and verify the static IPv4 address

1. Open **AD-Lab Network > Properties > Internet Protocol Version 4 (TCP/IPv4) > Properties**.

   ![AD-Lab Network properties with IPv4 selected](./screenshots/16-ad-lab-network-properties-ipv4-selected.png)

2. Select **Use the following IP address** and **Use the following DNS server addresses**.

   | Setting | Value |
   |---|---|
   | IP address | `10.1.10.2` |
   | Subnet mask | `255.255.255.0` |
   | Default gateway | Leave blank |
   | Preferred DNS server | `10.1.10.2` |
   | Alternate DNS server | Leave blank |

   ![AD-Lab static IP settings](./screenshots/17-ad-lab-static-ip-settings.png)

3. Apply the settings. Run `ipconfig` and verify `AD-Lab Network` has `10.1.10.2`, mask `255.255.255.0` and no gateway. Keep NAT on DHCP.

   ![ipconfig after static IP configuration](./screenshots/18-ipconfig-after-static-ip.png)

---

## Step 5: Install Active Directory Domain Services

1. In **Server Manager**, select **Manage > Add Roles and Features**.

   ![Server Manager Manage menu location](./screenshots/19-server-manager-manage-menu-location.png)

   ![Add Roles and Features menu option](./screenshots/20-add-roles-and-features-menu-option.png)

   On **Before you begin**, review the prerequisites and select **Next**.

   ![Add Roles and Features Wizard before you begin page](./screenshots/21-add-roles-and-features-before-you-begin.png)

2. Add the AD DS role to `DC01`.

   - **Installation Type** → **Role-based or feature-based installation**
   - **Server Selection** → `DC01`
   - **Server Roles** → **Active Directory Domain Services**
   - Leave **Include management tools (if applicable)** checked and select **Add Features**.

   ![Add required features for Active Directory Domain Services](./screenshots/22-add-ad-ds-required-features.png)

3. Keep the default **Features**, review the **AD DS** page and continue to **Confirmation**.

   ![Active Directory Domain Services information page](./screenshots/23-active-directory-domain-services-info-page.png)

4. Verify that AD DS, Group Policy Management and the Active Directory module for Windows PowerShell are listed. Leave automatic restart unchecked and select **Install**.

   ![Confirm AD DS installation](./screenshots/24-confirm-ad-ds-installation.png)

   ![AD DS installation progress](./screenshots/25-ad-ds-installation-progress.png)

5. Once installation succeeds, select **Promote this server to a domain controller**.

   ![AD DS installation succeeded with promote link](./screenshots/26-ad-ds-installation-succeeded-promote-link.png)

## Step 6: Create the forest and promote DC01

1. Select **Add a new forest** and set **Root domain name** to `corp.local`.

   ![Add new forest with corp.local root domain name](./screenshots/27-add-new-forest-corp-local.png)

2. Set the functional levels and roles under **Domain Controller Options**.

   - **Forest functional level:** Windows Server 2016
   - **Domain functional level:** Windows Server 2016
   - **Domain Name System (DNS) server:** Checked
   - **Global Catalog (GC):** Checked (required for the first domain controller)
   - **Read only domain controller (RODC):** Unchecked

   Set and securely store a unique Directory Services Restore Mode (DSRM) recovery password.

   ![Domain Controller options showing Windows Server 2016 functional levels, DNS and Global Catalog](./screenshots/28-domain-controller-options.png)

   Windows Server 2016 is the highest functional level supported by Windows Server 2022.

3. Under **DNS Options**, leave **Create DNS delegation** unchecked.

   ![DNS delegation warning](./screenshots/29-dns-options-delegation-warning.png)

   The delegation warning is expected because the lab has no parent DNS zone.

4. Under **Additional Options**, verify the NetBIOS domain name is `CORP`.

   ![Additional Options page showing NetBIOS name CORP](./screenshots/30-additional-options-netbios-corp.png)

5. Keep the default database, log and SYSVOL paths. Review the settings on **Review Options**.

6. Review the warnings under **Prerequisites Check**. The static IP warning mentions IPv4 and IPv6 without naming an adapter. Confirm that `AD-Lab Network` uses `10.1.10.2` and only NAT uses DHCP for IPv4.

   ![Prerequisites check passed with warnings about cryptography, IP addressing and DNS delegation](./screenshots/31-prerequisites-check-passed.png)

   Once the checks pass, select **Install**. `DC01` restarts automatically after promotion.

## Step 7: Verify the domain controller

1. After restart, sign in as `CORP\Administrator` with the Administrator password from server setup.

   ![Domain Administrator sign-in screen](./screenshots/32-domain-admin-sign-in-screen.png)

2. Open **Server Manager > Local Server**. Confirm that **Computer name** is `DC01` and **Domain** is `corp.local`.

   ![Local Server showing DC01 and corp.local](./screenshots/33-local-server-dc01-corp-local.png)

3. Open **Dashboard** and confirm **AD DS** and **DNS** appear in the navigation.

   ![Server Manager showing AD DS and DNS roles](./screenshots/34-server-manager-ad-ds-dns-roles.png)

4. Select **Tools > Active Directory Users and Computers** (ADUC).

   ![Tools menu showing Active Directory Users and Computers](./screenshots/35-tools-active-directory-users-and-computers.png)

5. In `corp.local > Domain Controllers`, verify that **DC Type** is **GC** (Global Catalog) for `DC01`.

   ![Active Directory Users and Computers showing DC01 as a Global Catalog](./screenshots/36-aduc-domain-controllers-dc01.png)

---

## Step 8: Configure and verify DNS

1. In **Server Manager**, select **Tools > DNS**.

   ![Tools menu showing DNS Manager](./screenshots/37-tools-dns-manager.png)

2. In **DNS Manager**, expand **DC01 > Forward Lookup Zones** and confirm that `_msdcs.corp.local` and `corp.local` exist.

   ![DNS Forward Lookup Zones showing corp.local and _msdcs.corp.local](./screenshots/38-dns-forward-lookup-zone-corp-local.png)

3. In `corp.local`, verify that the **Host (A)** records for `(same as parent folder)` and `dc01` point to `10.1.10.2`.

   If either name also returns `10.0.2.15`, check DNS registration on `DC01`.

   - In `ncpa.cpl`, open **NAT Internet > Properties > IPv4 > Properties > Advanced > DNS**. Clear **Register this connection’s addresses in DNS** if selected.
   - In **DNS Manager**, check that **DC01 > Properties > Interfaces** lists only `10.1.10.2` as a listening address. Remove the NAT address from **corp.local > Properties > Name Servers** if listed.
   - For those two names, remove only **Host (A)** records pointing to `10.0.2.15`. Recheck the zone after restarting `DC01`.

4. After [setting client DNS to `10.1.10.2`](../04-domain-join-remote-desktop/README.md#step-5-correct-dns-and-retest), run `nslookup corp.local` and `nslookup dc01.corp.local` on `WIN11-CLIENT01`. Verify that both names resolve to `10.1.10.2`.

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
