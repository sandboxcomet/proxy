# Thai strings for scripts/setup.sh. Keys must match scripts/lang/en.sh.
msg_text() {
  case "$1" in
    menu_hint)      printf '%s' '(กด ↑/↓, j/k หรือเลขตัวเลือก แล้ว Enter)' ;;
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
    no_certs)       printf '%s' 'ไม่พบคู่ใบรับรองใน certs/\nสร้างไฟล์โดยวางใบรับรองและ private key หรือเลือกตัวเลือกอื่น' ;;
    cert_create)    printf '%s' 'สร้างไฟล์โดยวางใบรับรองและ private key' ;;
    cert_paste)     printf '%s' 'วางใบรับรอง PEM แล้วกด Enter หลังบรรทัด END CERTIFICATE หากจำเป็น:' ;;
    key_paste)      printf '%s' 'วาง private key แบบ PEM (ไม่แสดงค่าที่พิมพ์) แล้วกด Enter หลังบรรทัด END หากจำเป็น:' ;;
    cert_preserved) printf '%s' 'ใช้ไฟล์ %s ที่มีอยู่แล้ว' ;;
    cert_created)   printf '%s' 'สร้าง %s แล้ว' ;;
    cert_input_aborted) printf '%s' 'ข้อมูลสิ้นสุดก่อนบรรทัด END จึงไม่ได้เขียนไฟล์' ;;
    cert_input_empty) printf '%s' 'ไม่ได้กรอกข้อมูล จึงไม่ได้เขียนไฟล์' ;;
    cert_invalid)   printf '%s' 'PEM ของ %s ไม่ถูกต้อง จึงหยุดการติดตั้ง' ;;
    cert_mismatch)  printf '%s' 'ใบรับรองและ private key ของ %s ไม่ตรงกัน จึงหยุดการติดตั้ง' ;;
    cert_expired)   printf '%s' 'ใบรับรอง %s หมดอายุแล้ว จึงหยุดการติดตั้ง' ;;
    cert_valid)     printf '%s' 'ใบรับรอง %s: รูปแบบ PEM ถูกต้อง private key ตรงกัน และยังไม่หมดอายุ' ;;
    openssl_missing) printf '%s' 'ต้องติดตั้ง OpenSSL เพื่อตรวจใบรับรองก่อน แล้วจึงรันใหม่' ;;
    cert_write_failed) printf '%s' 'สร้าง %s ไม่สำเร็จ โดยจะไม่เขียนทับไฟล์เดิม' ;;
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
