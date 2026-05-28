#!/sbin/sh

restart_wifi() {
    write_log "INFO" "开始WiFi重启"

    svc wifi disable 2>/dev/null
    if [ $? -ne 0 ]; then
        write_log "ERROR" "WiFi关闭失败"
        return 1
    fi
    write_log "INFO" "WiFi关闭成功"

    sleep "${WIFI_OFF_ON_DELAY}"

    svc wifi enable 2>/dev/null
    if [ $? -ne 0 ]; then
        write_log "ERROR" "WiFi开启失败"
        return 2
    fi
    write_log "INFO" "WiFi开启成功"

    return 0
}
