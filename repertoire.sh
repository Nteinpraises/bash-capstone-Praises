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

# Print only valid lines: 4 fields, numeric ID, name, valid phone
valid_lines() {
    awk -F'|' '
        NF == 4 && $1 ~ /^[0-9]+$/ && $2 != "" && $3 ~ /^[62][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]$/ { print }
    ' "$DATA_FILE"
}

# add NAME PHONE [EMAIL]: validate, refuse duplicates, then append one line
cmd_add() {
    (( $# >= 2 && $# <= 3 )) || die "usage: add NAME PHONE [EMAIL] (quote names with spaces)"
    local name="$1" phone="$2" email="${3:-}" id

    [[ -n "${name// /}" ]] || die "the name cannot be empty"
    [[ "$name" != *"|"* ]] || die "the name cannot contain the | character"
    valid_phone "$phone" || die "the phone must be 9 digits starting with 6 or 2, got '$phone'"
    if [[ -n "$email" ]]; then
        valid_email "$email" || die "this does not look like an email: '$email'"
    fi

    # Refuse a phone number that is already in the file
    if valid_lines | awk -F'|' -v p="$phone" '$3 == p { found = 1 } END { exit !found }'; then
        die "the phone number $phone is already in the directory"
    fi

    # Next ID = highest existing ID + 1, so IDs are never reused after a delete
    id=$(awk -F'|' '$1 ~ /^[0-9]+$/ && $1 + 0 > max { max = $1 + 0 } END { print max + 1 }' "$DATA_FILE")

    echo "$id|$name|$phone|$email" >> "$DATA_FILE"
    echo "Added contact $id: $name."
}

# Print only valid lines: 4 fields, numeric ID, name, valid phone
valid_lines() {
    awk -F'|' '
        NF == 4 && $1 ~ /^[0-9]+$/ && $2 != "" && $3 ~ /^[62][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]$/ { print }
    ' "$DATA_FILE"
}

# add NAME PHONE [EMAIL]: validate, refuse duplicates, then append one line
cmd_add() {
    (( $# >= 2 && $# <= 3 )) || die "usage: add NAME PHONE [EMAIL] (quote names with spaces)"
    local name="$1" phone="$2" email="${3:-}" id

    [[ -n "${name// /}" ]] || die "the name cannot be empty"
    [[ "$name" != *"|"* ]] || die "the name cannot contain the | character"
    valid_phone "$phone" || die "the phone must be 9 digits starting with 6 or 2, got '$phone'"
    if [[ -n "$email" ]]; then
        valid_email "$email" || die "this does not look like an email: '$email'"
    fi

    # Refuse a phone number that is already in the file
    if valid_lines | awk -F'|' -v p="$phone" '$3 == p { found = 1 } END { exit !found }'; then
        die "the phone number $phone is already in the directory"
    fi

    # Next ID = highest existing ID + 1, so IDs are never reused after a delete
    id=$(awk -F'|' '$1 ~ /^[0-9]+$/ && $1 + 0 > max { max = $1 + 0 } END { print max + 1 }' "$DATA_FILE")

    echo "$id|$name|$phone|$email" >> "$DATA_FILE"
    echo "Added contact $id: $name."
}

# search WORD: case-insensitive search in name, phone and email
cmd_search() {
    (( $# == 1 )) || die "usage: search WORD"
    local word="${1,,}" rows
    [[ -n "$word" ]] || die "the search word cannot be empty"

    # index() looks for plain text, so characters like . or * are not special
    rows=$(valid_lines \
        | awk -F'|' -v w="$word" 'index(tolower($2 "|" $3 "|" $4), w) { print }' \
        | sort -t'|' -k2,2f)

    if [[ -z "$rows" ]]; then
        echo "No contact matches '$1'."
        return
    fi
    print_table <<< "$rows"
}

# delete ID: remove one contact through a temporary file
cmd_delete() {
    local id="${1:-}" tmp
    [[ "$id" =~ ^[0-9]+$ ]] || die "delete needs a numeric ID, usage: delete ID"
    id=$(( 10#$id ))    # so that 007 and 7 mean the same thing
    grep -q "^$id|" "$DATA_FILE" || die "no contact with ID $id"

    tmp=$(mktemp)
    grep -v "^$id|" "$DATA_FILE" > "$tmp"
    mv "$tmp" "$DATA_FILE"
    echo "Deleted contact $id."
}
