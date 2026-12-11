#!/bin/sh
set -e

DIR="$(cd "$(dirname "$0")" && pwd)"
echo "=== Установка XKeen Control ==="

which python3 >/dev/null 2>&1 || (opkg update && opkg install python3-light)

mkdir -p /opt/etc/xray/configs /opt/bin /opt/etc/init.d /opt/etc/ndm/netfilter.d
cp "$DIR/bin/xserver" "$DIR/bin/xsub" "$DIR/bin/xui" "$DIR/bin/xupdate" /opt/bin/
chmod +x /opt/bin/xserver /opt/bin/xsub /opt/bin/xui /opt/bin/xupdate

cp "$DIR/init.d/S98xui" /opt/etc/init.d/
chmod +x /opt/etc/init.d/S98xui

if [ -f "$DIR/netfilter.d/100-mss.sh" ]; then
  cp -f "$DIR/netfilter.d/100-mss.sh" /opt/etc/ndm/netfilter.d/100-mss.sh
  chmod 755 /opt/etc/ndm/netfilter.d/100-mss.sh
  table=mangle /opt/etc/ndm/netfilter.d/100-mss.sh || true
fi

cp "$DIR/configs/"*.json /opt/etc/xray/configs/

[ ! -f /opt/etc/xray/subs.txt ] && cp "$DIR/subs.example.txt" /opt/etc/xray/subs.txt
[ ! -f /opt/etc/xray/04_outbounds_static.json ] && cp "$DIR/04_outbounds_static.example.json" /opt/etc/xray/04_outbounds_static.json

# Автоматически включаем лимит памяти для роутеров с 256 МБ ОЗУ (Keenetic Viva)
MEM_TOTAL=$(awk '/MemTotal:/ {print $2}' /proc/meminfo)
if [ "$MEM_TOTAL" -lt 300000 ]; then
  echo "Обнаружено <= 256 МБ ОЗУ: включаем GOMEMLIMIT=45MiB"
  for INIT_F in /opt/etc/init.d/S99xkeen /opt/sbin/xkeen; do
    if [ -f "$INIT_F" ] && ! grep -q "GOMEMLIMIT" "$INIT_F"; then
      sed -i '2i export GOGC=30\nexport GOMEMLIMIT=45MiB' "$INIT_F"
    fi
  done
fi

/opt/etc/init.d/S98xui restart
echo "Готово! Веб-панель доступна на порту 8765."
echo "Откройте панель в браузере -> вкладка 'Подписки (xsub)', вставьте ссылки и нажмите 'Сохранить и обновить'."
