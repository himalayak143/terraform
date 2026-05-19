#!/bin/bash
apt update
apt install wget unzip apache2 -y
systemctl start apache2
systemctl enable apache2
wget https://www.tooplate.com/download/2158_forge_reality
ls -l
cp -r 2158_forge_reality/* /var/www/html/
systemctl restart apache2