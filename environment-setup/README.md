# Environment Setup

I set up a Windows Server 2022 VM and a Windows 11 Pro VM in VirtualBox for the six Active Directory labs.

- `DC01`: Windows Server 2022 Standard Evaluation (Desktop Experience)
- `WIN11-CLIENT01`: Windows 11 Pro

## Software and hardware

- [Oracle VirtualBox](https://www.oracle.com/virtualization/technologies/vm/downloads/virtualbox-downloads.html)
- 64-bit Intel or AMD host with virtualization enabled and enough free space for both virtual disks
- [Windows Server 2022 Evaluation ISO](https://www.microsoft.com/en-us/evalcenter/download-windows-server-2022) and [Windows 11 x64 ISO](https://www.microsoft.com/en-us/software-download/windows11) with a valid Pro license
- Lab-only passwords and security answers

I recommend 24 GB of host RAM to run both VMs alongside other applications.

---

## Step 1: Create the Windows Server 2022 virtual machine

1. In **Oracle VirtualBox Manager**, select **New** and expand **Virtual machine name and operating system**.

   - **VM Name:** `DC01`
   - **VM Folder:** Default location
   - **ISO Image:** Windows Server 2022 ISO
   - **OS:** Microsoft Windows
   - **OS Version:** Windows Server 2022 (64-bit)
   - **Proceed with Unattended Installation:** Unchecked

   ![DC01 name, ISO and unattended installation disabled](./screenshots/01-dc01-name-iso-skip-unattended.png)

2. Under **Specify virtual hardware**, set the memory, CPU count and firmware.

   - **Base Memory:** `8192 MB`
   - **Number of CPUs:** `2`
   - **Use EFI:** Unchecked

   ![DC01 memory and processor settings](./screenshots/02-dc01-memory-processors.png)

3. Under **Specify virtual hard disk**, select **Create a New Virtual Hard Disk**.

   - **Location:** Default `DC01.vdi` path
   - **Disk Size:** `60 GB`
   - **Hard Disk File Type and Format:** VDI (VirtualBox Disk Image)
   - **Pre-allocate Full Size:** Unchecked

   ![DC01 virtual hard disk size](./screenshots/03-dc01-hard-disk.png)

4. Select **Finish**. In **Details**, verify the memory, CPU count and mounted server ISO. Confirm **Adapter 1** shows **NAT**.

   ![DC01 virtual machine summary](./screenshots/04-dc01-vm-summary.png)

The VirtualBox name and Windows hostname are separate. Set the server hostname in Lab 01.

## Step 2: Install Windows Server 2022 with Desktop Experience

1. Start `DC01` from the server ISO and select **Install now**.

2. Choose **Windows Server 2022 Standard Evaluation (Desktop Experience)**.

   ![Windows Server 2022 Desktop Experience selected](./screenshots/05-server-desktop-experience-selected.png)

   Desktop Experience includes the GUI used in these labs. Switching from Server Core requires reinstalling Windows.

3. Accept the license terms and choose **Custom: Install Microsoft Server Operating System only (advanced)**.

   ![Windows Server custom installation selected](./screenshots/06-server-custom-installation.png)

4. Install Windows on **Drive 0 Unallocated Space** (`60 GB`).

   ![Windows Server installation drive selected](./screenshots/07-server-installation-drive.png)

5. On restart, boot from the virtual disk.

> [!TIP]
> If Windows Setup starts again, power off the VM and eject the ISO under **Settings > Storage**. Leave `DC01.vdi` attached.

## Step 3: Complete Windows Server sign-in and verify Server Manager

1. On **Customize settings**, set a strong lab-only password for the local `Administrator` account.

   ![Administrator account password creation screen](./screenshots/08-admin-password-creation.png)

2. At the lock screen, select **Input > Keyboard > Insert Ctrl-Alt-Del** in VirtualBox.

   ![VirtualBox Keyboard menu showing Insert Ctrl-Alt-Del](./screenshots/09-ctrl-alt-del-sent.png)

3. Sign in as the local `Administrator`.

   ![Administrator sign-in screen with password field redacted](./screenshots/10-admin-password-sign-in.png)

4. Verify that **Server Manager > Dashboard** loads.

   ![Server Manager dashboard after sign-in](./screenshots/12-server-manager-open.png)

---

## Step 4: Create the Windows 11 client virtual machine

1. In VirtualBox Manager, select **New** and expand **Virtual machine name and operating system**.

   - **VM Name:** `WIN11-CLIENT01`
   - **VM Folder:** Default location
   - **ISO Image:** Windows 11 ISO
   - **OS:** Microsoft Windows
   - **OS Version:** Windows 11 (64-bit)
   - **Proceed with Unattended Installation:** Unchecked

   ![WIN11-CLIENT01 name, ISO and unattended installation disabled](./screenshots/13-win11-name-iso-skip-unattended.png)

   VirtualBox may detect Windows 11 Home. Choose Pro during installation for Active Directory domain join.

2. Under **Specify virtual hardware**, set **Base Memory** to `4096 MB`, assign `2` CPUs and enable **Use EFI**.

   ![WIN11-CLIENT01 memory and processor settings](./screenshots/14-win11-memory-processors.png)

3. Under **Specify virtual hard disk**, select **Create a New Virtual Hard Disk**.

   - **Location:** Default `WIN11-CLIENT01.vdi` path
   - **Disk Size:** `80 GB` recommended. Windows 11 requires at least `64 GB`. The original lab VM used `60 GB`.
   - **Hard Disk File Type and Format:** VDI (VirtualBox Disk Image)
   - **Pre-allocate Full Size:** Unchecked

   ![WIN11-CLIENT01 virtual hard disk size](./screenshots/15-win11-hard-disk.png)

4. Select **Finish**. In **Details**, verify TPM 2.0, EFI, Secure Boot, the Windows 11 ISO and the disk size. Confirm **Adapter 1** shows **NAT**.

   ![WIN11-CLIENT01 virtual machine summary](./screenshots/16-win11-vm-summary.png)

   To adjust firmware settings, power off the VM and open **Settings > System > Motherboard** in **Expert** mode.

## Step 5: Install Windows 11 Pro

1. Boot `WIN11-CLIENT01` from the Windows 11 ISO.

2. Select **Install Windows 11**. Accept the deletion warning only on the new, empty VM.

   ![Windows 11 install option selected](./screenshots/17-windows-11-install-option.png)

3. Enter a Windows 11 Pro key or choose **I don’t have a product key** to activate later with a valid license.

   ![Windows 11 product key screen with I don’t have a product key option](./screenshots/18-windows-11-product-key.png)

4. Select **Windows 11 Pro** or verify that the product key selected it automatically.

   ![Windows 11 Pro selected](./screenshots/19-windows-11-pro-selected.png)

5. Accept the license terms and select **Disk 0 Unallocated Space**. Verify the target disk size before installation.

   ![Windows 11 installation drive selected](./screenshots/20-windows-11-installation-drive.png)

6. Select **Install** and boot from the virtual disk on restart.

## Step 6: Complete Windows 11 initial setup

1. Keep NAT enabled during setup. At **Name your device**, enter `WIN11-CLIENT01`.

   ![Windows 11 device name set to WIN11-CLIENT01](./screenshots/21-win11-device-name.png)

2. Select **Set up for work or school**.

   ![Windows 11 set up for work or school selected](./screenshots/22-win11-work-school-setup.png)

3. On the sign-in screen, select **Sign-in options**.

   ![Windows 11 setup with Sign-in options highlighted](./screenshots/23-win11-sign-in-options.png)

4. Select **Domain join instead** to create a local account. The workstation joins `corp.local` in Lab 04.

   ![Windows 11 setup with Domain join instead highlighted](./screenshots/24-win11-domain-join-instead.png)

5. Enter `localadmin` as the username.

   ![Local account name entered as localadmin](./screenshots/25-win11-localadmin-account.png)

6. Use a unique lab password and fictional answers to the security questions.

   ![Local account password field redacted](./screenshots/26-win11-localadmin-password.png)

   ![First of three local account security questions with answer redacted](./screenshots/27-win11-security-questions.png)

Use `.\localadmin` to sign in to the local account after joining the domain.

## Step 7: Verify the Windows 11 edition and version

In **Settings > System > About**, confirm that `localadmin` is a local account and **Edition** shows **Windows 11 Pro**. This VM runs version `25H2`, build `26200.8037`.

![Windows 11 Pro 25H2 and local account confirmed](./screenshots/29-windows-11-pro-confirmed.png)

## Step 8: Verify the network adapter settings

NAT provides internet access during setup. Domain traffic uses the shared internal network, `AD-Lab`.

With both VMs powered off, open **Settings > Network > Adapter 1** for each VM. Enable the adapter, set **Attached to** to **NAT** and check **Virtual Cable Connected**. Leave port forwarding empty.

![DC01 network adapter set to NAT](./screenshots/30-dc01-network-adapter-nat.png)

![WIN11-CLIENT01 network adapter set to NAT](./screenshots/31-win11-network-adapter-nat.png)

---

## Results

- Verified both operating systems boot successfully, the local accounts are accessible and both VMs use NAT for initial setup.

Before continuing, eject any remaining installation ISOs, install Windows updates and confirm the client hostname is `WIN11-CLIENT01`.

## References

- [Windows 11 requirements](https://learn.microsoft.com/en-us/windows/whats-new/windows-11-requirements)
- [VirtualBox VM settings](https://docs.oracle.com/en/virtualization/virtualbox/7.2/user/working-with-vms.html)
- [Install Windows Server](https://learn.microsoft.com/en-us/windows-server/get-started/install-windows-server)
- [Windows installation media and clean installation](https://support.microsoft.com/en-us/windows/deployment/install-upgrade/reinstall-windows-with-the-installation-media)

[Next: Domain Controller & DNS ➔](../01-domain-controller-dns/README.md)
