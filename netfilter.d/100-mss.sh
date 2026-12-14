#!/bin/sh
[ "$table" = "mangle" ] || exit 0
iptables -t mangle -C PREROUTING -i br+ -p tcp --tcp-flags SYN,RST SYN -j TCPMSS --set-mss 1300 2>/dev/null || \
iptables -t mangle -I PREROUTING -i br+ -p tcp --tcp-flags SYN,RST SYN -j TCPMSS --set-mss 1300
