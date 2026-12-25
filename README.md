# Heronite for Arch Linux

The [Heronite repository](https://github.com/RafaelGoulartB/arch-heronite) ships the same prebuilt package as GitHub Releases. If you installed it with `pacman -U`, you can keep that installation.

**Quick install**

The [installer](https://github.com/RafaelGoulartB/arch-heronite/blob/main/install.sh) verifies and trusts the Heronite signing key, adds the repository and runs a full system upgrade with Pacman.

```bash
curl -fsSL https://rafaelgoulartb.github.io/arch-heronite/install.sh | bash
```

<details>
<summary><b>Manual installation</b></summary>

Trust the Heronite signing key once:

```bash
curl -fsSL https://rafaelgoulartb.github.io/arch-heronite/heronite.asc | sudo pacman-key --add -
sudo pacman-key --lsign-key 74FB1BB90B24A2603437689F66C50A11CFDA226E
```

Add these lines once at the end of `/etc/pacman.conf`:

```ini
[heronite]
SigLevel = Required TrustedOnly
Server = https://rafaelgoulartb.github.io/arch-heronite/$arch
```

Install Heronite and update your system:

```bash
sudo pacman -Syu --needed heronite
```

</details>

Future releases arrive with your usual `sudo pacman -Syu`.

## Publishing

[GitHub Actions](https://github.com/RafaelGoulartB/arch-heronite/actions/workflows/publish.yml) checks for a new stable Heronite release twice an hour. After deployment, the workflow records the published tag in [version](version). Run the workflow manually to rebuild the current release. GitHub may pause scheduled workflows after 60 days of repository inactivity.

The build verifies the upstream Minisign signature and version before signing the package and repository databases with the dedicated OpenPGP key in `ARCH_SIGNING_KEY`. GitHub Pages serves the latest successful build. The public key fingerprint is `74FB1BB90B24A2603437689F66C50A11CFDA226E`.
