# 2. Homebrew Channel, BootMii, NAND backup, and Priiloader

This section describes an **original Wii on System Menu 4.3**. Confirm the console type before continuing. Do not reuse these IOS instructions for a Wii U's vWii or a Wii mini.

## Why recovery comes before loaders

The Homebrew Channel launches applications. BootMii can create a console-specific NAND backup. Priiloader starts before the System Menu and provides another recovery/control layer. Installing recovery tools and making a backup before cIOS changes reduces the consequences of a bad install or later mistake.

## A. Trigger the exploit

The field report used the LetterBomb-style workflow. The maintained guide now offers several exploit choices, so check [Get Started](https://wii.hacks.guide/get-started.html) first.

For LetterBomb:

1. On the Wii, open **Wii Settings** and verify System Menu `4.3` plus the region letter (`U`, `E`, `J`, or `K`).
2. Open **Internet → Console Information** and record the console's complete MAC address privately.
3. Visit [please.hackmii.com](https://please.hackmii.com/).
4. Enter your own MAC and select the matching region. Never publish the MAC or reuse an example.
5. Leave **Bundle the HackMii Installer** selected and download the bundle.
6. Extract it. Place `private/` and `boot.elf` at the SD root, not inside another folder.
7. Insert the card in the Wii's front SD slot.
8. Open the Wii Message Board and select the red bomb letter. Check yesterday/tomorrow if the date boundary hides it.

If the red letter is absent, verify the Wii date, region, MAC, FAT32 format, and SD slot. If selecting it freezes, verify the selected region. See the maintained [LetterBomb guide](https://wii.hacks.guide/letterbomb.html) for current troubleshooting.

## B. Install Homebrew Channel and BootMii

In HackMii Installer:

1. Wait for **Press 1 to continue**.
2. Install **The Homebrew Channel**.
3. Open the BootMii menu.
4. Install **BootMii as IOS**.
5. If **Install BootMii as boot2** is offered, install it too. Boot2 provides stronger recovery because it can start before more of the system; it is available mainly on older Wiis.
6. Exit to Homebrew Channel.

These choices follow the maintained [Homebrew Channel and BootMii guide](https://wii.hacks.guide/hbc.html).

Homebrew applications must be one directory below `apps`:

```text
SD:/apps/example-app/
├── boot.dol
├── meta.xml
└── icon.png
```

Do not accidentally create `SD:/apps/apps/example-app`.

## C. Make and protect the NAND backup

Launch BootMii from Homebrew Channel and create a NAND backup before installing cIOS. BootMii is normally controlled using the Wii's front-panel POWER/RESET buttons or a GameCube controller because Wii Remotes do not work in BootMii.

After verification completes:

1. Power off and copy `nand.bin` and `keys.bin` to the Mac.
2. Keep a second offline backup.
3. Do not rename them in the copy retained for restoration unless the original names are also documented.
4. Never upload them to GitHub. They are unique, sensitive console material.

Follow the NAND-backup page linked from the maintained [HackMii guide](https://wii.hacks.guide/hbc.html) because restoration procedures are console-specific and high risk.

## D. Install Priiloader

1. Download the current Priiloader Installer and Load Priiloader packages from the links in the [maintained Priiloader guide](https://wii.hacks.guide/priiloader.html).
2. Merge each package's `apps` directory into `SD:/apps`; do not replace unrelated applications.
3. Launch **Priiloader Installer** from Homebrew Channel.
4. Press `+` on the Wii Remote (or `A` on a GameCube controller) to install.
5. Test entry by holding RESET while powering on the original Wii.
6. In **System Menu Hacks**, consider the upstream-recommended options, including blocking disc and online updates. Save settings.

Why block updates: an official update can replace custom IOS slots or otherwise undo parts of a working homebrew configuration.

## Stop conditions

Stop and re-check the current upstream guide if:

- the console is a Wii U/vWii or Wii mini;
- HackMii reports that Homebrew Channel cannot be installed;
- BootMii or Priiloader installation shows an error;
- the SD card becomes read-only;
- a guide asks you to install a System Menu or IOS intended for another console type;
- power is unstable.
