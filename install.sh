#!/bin/bash
#
# Dotfiles installation script
# This script installs the dotfiles to your home directory.

filesToIgnore=("README.md" "install.sh" ".gitignore")
packagesToInstall="git curl flatpak emacs-nox xdg-utils unzip bash-completion nodejs npm"

distro=$(awk -F= '/^ID=/{print $2}' /etc/os-release 2>/dev/null | tr -d '"')

if [[ "$distro" == "arch" || "$distro" == "manjaro" ]]; then
	distro="arch"
	if ! grep -q "source \$HOME/.custom_bashrc" "$HOME/.bashrc"; then
		sudo pacman -Sy --needed --noconfirm base-devel ${packagesToInstall}
		# Install yay AUR helper
		git clone https://aur.archlinux.org/yay-bin.git && cd yay-bin && makepkg -si
	fi
elif [[ "$distro" == "ubuntu" || "$distro" == "debian" || "$distro" == "raspbian" ]]; then
	distro="debian"
	if ! grep -q "source \$HOME/.custom_bashrc" "$HOME/.bashrc"; then
		sudo apt update && sudo apt install -y build-essential ${packagesToInstall}
		sudo apt remove -y snap snapd
	fi
elif [[ "$distro" == "fedora" || "$distro" == "rhel" || "$distro" == "centos" ]]; then
	distro="fedora"
	if ! grep -q "source \$HOME/.custom_bashrc" "$HOME/.bashrc"; then
		# nodejs is versioned on Fedora, so swap it for the current stream
		sudo dnf group install -y development-tools
		sudo dnf install -y --skip-unavailable ${packagesToInstall//nodejs npm/nodejs22 nodejs22-npm}
	fi
elif [[ "$OSTYPE" == darwin* ]]; then
	distro="macos"
	command -v brew &> /dev/null || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" < /dev/tty
	eval "$(/opt/homebrew/bin/brew shellenv)"
	if ! grep -q "source \$HOME/.custom_bashrc" "$HOME/.bashrc"; then
		brew install bash bash-completion@2 emacs node
		echo /opt/homebrew/bin/bash | sudo tee -a /etc/shells
		chsh -s /opt/homebrew/bin/bash
		echo '[ -f ~/.bashrc ] && . ~/.bashrc' >> ~/.bash_profile
	fi
else
	echo "Unsupported distribution. Exiting."
	exit 1
fi

# Check if we're running from a git clone or need to clone to tmp
if [ -d ".git" ] && git config --get remote.origin.url | grep -q "donnybeelo/dotfiles"; then
	DOTFILES_DIR="$(pwd)"
else
	rm -rf /tmp/dotfiles
	git clone --depth 1 https://github.com/donnybeelo/dotfiles.git /tmp/dotfiles
	DOTFILES_DIR="/tmp/dotfiles"
fi

for file in "$DOTFILES_DIR"/*; do
	filename=$(basename "$file")
	if [[ ${filesToIgnore[@]} =~ $filename ]] || [[ ! -f "$file" ]]; then
		continue
	fi
	if [[ "$DOTFILES_DIR" = "/tmp/dotfiles" ]]; then
		cp "/tmp/dotfiles/$filename" "$HOME/.$filename"
	else
		ln -sf "$DOTFILES_DIR/$filename" "$HOME/.$filename"
	fi
done

mkdir -p "$HOME/.config" "$HOME/.claude"

if [[ "$DOTFILES_DIR" = "/tmp/dotfiles" ]]; then
	cp -r /tmp/dotfiles/config/* $HOME/.config
	cp /tmp/dotfiles/bashrc/bashrc_mold $HOME/.custom_bashrc
	cp /tmp/dotfiles/claude/CLAUDE.md $HOME/.claude/CLAUDE.md
	case "$distro" in
		"arch") cp /tmp/dotfiles/bashrc/arch_bashrc $HOME/.extra_bashrc ;;
		"debian") cp /tmp/dotfiles/bashrc/ubuntu_bashrc $HOME/.extra_bashrc ;;
		"fedora") cp /tmp/dotfiles/bashrc/fedora_bashrc $HOME/.extra_bashrc ;;
		"macos") cp /tmp/dotfiles/bashrc/macos_bashrc $HOME/.extra_bashrc ;;
	esac
else
	ln -sf $DOTFILES_DIR/config/* $HOME/.config/
	ln -sf $DOTFILES_DIR/bashrc/bashrc_mold $HOME/.custom_bashrc
	ln -sf $DOTFILES_DIR/claude/CLAUDE.md $HOME/.claude/CLAUDE.md
	case "$distro" in
		"arch") ln -sf $DOTFILES_DIR/bashrc/arch_bashrc $HOME/.extra_bashrc ;;
		"debian") ln -sf $DOTFILES_DIR/bashrc/ubuntu_bashrc $HOME/.extra_bashrc ;;
		"fedora") ln -sf $DOTFILES_DIR/bashrc/fedora_bashrc $HOME/.extra_bashrc ;;
		"macos") ln -sf $DOTFILES_DIR/bashrc/macos_bashrc $HOME/.extra_bashrc ;;
	esac
fi

ln -sf $HOME/.claude/CLAUDE.md $HOME/.config/zed/AGENTS.md

# Add custom bashrc sourcing if not already present
if ! grep -q "source \$HOME/.custom_bashrc" "$HOME/.bashrc"; then
	echo -e "\n# donnybeelo's custom aliases & functions\nsource \$HOME/.custom_bashrc" >> "$HOME/.bashrc"
fi

[ ! -d "$HOME/.complete_alias" ] && git clone --depth 1 https://github.com/cykerway/complete-alias.git ~/.complete_alias

if ! command -v bun &> /dev/null; then
	echo "Bun not found, installing Bun..."
	curl -fsSL https://bun.com/install | SHELL=/bin/bash bash
fi

npx_path="$(command -v npx 2> /dev/null || true)"
if [[ -n "$npx_path" ]] && grep -qx 'exec bunx "\$@"' "$npx_path"; then
	:
else
	if [[ -z "$npx_path" ]]; then
		npx_path="${HOMEBREW_PREFIX:-/usr}/bin/npx"
	fi
	echo "Replacing npx with a bunx wrapper at $npx_path..."
	cat << 'EOF' | sudo tee "$npx_path" > /dev/null
#!/bin/bash
exec bunx "$@"
EOF
	sudo chmod +x "$npx_path"
fi

# Clean up if we cloned to tmp
if [[ "$DOTFILES_DIR" = "/tmp/dotfiles" ]]; then
	rm -rf /tmp/dotfiles
fi

if [ ! -d "$HOME/git" ]; then
	mkdir $HOME/git
fi

echo "Dotfiles installation complete!"
