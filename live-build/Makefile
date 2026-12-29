# =============================================================================
# CyberDeckOS PROFESSIONAL v3.2.0 — One-Command Automated Debian live-build Makefile
# Usage:
#   make deps      # Install live-build, make, git, xorriso, squashfs-tools
#   make config    # Configure Debian 13 (trixie) amd64 Hybrid BIOS+UEFI live-build
#   make sync      # Inject latest CyberDeckOS apps, themes, wallpapers & scripts into includes.chroot
#   make build     # Full one-command automated build -> CyberDeckOS.iso + SHA-256
#   make remaster  # Fast incremental remaster from existing CyberDeckOS.iso
#   make clean     # Clean intermediate live-build artifacts
# =============================================================================

SHELL := /usr/bin/env bash
DISTRO := trixie
ARCH := amd64
ISO_NAME := CyberDeckOS.iso
REPO_ROOT := $(abspath ..)

.PHONY: help deps config sync build remaster clean

help:
	@echo "CyberDeckOS v3.2.0 Automated ISO Build System (Debian live-build)"
	@echo "  make deps      - Install live-build & ISO build dependencies"
	@echo "  make config    - Initialize Debian $(DISTRO) ($(ARCH)) Hybrid BIOS+UEFI config"
	@echo "  make sync      - Copy CyberDeckOS apps, branding, wallpapers & optimizers into config/includes.chroot"
	@echo "  make build     - Run full automated 'sudo lb build' -> ../$(ISO_NAME) + .sha256"
	@echo "  make remaster  - Run fast remaster script against ../$(ISO_NAME)"
	@echo "  make clean     - Clean live-build temporary files"

deps:
	sudo apt-get update
	sudo apt-get install -y make git live-build xorriso squashfs-tools isolinux syslinux-common grub-efi-amd64-bin grub-pc-bin mtools

config:
	sudo lb config \
		--distribution "$(DISTRO)" \
		--architectures "$(ARCH)" \
		--archive-areas "main contrib non-free non-free-firmware" \
		--binary-images iso-hybrid \
		--bootloaders "syslinux,grub-efi" \
		--debian-installer none \
		--apt-recommends true \
		--iso-application "CyberDeckOS PROFESSIONAL v3.2.0 NEON APEX ULTRA" \
		--iso-publisher "FuturisticSoftwares (White Hat Developer)" \
		--iso-volume "CYBERDECKOS_V3_2_0" \
		--bootappend-live "boot=live components quiet splash loglevel=0 rd.systemd.show_status=false udev.log_level=0 vt.global_cursor_default=0 locales=en_US.UTF-8 username=whitehat hostname=cyberdeckos"
	chmod +x config/hooks/live/*.hook.chroot

sync:
	mkdir -p config/includes.chroot/usr/local/bin \
		config/includes.chroot/opt/cyberdeck \
		config/includes.chroot/usr/share/backgrounds/cyberdeckos \
		config/includes.chroot/usr/share/plymouth/themes/cyberdeckos \
		config/includes.chroot/usr/share/sddm/themes/cyberdeckos-holo \
		config/includes.chroot/usr/share/pixmaps \
		config/includes.chroot/etc/skel
	cp -f "$(REPO_ROOT)/backend/cyberdeck-optimize.sh"             config/includes.chroot/usr/local/bin/cyberdeck-optimize
	cp -f "$(REPO_ROOT)/scripts/cyberdeckos-optimize.sh"           config/includes.chroot/usr/local/bin/cyberdeckos-optimize.sh
	cp -f "$(REPO_ROOT)/scripts/cyberdeckos-ultra-optimize.sh"     config/includes.chroot/usr/local/bin/cyberdeckos-ultra-optimize.sh
	cp -f "$(REPO_ROOT)/scripts/cyberdeck-install-steam.sh"        config/includes.chroot/usr/local/bin/cyberdeck-install-steam
	cp -f "$(REPO_ROOT)/scripts/cyberdeck-update.sh"               config/includes.chroot/usr/local/bin/cyberdeck-update
	cp -f "$(REPO_ROOT)/scripts/cyberdeckos-optimize.sh"           config/includes.chroot/etc/skel/cyberdeckos-optimize.sh
	cp -f "$(REPO_ROOT)/scripts/cyberdeckos-ultra-optimize.sh"     config/includes.chroot/etc/skel/cyberdeckos-ultra-optimize.sh
	cp -rf "$(REPO_ROOT)/apps/."                                   config/includes.chroot/opt/cyberdeck/
	cp -rf "$(REPO_ROOT)/desktop/wallpapers/."                     config/includes.chroot/usr/share/backgrounds/cyberdeckos/
	cp -rf "$(REPO_ROOT)/desktop/plymouth/cyberdeckos/."           config/includes.chroot/usr/share/plymouth/themes/cyberdeckos/
	cp -rf "$(REPO_ROOT)/desktop/login-theme/sddm-cyberdeckos-holo/." config/includes.chroot/usr/share/sddm/themes/cyberdeckos-holo/
	cp -f "$(REPO_ROOT)/desktop/icons/cyberdeckos-logo.png"        config/includes.chroot/usr/share/pixmaps/cyberdeckos-logo.png
	cp -f "$(REPO_ROOT)/desktop/icons/cyberdeckos-logo.svg"        config/includes.chroot/usr/share/pixmaps/cyberdeckos-logo.svg
	find config/includes.chroot/usr/local/bin config/includes.chroot/etc/skel -type f -name '*cyberdeck*' -exec sed -i 's/\r$$//' {} + -exec chmod +x {} +
	chmod +x config/hooks/live/*.hook.chroot

build: config sync
	sudo lb build
	@if [ -f live-image-amd64.hybrid.iso ]; then \
		mv -f live-image-amd64.hybrid.iso "$(REPO_ROOT)/$(ISO_NAME)"; \
		(cd "$(REPO_ROOT)" && sha256sum "$(ISO_NAME)" > "$(ISO_NAME).sha256"); \
		ls -lh "$(REPO_ROOT)/$(ISO_NAME)"; \
		cat "$(REPO_ROOT)/$(ISO_NAME).sha256"; \
	fi

remaster:
	sudo bash "$(REPO_ROOT)/scripts/build-cyberdeckos-v3.1.0-iso-remaster.sh" "$(REPO_ROOT)/$(ISO_NAME)"

clean:
	sudo lb clean --binary
	rm -rf config/includes.chroot/opt/cyberdeck
