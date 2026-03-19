#!/bin/bash
apt-get update
apt-get install -y apache2

sed -i "s/Listen 80/Listen ${web_port}/" /etc/apache2/ports.conf

mkdir -p ${doc_root}

echo "<h1>Welcome to ${server_name} on port ${web_port}! Created by Kyrylo Polishchuk (Variant 16).</h1>" > ${doc_root}/index.html

chown -R www-data:www-data ${doc_root}
chmod -R 755 ${doc_root}

cat <<EOF > /etc/apache2/sites-available/${server_name}.conf
<VirtualHost *:${web_port}>
    ServerName ${server_name}
    DocumentRoot ${doc_root}
    ErrorLog $${APACHE_LOG_DIR}/error.log
    CustomLog $${APACHE_LOG_DIR}/access.log combined
</VirtualHost>
EOF

cat <<EOF >> /etc/apache2/apache2.conf
<Directory ${doc_root}>
    Options Indexes FollowSymLinks
    AllowOverride None
    Require all granted
</Directory>
EOF

a2ensite ${server_name}.conf
systemctl restart apache2
