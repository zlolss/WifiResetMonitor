#!/sbin/sh

CHECK_INTERVAL=600
RESTART_COOLDOWN=300
WIFI_OFF_ON_DELAY=2
LOG_MAX_SIZE=1048576
LOG_MAX_ARCHIVE=3
LOG_DIR=/data/local/tmp/wifi_monitor
STATE_FILE=${LOG_DIR}/wifi_monitor.state
LOG_FILE=${LOG_DIR}/wifi_monitor.log
CONF_FILE=${LOG_DIR}/wifi_monitor.conf

load_config() {
    if [ -f "${CONF_FILE}" ]; then
        . "${CONF_FILE}"
    fi
}
