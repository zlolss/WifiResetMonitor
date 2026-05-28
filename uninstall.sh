#!/sbin/sh

MODDIR=${0%/*}

[ -f "${MODDIR}/config.sh" ] && . "${MODDIR}/config.sh"
load_config

CRON_DIR=/data/local/tmp/cron
rm -f "${CRON_DIR}/wifi_monitor" 2>/dev/null

if [ -d "${LOG_DIR}" ]; then
    rm -f "${LOG_DIR}/wifi_monitor.log" 2>/dev/null
    rm -f "${LOG_DIR}/wifi_monitor.log.1" 2>/dev/null
    rm -f "${LOG_DIR}/wifi_monitor.log.2" 2>/dev/null
    rm -f "${LOG_DIR}/wifi_monitor.log.3" 2>/dev/null
    rm -f "${LOG_DIR}/wifi_monitor.state" 2>/dev/null
    rm -f "${LOG_DIR}/wifi_monitor.conf" 2>/dev/null
    rmdir "${LOG_DIR}" 2>/dev/null
fi
