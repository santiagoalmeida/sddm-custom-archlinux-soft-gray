#!bin/bash

echo "Bienvenido al script de instalación de sddm-custom-arch-linux-soft-gray"

echo "Copiando archivos..."

sudo cp -r "$PWD" /usr/share/sddm/themes/

echo "Eliminando script..."
rm /usr/share/sddm/themes/ssdm-custom-arch-linux-soft-gray/install.sh

echo -e "[Theme]\nCurrent=sddm-custom-archlinux-soft-gray" | sudo tee /etc/sddm.conf.d/theme.conf

