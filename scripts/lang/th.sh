# Thai strings for scripts/setup.sh. Keys must match scripts/lang/en.sh.
msg_text() {
  case "$1" in
    menu_hint)      printf '%s' '(กด ↑/↓ แล้ว Enter)' ;;
    env_missing)    printf '%s' 'ไม่พบไฟล์ .env — ให้คัดลอก .env.example เป็น .env แล้วกรอกค่าให้ครบ' ;;
    env_create)     printf '%s' 'ยังไม่มีไฟล์ .env จะสร้างเลยไหม?' ;;
    env_yes)        printf '%s' 'สร้างเลย' ;;
    env_no)         printf '%s' 'ยกเลิก' ;;
    env_aborted)    printf '%s' 'ยกเลิก — คัดลอก .env.example เป็น .env แล้วกรอกค่าเอง' ;;
    env_written)    printf '%s' 'เขียนไฟล์ .env เรียบร้อย' ;;
    q_host)         printf '%s' 'ชื่อโฮสต์ของ dashboard' ;;
    q_user)         printf '%s' 'ชื่อผู้ใช้ dashboard' ;;
    q_password)     printf '%s' 'รหัสผ่าน dashboard' ;;
    q_network)      printf '%s' 'ชื่อ docker network' ;;
    q_tz)           printf '%s' 'timezone' ;;
    q_retention)    printf '%s' 'เก็บ access log ไว้กี่วัน' ;;
    pw_empty)       printf '%s' '  รหัสผ่านว่างไม่ได้' ;;
    var_missing)    printf '%s' 'ยังไม่ได้กำหนด %s ในไฟล์ .env' ;;
    net_create)     printf '%s' "ยังไม่มี docker network '%s' — กำลังสร้างให้" ;;
    creds_updated)  printf '%s' 'อัปเดตรหัสผ่าน dashboard แล้ว' ;;
    no_certs)       printf '%s' 'ไม่พบใบรับรองใน certs/\nการรันต่อโดยไม่มีใบรับรองเหมาะกับกรณีที่ TLS ถูกจัดการที่ต้นทางอยู่แล้วเท่านั้น (เช่น Cloudflare proxy)' ;;
    cert_continue)  printf '%s' 'รันต่อโดยใช้ใบ self-signed ของ Traefik' ;;
    cert_stop)      printf '%s' 'หยุดก่อน (ยังไม่ได้วางใบรับรอง)' ;;
    no_certs_tty)   printf '%s' 'ไม่ได้รันบน terminal จึงไม่เดาให้ — วางไฟล์ <ชื่อ>.crt และ <ชื่อ>.key ใน certs/ ก่อน' ;;
    no_certs_stop)  printf '%s' 'ยกเลิก — วางไฟล์ <ชื่อ>.crt และ <ชื่อ>.key ใน certs/ แล้วรันใหม่' ;;
    tls_selfsigned) printf '%s' 'tls.yml: ไม่มีใบรับรอง — ใช้ใบ self-signed ของ Traefik' ;;
    cert_skipped)   printf '%s' 'ข้าม %s: ไม่มีไฟล์ %s คู่กัน' ;;
    cert_no_pair)   printf '%s' 'ไม่พบคู่ .crt/.key ที่ครบใน certs/' ;;
    tls_summary)    printf '%s' 'tls.yml: ใบรับรอง %s ใบ — %s (ค่าเริ่มต้น: %s)' ;;
    *)              printf '%s' "$1" ;;
  esac
}
