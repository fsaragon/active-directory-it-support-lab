# Environment Setup

I set up a Windows Server 2022 VM and a Windows 11 Pro VM in VirtualBox for the six Active Directory labs.

- `DC01`: Windows Server 2022 Standard Evaluation (Desktop Experience)
- `WIN11-CLIENT01`: Windows 11 Pro

## Software and hardware

- [Oracle VirtualBox](https://www.virtualbox.org/wiki/Downloads)
- 64-bit Intel or AMD host with virtualization enabled, sufficient disk space and 24 GB RAM recommended (12 GB assigned to the VMs)
- [Windows Server 2022 Evaluation ISO](https://www.microsoft.com/en-us/evalcenter/download-windows-server-2022) and [Windows 11 x64 ISO](https://www.microsoft.com/en-us/software-download/windows11) with a valid Pro license
- Lab-only passwords and security answers

---

## Step 1: Create the Windows Server 2022 virtual machine

1. Open **Oracle VirtualBox Manager**, select **New**, expand **Virtual machine name and operating system**, and configure:

   - **VM Name:** `DC01`
   - **VM Folder:** Default location
   - **ISO Image:** Windows Server 2022 ISO
   - **OS:** Microsoft Windows
   - **OS Version:** Windows Server 2022 (64-bit)
   - **Proceed with Unattended Installation:** Unchecked

   ![DC01 name, ISO, and unattended installation disabled](./screenshots/01-dc01-name-iso-skip-unattended.png)

2. Expand **Specify virtual hardware** and configure:

   - **Base Memory:** `8192 MB`
   - **Number of CPUs:** `2`
   - **Use EFI:** Unchecked

   ![DC01 memory and processor settings](./screenshots/02-dc01-memory-processors.png)

3. Expand **Specify virtual hard disk**. Select **Create a New Virtual Hard Disk** and configure:

   - **Location:** Default `DC01.vdi` path
   - **Disk Size:** `60 GB`
   - **Hard Disk File Type and Format:** VDI (VirtualBox Disk Image)
   - **Pre-allocate Full Size:** Unchecked

   Select **Finish** to create the VM.

   ![DC01 virtual hard disk size](./screenshots/03-dc01-hard-disk.png)

4. Verify the **Details** view matches the VM configuration above, including the mounted ISO and NAT adapter.

   ![DC01 virtual machine summary](./screenshots/04-dc01-vm-summary.png)

Naming the VM does not rename Windows itself. The server hostname is configured in Lab 01.

## Step 2: Install Windows Server 2022 with Desktop Experience

1. Select `DC01` and select **Start**. If prompted, press a key to boot from the ISO. Choose the language, time and currency format, and keyboard settings. Select **Next**, then **Install now**.

2. On the edition selection page, select **Windows Server 2022 Standard Evaluation (Desktop Experience)** and select **Next**.

   ![Windows Server 2022 Desktop Experience selected](./screenshots/05-server-desktop-experience-selected.png)

   Desktop Experience includes the GUI used in these labs. Switching from Server Core requires reinstalling Windows.

3. Accept the license terms and select **Next**. Choose **Custom: Install Microsoft Server Operating System only (advanced)** for the new VM.

   ![Windows Server custom installation selected](./screenshots/06-server-custom-installation.png)

4. Select **Drive 0 Unallocated Space** (`60 GB`), then select **Next**.

   ![Windows Server installation drive selected](./screenshots/07-server-installation-drive.png)

5. Wait for installation to finish and the VM to restart. Do not press a key to boot from the installation media again.

### Troubleshooting: VM boots back into Windows Setup

> [!TIP]
> After installation, my server booted back into Windows Setup with the ISO still attached. Booting from the attached ISO again can reopen Setup.
>
> To resolve the issue:
>
> 1. Shut down the VM from the installer and return to VirtualBox Manager.
> 2. Select `DC01` and open **Settings > Storage**. Select the Windows Server ISO attached to the virtual optical drive (SATA Port 1 in screenshot 04).
> 3. Use the optical drive menu to remove the ISO. Leave the virtual hard disk (`DC01.vdi`) attached and select **OK**.
> 4. Start `DC01` and confirm Windows boots from the virtual hard disk rather than reopening Setup.

## Step 3: Complete Windows Server sign-in and verify Server Manager

1. On **Customize settings**, enter and confirm a strong lab-only password for the built-in local `Administrator` account, then select **Finish**.

   ![Administrator account password creation screen](./screenshots/08-admin-password-creation.png)

2. At the lock screen, open the VirtualBox menu **Input > Keyboard > Insert Ctrl-Alt-Del**. Sending this through VirtualBox directs the command to the guest instead of the host.

   ![VirtualBox Input menu showing Insert Ctrl+Alt+Del](./screenshots/09-ctrl-alt-del-sent.png)

3. Enter the Administrator password and select the sign-in arrow or press Enter.

   ![Administrator sign-in screen with password field redacted](./screenshots/10-admin-password-sign-in.png)

4. Wait for the desktop to load and confirm that Windows Server is accessible.

   ![Windows Server 2022 desktop loaded after successful sign-in](./screenshots/11-server-desktop-loaded.png)

Use the local Administrator account until DC01 is promoted in Lab 01.

5. Open **Server Manager** from Start if it does not launch automatically. Confirm that the **Dashboard** loads.

   ![Server Manager open on DC01](./screenshots/12-server-manager-open.png)

---

## Step 4: Create the Windows 11 client virtual machine

1. Return to **Oracle VirtualBox Manager**, select **New**, expand **Virtual machine name and operating system**, and configure:

   - **VM Name:** `WIN11-CLIENT01`
   - **VM Folder:** Default location
   - **ISO Image:** Windows 11 ISO
   - **OS:** Microsoft Windows
   - **OS Version:** Windows 11 (64-bit)
   - **Proceed with Unattended Installation:** Unchecked

   ![WIN11-CLIENT01 name, ISO, and unattended installation disabled](./screenshots/13-win11-name-iso-skip-unattended.png)

   VirtualBox may initially identify the ISO as Windows 11 Home; select Windows 11 Pro during installation.

2. Expand **Specify virtual hardware** and set **Base Memory** to `4096 MB`, **Number of CPUs** to `2`, and enable **Use EFI**.

   ![WIN11-CLIENT01 memory and processor settings](./screenshots/14-win11-memory-processors.png)

3. Expand **Specify virtual hard disk**, select **Create a New Virtual Hard Disk**, and configure:

   - **Location:** Default `WIN11-CLIENT01.vdi` path
   - **Disk Size:** `80 GB` recommended (`64 GB` minimum). I used `60 GB` in the original VM.
   - **Hard Disk File Type and Format:** VDI (VirtualBox Disk Image)
   - **Pre-allocate Full Size:** Unchecked

   Select **Finish**.

   ![WIN11-CLIENT01 virtual hard disk size](./screenshots/15-win11-hard-disk.png)

4. Verify the **Details** view matches the VM configuration above, including the ISO, TPM 2.0, EFI, Secure Boot and NAT.

   ![WIN11-CLIENT01 virtual machine summary](./screenshots/16-win11-vm-summary.png)

   If EFI, TPM or Secure Boot is not configured, keep the VM powered off. Open **Settings**, switch to **Expert** if needed, and select **System > Motherboard**. Enable EFI (UEFI), select TPM version `2.0`, enable Secure Boot, and select **OK**. Verify the settings before starting the VM.

## Step 5: Install Windows 11 Pro

1. Select `WIN11-CLIENT01` and select **Start**. If prompted to boot from the CD or DVD, press a key before the prompt disappears. Complete the language and keyboard prompts to continue to Windows Setup.

2. On **Select setup option**, select **Install Windows 11**. On this new VM only, check **I agree everything will be deleted including files, apps, and settings**, then select **Next**.

   ![Windows 11 install option selected](./screenshots/17-windows-11-install-option.png)

3. At **Product key**, enter a valid Windows 11 Pro key or select **I don’t have a product key** if you have a valid license and will activate Windows after installation.

   ![Windows 11 product key screen with I don’t have a product key option](./screenshots/18-windows-11-product-key.png)

4. On **Select Image**, select **Windows 11 Pro**, then select **Next**. If your product key selects the edition automatically, confirm it is Pro. Pro supports on-premises Active Directory domain join; Home does not.

   ![Windows 11 Pro selected](./screenshots/19-windows-11-pro-selected.png)

5. On the license terms page, review the terms and select **Accept**. If an older installer asks for an installation type, select **Custom: Install Windows only (advanced)**.

6. Select **Disk 0 Unallocated Space**. Verify the size matches the disk you created in Step 4, then select **Next**.

   ![Windows 11 installation drive selected](./screenshots/20-windows-11-installation-drive.png)

7. On **Ready to install**, select **Install** if that confirmation appears. Wait for installation to finish. Allow the VM to restart without booting from the ISO again.

## Step 6: Complete Windows 11 initial setup

1. Complete the region, keyboard and network prompts as they appear. Keep NAT enabled during initial setup. At **Name your device**, enter `WIN11-CLIENT01` and select **Next**. Allow the VM to restart.

   ![Windows 11 device name set to WIN11-CLIENT01](./screenshots/21-win11-device-name.png)

2. When asked how to set up the device, select **Set up for work or school**, then select **Next**.

   ![Windows 11 set up for work or school selected](./screenshots/22-win11-work-school-setup.png)

3. On the work or school sign-in screen, select **Sign-in options** instead of entering an organization account.

   ![Windows 11 sign-in options selected](./screenshots/23-win11-sign-in-options.png)

4. Select **Domain join instead** to continue with local account setup.

   ![Windows 11 Domain join instead option selected](./screenshots/24-win11-domain-join-instead.png)

   This option creates a local account. The actual domain join takes place in Lab 04.

5. Enter `localadmin` as the local account name, then select **Next**.

   ![Local account name entered as localadmin](./screenshots/25-win11-localadmin-account.png)

6. Enter a strong lab-only password for `localadmin` and select **Next**. Reenter the password on the confirmation screen when prompted.

   ![Local account password field redacted](./screenshots/26-win11-localadmin-password.png)

7. Complete all three security questions using lab-only answers, not personal recovery answers.

   ![First of three local account security questions with answer redacted](./screenshots/27-win11-security-questions.png)

8. Review the privacy settings if prompted, disable optional features not needed for the lab, and select **Accept**. Finish setup and confirm the desktop loads.

   ![Windows 11 desktop loaded](./screenshots/28-windows-11-desktop.png)

Use `.\localadmin` to sign in to the local account after joining the domain.

## Step 7: Verify the Windows 11 edition and version

On `WIN11-CLIENT01`, open **Settings > System > About** and confirm that **Edition** under **Windows specifications** is **Windows 11 Pro**. My installation uses version `25H2`, OS build `26200.8037`, and the local account `localadmin`.

![Windows 11 Pro 25H2 and local account confirmed](./screenshots/29-windows-11-pro-confirmed.png)

## Step 8: Verify the network adapter settings

NAT provides internet access for setup but does not connect the VMs directly by default. Labs 01 and 04 configure the shared internal network.

1. Shut down both VMs using the Windows power menu. In VirtualBox Manager, select `DC01`, open **Settings**, switch to **Expert** if needed, and select **Network > Adapter 1**. Check **Enable Network Adapter**, set **Attached to** to **NAT**, and check **Virtual Cable Connected**. Do not add port forwarding rules. Select **OK**.

   ![DC01 network adapter set to NAT](./screenshots/30-dc01-network-adapter-nat.png)

2. Repeat the same settings for `WIN11-CLIENT01`.

   ![WIN11-CLIENT01 network adapter set to NAT](./screenshots/31-win11-network-adapter-nat.png)

---

## Results

- Verified both operating systems boot successfully, the local accounts are accessible and both VMs use NAT for initial setup.

Before continuing on a new build, remove any remaining installation ISOs, install Windows updates and confirm the client hostname.

## References

- [Windows 11 requirements](https://learn.microsoft.com/en-us/windows/whats-new/windows-11-requirements)
- [VirtualBox VM settings](https://docs.oracle.com/en/virtualization/virtualbox/7.2/user/working-with-vms.html)
- [Install Windows Server](https://learn.microsoft.com/en-us/windows-server/get-started/install-windows-server)
- [Windows installation media and clean installation](https://support.microsoft.com/en-us/windows/deployment/install-upgrade/reinstall-windows-with-the-installation-media)

[Next: Domain Controller & DNS ➔](../01-domain-controller-dns/README.md)
