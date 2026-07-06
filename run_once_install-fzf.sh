#!/bin/bash
echo "Provisioning FZF (Fuzzy Finder)..."

# 1. Clone the repository to a hidden local directory
if [ ! -d "$HOME/.fzf" ]; then
    git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
    
    # 2. Run the install script
    # --all: Enables key-bindings and fuzzy completion without asking for confirmation
    ~/.fzf/install
else
    echo "FZF already exists at ~/.fzf. Pulling latest updates..."
    cd ~/.fzf && git pull && ./install
fi

# Note: The install script automatically appends the source commands to .bashrc/.zshrc
