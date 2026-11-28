function dns --description "Manage and switch active DNS servers"
    set -l connection Vodafone-CCF0

    switch "$argv[1]"
        case adguard
            nmcli connection modify "$connection" ipv4.dns "192.168.1.2"
            nmcli connection up "$connection" >/dev/null
            echo "Switched DNS to AdGuard (192.168.1.2)"

        case auto router
            nmcli connection modify "$connection" ipv4.dns "192.168.1.1"
            nmcli connection up "$connection" >/dev/null
            echo "Switched DNS to Router / Auto (192.168.1.1)"

        case status
            echo "--- Active DNS Servers ---"
            nmcli dev show wlan0 | string match -r "IP4\.DNS.*"

        case '*'
            echo "Usage: dns {adguard|auto|router|status}"
            return 1
    end
end
