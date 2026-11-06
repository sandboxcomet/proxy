#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "$0")" && pwd)"
cd "$script_dir/.." # everything below works from the repository root

# Menu: ↑/↓, j/k, or a number moves the highlight; Enter picks the highlighted option and
# leaves the zero-based index in CHOICE. Only ever called when stdin is a terminal.
choose() { # choose <default-index> <option>...
  local sel="$1"; shift
  local -a opts=("$@")
  local n=${#opts[@]} i key rest
  printf '\033[?25l' # hide the cursor while the menu redraws itself in place
  while :; do
    for ((i = 0; i < n; i++)); do
      if [ "$i" -eq "$sel" ]; then
        printf '\033[K\033[36m ❯ %s\033[0m\n' "${opts[i]}"
      else
        printf '\033[K   %s\n' "${opts[i]}"
      fi
    done
    IFS= read -rsn1 key
    case "$key" in
      $'\x1b')
        # Integer timeout only: bash 3.2 (the macOS default) rejects fractional ones.
        read -rsn2 -t 1 rest || true
        case "$rest" in
          '[A'|'OA') sel=$(((sel - 1 + n) % n)) ;;
          '[B'|'OB') sel=$(((sel + 1) % n)) ;;
        esac
        ;;
      k|K) sel=$(((sel - 1 + n) % n)) ;;
      j|J) sel=$(((sel + 1) % n)) ;;
      [1-9]) if [ "$key" -le "$n" ]; then sel=$((key - 1)); fi ;;
      '') break ;; # Enter
    esac
    printf '\033[%dA' "$n" # back to the top of the list and redraw
  done
  printf '\033[?25h'
  CHOICE="$sel"
}

# The language is remembered in .env so it is only chosen once per machine. Every string
# the script prints comes from scripts/lang/<language>.sh through msg().
if [ -f .env ]; then
  set -a
  . ./.env
  set +a
fi

if [ -z "${LANGUAGE:-}" ]; then
  if [ -t 0 ]; then
    echo "Select language / เลือกภาษา (↑/↓, j/k, 1/2 + Enter):"
    choose 0 "English" "ไทย"
    case "$CHOICE" in
      1) LANGUAGE=th ;;
      *) LANGUAGE=en ;;
    esac
  else
    LANGUAGE=en # non-interactive runs (CI) get a language nobody has to guess at
  fi
  [ -f .env ] && printf 'LANGUAGE="%s"\n' "$LANGUAGE" >> .env
fi

lang_file="$script_dir/lang/${LANGUAGE}.sh"
if [ ! -f "$lang_file" ]; then
  echo "Unknown LANGUAGE '$LANGUAGE' — falling back to English." >&2
  LANGUAGE=en
  lang_file="$script_dir/lang/en.sh"
fi
# shellcheck source=scripts/lang/en.sh
. "$lang_file"

msg() { # msg <key> [printf args...]
  local key="$1"; shift
  local fmt
  fmt="$(msg_text "$key")"
  # shellcheck disable=SC2059
  printf "$fmt\n" "$@"
}

confirm() { # confirm <question-key> <default-index> <option-key> <option-key>
  msg "$1"
  printf '\033[2m%s\033[0m\n' "$(msg_text menu_hint)"
  choose "$2" "$(msg_text "$3")" "$(msg_text "$4")"
}

if [ ! -f .env ]; then
  if [ ! -t 0 ]; then
    msg env_missing >&2
    exit 1
  fi

  confirm env_create 0 env_yes env_no
  [ "$CHOICE" -eq 0 ] || { msg env_aborted >&2; exit 1; }

  # Values are written double-quoted with \ " $ ` escaped. This is the only form both
  # parsers agree on: Compose's .env reader chokes on the shell's '\'' escaping, and an
  # unquoted value would lose spaces and expand `$` when sourced back.
  write_var() { # write_var <variable> <value>
    printf '%s="%s"\n' "$1" "$(printf '%s' "$2" | sed -e 's/[\\"$`]/\\&/g')" >> .env
  }
  ask() { # ask <variable> <message-key> <default>
    local value
    read -r -p "$(msg "$2") [$3]: " value
    write_var "$1" "${value:-$3}"
  }
  ask_secret() { # ask_secret <variable> <message-key>
    local value=""
    while [ -z "$value" ]; do
      read -r -s -p "$(msg "$2"): " value; echo
      [ -n "$value" ] || msg pw_empty
    done
    write_var "$1" "$value"
  }

  : > .env
  chmod 600 .env
  write_var  LANGUAGE           "$LANGUAGE"
  ask        DASHBOARD_HOST     q_host      "traefik.example.com"
  ask        DASHBOARD_USER     q_user      "admin"
  ask_secret DASHBOARD_PASSWORD q_password
  ask        NETWORK_NAME       q_network   "traefik"
  ask        TZ                 q_tz        "Asia/Bangkok"
  ask        LOG_RETENTION_DAYS q_retention "30"
  msg env_written

  set -a
  . ./.env
  set +a
fi

for var in NETWORK_NAME DASHBOARD_HOST DASHBOARD_USER DASHBOARD_PASSWORD; do
  if [ -z "${!var:-}" ]; then
    msg var_missing "$var" >&2
    exit 1
  fi
done

# The network is declared external, so Compose will not create it on its own.
if ! docker network inspect "$NETWORK_NAME" >/dev/null 2>&1; then
  msg net_create "$NETWORK_NAME"
  docker network create "$NETWORK_NAME"
fi

# Traefik only accepts hashed passwords, so hash it here and pass the result through the
# environment. It must not be written into .env: Compose expands the `$` in a bcrypt hash
# read from that file and would silently truncate it.
#
# The hash is cached, because bcrypt salts randomly: hashing on every run would produce a
# new label every time and make Compose recreate Traefik on each deploy — a restart nobody
# asked for when all that changed was a certificate.
htpasswd() { docker run --rm -v "$PWD:/w" -w /w httpd:alpine htpasswd "$@"; }
auth_file=.dashboard-auth

reuse=false
if [ -f "$auth_file" ] && [ "$(cut -d: -f1 "$auth_file")" = "$DASHBOARD_USER" ]; then
  if htpasswd -vb "$auth_file" "$DASHBOARD_USER" "$DASHBOARD_PASSWORD" >/dev/null 2>&1; then
    reuse=true
  fi
fi
if [ "$reuse" = false ]; then
  htpasswd -nbB "$DASHBOARD_USER" "$DASHBOARD_PASSWORD" | tr -d '\r\n' > "$auth_file"
  chmod 600 "$auth_file"
  msg creds_updated
fi
DASHBOARD_AUTH="$(cat "$auth_file")"
export DASHBOARD_AUTH

mkdir -p logs/access certs

# tls.yml is generated from whatever is in certs/, so adding a certificate on a server is
# just dropping the pair in there and re-running this script. The file is gitignored: it
# describes the machine it runs on, not the repository.
shopt -s nullglob
certs=(certs/*.crt)
shopt -u nullglob

pairs=()
for crt in "${certs[@]}"; do
  key="${crt%.crt}.key"
  if [ ! -f "$key" ]; then
    msg cert_skipped "$(basename "$crt")" "$(basename "$key")" >&2
    continue
  fi
  pairs+=("$(basename "${crt%.crt}")")
done

if [ ${#pairs[@]} -eq 0 ]; then
  if [ ! -t 0 ]; then
    msg no_certs_tty >&2
    exit 1
  fi
  msg no_certs
  printf '\033[2m%s\033[0m\n' "$(msg_text menu_hint)"
  choose 2 "$(msg_text cert_create)" "$(msg_text cert_continue)" "$(msg_text cert_stop)"
  case "$CHOICE" in
    0)
      command -v openssl >/dev/null 2>&1 || { msg openssl_missing >&2; exit 1; }
      # Finish each paste at its PEM end marker. Certificate chains can be installed
      # separately as a .crt file when a provider requires intermediate certificates.
      # Do not overwrite even a partial existing pair or follow a pre-existing symlink.
      for kind in crt key; do
        target="certs/cert.$kind"
        if [ -e "$target" ] || [ -L "$target" ]; then
          msg cert_preserved "$target"
          continue
        fi
        if [ "$kind" = crt ]; then
          msg cert_paste
        else
          tty_state="$(stty -g)"
          stty -echo
          trap 'stty "$tty_state" 2>/dev/null || true' EXIT
          trap 'exit 130' INT
          trap 'exit 143' TERM
          msg key_paste
        fi
        value=""
        while :; do
          IFS= read -r line || { msg cert_input_aborted >&2; exit 1; }
          line="${line%$'\r'}"
          value="${value}${line}"$'\n'
          if [ "$kind" = crt ] && [ "$line" = '-----END CERTIFICATE-----' ]; then break; fi
          if [ "$kind" = key ]; then
            case "$line" in
              '-----END PRIVATE KEY-----'|'-----END RSA PRIVATE KEY-----'|'-----END EC PRIVATE KEY-----'|'-----END ENCRYPTED PRIVATE KEY-----') break ;;
            esac
          fi
        done
        if [ "$kind" = key ]; then
          stty "$tty_state"
          trap - EXIT INT TERM
          printf '\n'
        fi
        if [ -z "$value" ]; then msg cert_input_empty >&2; exit 1; fi
        if [ "$kind" = crt ]; then
          printf '%s' "$value" | openssl x509 -noout >/dev/null 2>&1 || { msg cert_invalid "$target" >&2; exit 1; }
        else
          printf '%s' "$value" | openssl pkey -noout -passin pass: >/dev/null 2>&1 || { msg cert_invalid "$target" >&2; exit 1; }
        fi
        (umask 077; set -C; printf '%s' "$value" > "$target") || { msg cert_write_failed "$target" >&2; exit 1; }
        unset value line
        msg cert_created "$target"
      done
      [ -f certs/cert.crt ] && [ -f certs/cert.key ] || { msg cert_no_pair >&2; exit 1; }
      pairs=(cert)
      ;;
    1)
      {
        echo "# Generated by scripts/setup.sh — no certificates found in certs/."
        echo "# Traefik falls back to its built-in self-signed certificate."
        echo "tls: {}"
      } > tls.yml
      msg tls_selfsigned
      docker compose up -d --remove-orphans
      exit 0
      ;;
    *) msg no_certs_stop >&2; exit 1 ;;
  esac
fi

# Check every pair, including files copied in before this run. These checks do not
# establish the certificate's trust chain or whether it covers every routed hostname.
command -v openssl >/dev/null 2>&1 || { msg openssl_missing >&2; exit 1; }
for name in "${pairs[@]}"; do
  crt="certs/$name.crt"
  key="certs/$name.key"
  cert_public="$(openssl x509 -in "$crt" -pubkey -noout 2>/dev/null)" || { msg cert_invalid "$crt" >&2; exit 1; }
  key_public="$(openssl pkey -in "$key" -pubout -passin pass: 2>/dev/null)" || { msg cert_invalid "$key" >&2; exit 1; }
  [ "$cert_public" = "$key_public" ] || { msg cert_mismatch "$name" >&2; exit 1; }
  openssl x509 -in "$crt" -checkend 0 -noout >/dev/null 2>&1 || { msg cert_expired "$crt" >&2; exit 1; }
  msg cert_valid "$name"
done

# Traefik serves the default certificate to clients whose SNI matches nothing else.
default="${pairs[0]}"
for name in "${pairs[@]}"; do
  if [ "$name" = "cert" ]; then default="cert"; fi
done

{
  echo "# Generated by scripts/setup.sh from the contents of certs/ — do not edit by hand."
  echo "tls:"
  echo "  stores:"
  echo "    default:"
  echo "      defaultCertificate:"
  echo "        certFile: /etc/ssl/traefik/${default}.crt"
  echo "        keyFile: /etc/ssl/traefik/${default}.key"
  echo "  certificates:"
  for name in "${pairs[@]}"; do
    echo "    - certFile: /etc/ssl/traefik/${name}.crt"
    echo "      keyFile: /etc/ssl/traefik/${name}.key"
  done
} > tls.yml

msg tls_summary "${#pairs[@]}" "${pairs[*]}" "$default"

docker compose up -d --remove-orphans
