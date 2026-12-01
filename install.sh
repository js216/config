ln -i bashrc        ~/.bashrc
ln -i conkyrc       ~/.conkyrc
ln -i dcinit        ~/.dcinit
ln -i gdbinit       ~/.gdbinit
ln -i hexerrc       ~/.hexerrc
ln -i scrc          ~/.scrc
ln -i tmux.conf     ~/.tmux.conf
ln -i vimrc         ~/.vimrc
ln -i Xdefaults     ~/.Xdefaults
ln -i xinitrc       ~/.xinitrc
ln -i muttrc        ~/.muttrc
ln -i mailcap       ~/.mailcap
ln -i gitconfig     ~/.gitconfig

cp -ri mc ~/.config
cp -ri ncmpcpp ~/.ncmpcpp
cp -ri vim ~/.vim
mkdir -p ~/.vim/undo ~/.vimtmp

mkdir -p ~/.local/share/mime/packages
ln -i local-mp.xml  ~/.local/share/mime/packages

mkdir -p  ~/.config/zathura
ln -i zathurarc     ~/.config/zathura/zathurarc

mkdir -p  ~/.config/rofi
ln -i rofi.rasi     ~/.config/rofi/config.rasi

mkdir -p  ~/.config/pipewire/pipewire.conf.d ~/.config/pipewire/pipewire-pulse.conf.d
ln -i pipewire-rt.conf ~/.config/pipewire/pipewire.conf.d/rt.conf
ln -i pipewire-rt.conf ~/.config/pipewire/pipewire-pulse.conf.d/rt.conf
