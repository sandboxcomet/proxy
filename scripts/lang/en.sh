# English strings for scripts/setup.sh. Each key returns a printf format string, so %s
# placeholders and \n line breaks are expanded by msg() in setup.sh.
msg_text() {
  case "$1" in
    menu_hint)      printf '%s' '(use ↑/↓ and Enter)' ;;
    env_missing)    printf '%s' 'Missing .env — copy .env.example to .env and fill it in.' ;;
    env_create)     printf '%s' 'No .env found. Create one now?' ;;
    env_yes)        printf '%s' 'Create it' ;;
    env_no)         printf '%s' 'Abort' ;;
    env_aborted)    printf '%s' 'Aborted — copy .env.example to .env and fill it in.' ;;
    env_written)    printf '%s' 'Wrote .env' ;;
    q_host)         printf '%s' 'Dashboard hostname' ;;
    q_user)         printf '%s' 'Dashboard username' ;;
    q_password)     printf '%s' 'Dashboard password' ;;
    q_network)      printf '%s' 'Docker network' ;;
    q_tz)           printf '%s' 'Timezone' ;;
    q_retention)    printf '%s' 'Days to keep access logs' ;;
    pw_empty)       printf '%s' '  Password cannot be empty.' ;;
    var_missing)    printf '%s' '%s is not set in .env' ;;
    net_create)     printf '%s' "Docker network '%s' does not exist — creating it." ;;
    creds_updated)  printf '%s' 'Dashboard credentials updated.' ;;
    no_certs)       printf '%s' 'No certificates found in certs/.\nRunning without them only makes sense when TLS is terminated upstream (e.g. a Cloudflare proxy).' ;;
    cert_continue)  printf '%s' "Continue with Traefik's self-signed certificate" ;;
    cert_stop)      printf '%s' 'Stop (certificates not copied in yet)' ;;
    no_certs_tty)   printf '%s' 'Not a terminal — refusing to guess. Add <name>.crt and <name>.key to certs/.' ;;
    no_certs_stop)  printf '%s' 'Aborted — add <name>.crt and <name>.key to certs/ and run again.' ;;
    tls_selfsigned) printf '%s' "tls.yml: no certificates — using Traefik's self-signed certificate." ;;
    cert_skipped)   printf '%s' 'Skipping %s: no matching %s.' ;;
    cert_no_pair)   printf '%s' 'No complete .crt/.key pair found in certs/.' ;;
    tls_summary)    printf '%s' 'tls.yml: %s certificate(s) — %s (default: %s)' ;;
    *)              printf '%s' "$1" ;;
  esac
}
