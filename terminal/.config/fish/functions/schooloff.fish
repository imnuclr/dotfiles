function schooloff
    sudo /usr/local/bin/schooloff $argv
    sudo rm -f /etc/ca-certificates/trust-source/anchors/school-ca.crt
    sudo update-ca-trust
    echo "School certificate REMOVED."
end
