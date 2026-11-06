# English strings for scripts/setup.sh. Each key returns a printf format string, so %s
# placeholders and \n line breaks are expanded by msg() in setup.sh.
msg_text() {
  case "$1" in
    menu_hint)      printf '%s' '(use ↑/↓, j/k, or an option number, then Enter)' ;;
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
    no_certs)       printf '%s' 'No complete certificate pair found in certs/.\nCreate the files by pasting your certificate and private key, or choose another option.' ;;
    cert_create)    printf '%s' 'Create certificate files by pasting their contents' ;;
    cert_paste)     printf '%s' 'Paste the PEM certificate. Press Enter after the END CERTIFICATE line if needed:' ;;
    key_paste)      printf '%s' 'Paste the PEM private key (input is hidden). Press Enter after its END line if needed:' ;;
    cert_preserved) printf '%s' 'Keeping existing %s.' ;;
    cert_created)   printf '%s' 'Created %s.' ;;
    cert_input_aborted) printf '%s' 'Input ended before the PEM end line; file was not written.' ;;
    cert_input_empty) printf '%s' 'Input is empty; file was not written.' ;;
    cert_invalid)   printf '%s' 'Invalid PEM for %s; deployment stopped.' ;;
    cert_mismatch)  printf '%s' 'Certificate and private key for %s do not match; deployment stopped.' ;;
    cert_expired)   printf '%s' 'Certificate %s has expired; deployment stopped.' ;;
    cert_valid)     printf '%s' 'Certificate %s: valid PEM, matching private key, not expired.' ;;
    openssl_missing) printf '%s' 'OpenSSL is required to validate certificates; install it and retry.' ;;
    cert_write_failed) printf '%s' 'Could not create %s; existing files are not overwritten.' ;;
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
