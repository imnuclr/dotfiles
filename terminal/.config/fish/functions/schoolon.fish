function schoolon
    sudo /usr/local/bin/schoolon $argv
    sudo cp ~/.config/school-ca.crt /etc/ca-certificates/trust-source/anchors/
    sudo update-ca-trust
    echo "School certificate enabled."
end
