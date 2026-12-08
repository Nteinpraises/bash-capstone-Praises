#!/bin/bash

#!/bin/bash
# repertoire - a phone and email directory in the terminal
# Data file format: id|name|phone|email

DATA_FILE="${REPERTOIRE_FILE:-$HOME/.repertoire.txt}"

# Print the help text
usage() {
    cat <<EOF
Usage: $0 COMMAND [ARGUMENTS]
  add NAME PHONE [EMAIL]   add a contact (quote names with spaces)
  list                     show all contacts sorted by name
  search WORD              find contacts (case-insensitive)
  delete ID                delete one contact
  help                     show this help
EOF
}

# Print an error on stderr and stop with status 1
die() {
    echo "Error: $*" >&2
    exit 1
}

# Make sure the data file exists and can be written
init_file() {
    touch "$DATA_FILE" 2>/dev/null || die "cannot use the data file '$DATA_FILE'"
}

main() {
    if (( $# < 1 )); then
        usage >&2
        exit 1
    fi
    local cmd="$1"
    shift
    init_file
    case "$cmd" in
        add)    cmd_add "$@" ;;
        list)   cmd_list ;;
        search) cmd_search "$@" ;;
        delete) cmd_delete "$@" ;;
        help|-h|--help) usage ;;
        *) echo "Error: unknown command '$cmd'" >&2; usage >&2; exit 1 ;;
    esac
}

main "$@"

# Phone: exactly 9 digits, starting with 6 or 2
valid_phone() {
    [[ "$1" =~ ^[62][0-9]{8}$ ]]
}

# Email: something@something.something, no spaces or | characters
valid_email() {
    [[ "$1" =~ ^[^@[:space:]|]+@[^@[:space:]|]+\.[^@[:space:]|]+$ ]]
}
