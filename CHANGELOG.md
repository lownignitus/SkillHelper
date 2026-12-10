# Skill Helper Changelog

## [6.1.0] - December 10, 2026

### Bug Fixes

- Keep the bar's tier on the first open after login ([e1d1689](https://github.com/lownignitus/SkillHelper/commit/e1d16899a0356f28ba44194aabd4f3b76f229f70))
- Clear the stale filter reset button on tier change ([7f349f1](https://github.com/lownignitus/SkillHelper/commit/7f349f1544014a95755846ab0b8475373d321a67))
- Open auto bars on the highest tier learned ([6edb72b](https://github.com/lownignitus/SkillHelper/commit/6edb72bcc836f21d4f01a289bf137365f137aa4d))
- Open the profession window in one click after closing it ([7262c1a](https://github.com/lownignitus/SkillHelper/commit/7262c1a7c12778c35ec79a75162d56b63b4bc5f3))
- Place the training alert at the bar's left edge ([cb60c0f](https://github.com/lownignitus/SkillHelper/commit/cb60c0fc2827cc6cd47016591d949f04497129fe))

### Documentation

- Describe tiers, the tier menu and the training alert ([3b5451b](https://github.com/lownignitus/SkillHelper/commit/3b5451b54bd76e5cb419731414c3cd38cee377ea))

### Maintenance

- Reword the Notes line as a player-facing summary ([935346b](https://github.com/lownignitus/SkillHelper/commit/935346b502e1be02623a559a5ee8bfd99a0d5c68))

### New Features

- Open the profession window on the pinned tier ([a4b843b](https://github.com/lownignitus/SkillHelper/commit/a4b843b693ce2a7b50778cbb4b132450ea5c3802))
- Mark pinned bars with a pin icon ([22201c8](https://github.com/lownignitus/SkillHelper/commit/22201c83b517b94c44ff11793838e1a0d586e99f))
- Add a right-click menu to pick a bar's tier ([3451bc6](https://github.com/lownignitus/SkillHelper/commit/3451bc68f4c9ed7b06e5f3a2d4880de4efebde95))
- Save a pinned tier for each bar ([8982c7e](https://github.com/lownignitus/SkillHelper/commit/8982c7eb821fa99dbf463fc2614b32606721ff17))
- Show tiers and a new-tier alert instead of the red bar ([a0b7e62](https://github.com/lownignitus/SkillHelper/commit/a0b7e62caa0d5ec9409cd23c9b2b271094ef988a))
- Read tier levels at login and add cooking and fishing ([8f89609](https://github.com/lownignitus/SkillHelper/commit/8f8960925732ed93328ea672f7fbcf5eb7153e55))
- Add a module that reads profession tiers ([7c9f951](https://github.com/lownignitus/SkillHelper/commit/7c9f951e1bea52ee73caed884831d7f99e0cb845))

### Refactored

- Remove the unused training colors ([241017c](https://github.com/lownignitus/SkillHelper/commit/241017cfd38a10cfc939099b5c44bc77a05b8ea8))

## [6.0.1] - December 09, 2026

### Maintenance

- Label breaking changes in the changelog ([e9af59c](https://github.com/lownignitus/SkillHelper/commit/e9af59c2f4c706c4a424cff319015888af9884bb))

## [6.0.0] - December 09, 2026

### Bug Fixes

- Pass the training color's green and blue in order ([a1446dd](https://github.com/lownignitus/SkillHelper/commit/a1446dd50585c3b253232f9d79d6c6b2543b8261))
- Prune saved settings that no longer have a default ([859f8cd](https://github.com/lownignitus/SkillHelper/commit/859f8cd38f16ed5d014cb5380094471cd0047b79))
- Guard the lock button in ns.locker ([ce968ed](https://github.com/lownignitus/SkillHelper/commit/ce968ed263c1dcf83b97f1b025a0ded9e3aed049))
- Stop leaking stray globals from bars and options ([a9c90e7](https://github.com/lownignitus/SkillHelper/commit/a9c90e78bbb7a1631433248d6bf0499c76b0cb6f))
- Make the options backdrop style local ([3b33204](https://github.com/lownignitus/SkillHelper/commit/3b33204c4d028880c1b22781d637833864d3e189))
- Keep gathering profession bars keyed by profession name ([102db5a](https://github.com/lownignitus/SkillHelper/commit/102db5a0103bddb161125fa19e1e93becf4c95b6))
- Name the cooking checkbox local correctly ([bda86c0](https://github.com/lownignitus/SkillHelper/commit/bda86c019defc10c48f8581521f24fbc2db0d488))
- Retry bar updates skipped during combat ([53a2d9b](https://github.com/lownignitus/SkillHelper/commit/53a2d9b0b2ae512208c2fa2a7b8a6ebda8eaf24a))
- Pick the archaeology skill cap after reading the skill line ([468c2c8](https://github.com/lownignitus/SkillHelper/commit/468c2c8b685637aa38b46d93620fe00b643ee050))
- Round slider values to the nearest step ([4302841](https://github.com/lownignitus/SkillHelper/commit/4302841954723195b2579a8825b17e0764c5709f))
- Hook the panel into the modern Settings callbacks ([32945a0](https://github.com/lownignitus/SkillHelper/commit/32945a08f5f65f74b46940032ca44d48f9cda220))
- Make shReset restore the default settings ([f314038](https://github.com/lownignitus/SkillHelper/commit/f314038df166a39fedef170c8a91469ea4de4aa6))
- Open the settings panel by category id ([14456f9](https://github.com/lownignitus/SkillHelper/commit/14456f986b7197a41e3f834ffffe52a944f4f9ab))
- Bump interface to 120107 for patch 12.1.7 ([039ba6a](https://github.com/lownignitus/SkillHelper/commit/039ba6ac564f9589458c789e1bd8fc2c228750d3))

### Documentation

- Rewrite the README for the current addon ([5b95484](https://github.com/lownignitus/SkillHelper/commit/5b954842e7eadf725498afdf34e383989534516a))

### Maintenance

- Remove unused defaults and the imgFolder local ([2fdbd7b](https://github.com/lownignitus/SkillHelper/commit/2fdbd7b72bb260b425d87187b2d2e8a9e93b2f27))
- Remove unused images ([24839ed](https://github.com/lownignitus/SkillHelper/commit/24839ed72a3f49bc7de799904dbb515005f26d12))
- Remove the bundled libraries ([30c58e3](https://github.com/lownignitus/SkillHelper/commit/30c58e31a90705ba980c6d2cf58eb5a5b1725780))
- Align metadata with the iLvLr layout ([edbb3fc](https://github.com/lownignitus/SkillHelper/commit/edbb3fc12337ea15d1cd9a2d69b3d8866d80e2a3))
- Ignore os junk files ([75ab540](https://github.com/lownignitus/SkillHelper/commit/75ab540023f8cebfdc8da6282b320968ee702340))
- Add release script ([c789670](https://github.com/lownignitus/SkillHelper/commit/c7896702d80aaeda522c595897267a792edb433a))
- Add git-cliff changelog config ([cc15181](https://github.com/lownignitus/SkillHelper/commit/cc15181eb4b70b24306f0b2e1c2b15f8b168abbb))
- Add CurseForge packager config ([352fb3b](https://github.com/lownignitus/SkillHelper/commit/352fb3b54ffbb2918c21a70a3427f19c812e7f81))
- Exclude release tooling from source archives ([17aeeaa](https://github.com/lownignitus/SkillHelper/commit/17aeeaaff06a7b3b7f5f4bf1ab6a017c4f029a36))

### New Features

- Apply the Reverse setting without a reload ([7fe6ca3](https://github.com/lownignitus/SkillHelper/commit/7fe6ca34bda79464f4848856e42d21b89657d4a0))
- **Breaking:** Replace the minimap button with the addon compartment ([ed35df2](https://github.com/lownignitus/SkillHelper/commit/ed35df2a3189d706c61b2b028173e6a84e23951e))
- Add an Addon Compartment entry ([5797631](https://github.com/lownignitus/SkillHelper/commit/5797631f850bc609ccb7e1d9ae30302b73c0a9f1))

### Refactored

- Show and hide bars from a set of drawn professions ([3f58bb1](https://github.com/lownignitus/SkillHelper/commit/3f58bb1dc51e7d433c3f862eb25dcb91fa8c2345))
- Keep the bar offset local to ns.updateData ([fc25cde](https://github.com/lownignitus/SkillHelper/commit/fc25cde407f12e68ad82c284525997f6b0411425))
- Send chat output through one prefixed ns.print ([1b8f3e5](https://github.com/lownignitus/SkillHelper/commit/1b8f3e52f05599001d6f7019c49fa01a1205ac1d))
- Merge the five bar toggles into ns.toggleBar ([79e4b2c](https://github.com/lownignitus/SkillHelper/commit/79e4b2cdf70d12150a4c24c70a10c9d64587438d))
- Look up profession spells in ns.getButton ([cc2995c](https://github.com/lownignitus/SkillHelper/commit/cc2995c7be697f0f6609970c9292e3cb1baeb809))
- Move the addon's functions from globals onto ns ([03ccc53](https://github.com/lownignitus/SkillHelper/commit/03ccc539035e1c31ae59f90fbba8288f37d079dd))
- Drop global frame names, share frames through ns ([b1f72fd](https://github.com/lownignitus/SkillHelper/commit/b1f72fd6d932dd9f16ee9164dfe19225467ef643))
- Rename SkillHelper.lua to Core.lua ([cd79c4f](https://github.com/lownignitus/SkillHelper/commit/cd79c4f26c7c54f139012a4cc0ec7c12725633ca))
- Move the main window and pet battle hooks into Display.lua ([5015db4](https://github.com/lownignitus/SkillHelper/commit/5015db47658d45901a6a2f41dec817416caef02f))
- Move bar drawing and updates into Bars.lua ([19a13e0](https://github.com/lownignitus/SkillHelper/commit/19a13e0cc32f4d20acde8bbeb54272176b7b6d9f))
- Move the options panel and compartment into Options.lua ([6a4b711](https://github.com/lownignitus/SkillHelper/commit/6a4b7111854ef851e37d9b0ca7ead1da9dba8416))
- Move defaults, slash command and toggles into Settings.lua ([5951254](https://github.com/lownignitus/SkillHelper/commit/5951254660927da9d60a7ba89d418436a31c88db))
- Move profession data and styles into Data.lua ([b8810ce](https://github.com/lownignitus/SkillHelper/commit/b8810cee5cff86cbe64ee433e026958491fc1e17))
- Share one namespace across the addon's files ([b67c7a1](https://github.com/lownignitus/SkillHelper/commit/b67c7a195f0ea9da21f6a806ad046f065ba3020f))
- Remove pre-Dragonflight settings fallbacks ([687627d](https://github.com/lownignitus/SkillHelper/commit/687627d10966f4847506814e60e08a5c2ff2521e))
- Stop reading X-Maintainer from the TOC ([2c5f660](https://github.com/lownignitus/SkillHelper/commit/2c5f6604187c1adcf7b64eb829f5334a65f61d0e))

---
*Generated by git-cliff*
