#!/bin/bash

DATA_FILE="${REPERTOIRE_FILE:-$HOME/.repertoire.txt}"

usage() {
    cat <<EOF
Usage: $0 COMMAND [ARGUMENTS]
  add NAME PHONE [EMAIL]   add a contact (put names with spaces in quotes)
  list                     show all contacts sorted by name
  search WORD              find contacts 
  delete ID                delete one contact
  help                     show this help
EOF
}

die() {
    echo "Error: $*" >&2
    exit 1
}

init_file() {
    touch "$DATA_FILE" 2>/dev/null || die "cannot use the data file '$DATA_FILE'"
}

valid_phone() {
    [[ "$1" =~ ^[62][0-9]{8}$ ]]
}

valid_email() {
    [[ "$1" =~ ^[^@[:space:]|]+@[^@[:space:]|]+\.[^@[:space:]|]+$ ]]
}

valid_lines() {
    awk -F'|' '
        NF == 4 && $1 ~ /^[0-9]+$/ && $2 != "" && $3 ~ /^[62][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]$/ { print }
    ' "$DATA_FILE"
}

# Printing the contacts info
print_table() {
    printf "%-4s %-20s %-10s %s\n" "ID" "NAME" "PHONE" "EMAIL"
    awk -F'|' '{ printf "%-4d %-20s %-10s %s\n", $1, $2, $3, $4 }'
}

cmd_add() {
    (( $# >= 2 && $# <= 3 )) || die "usage: add NAME PHONE [EMAIL] (write names with spaces in quotes)"
    local name="$1" phone="$2" email="${3:-}" id

    [[ -n "${name// /}" ]] || die "the name cannot be empty"
[[ "$name" != *"|"* ]] || die "the name cannot contain the | character"
 valid_phone "$phone" || die "the phone must be 9 digits starting with 6 or 2, got '$phone'"
    if [[ -n "$email" ]]; then
        valid_email "$email" || die "this does not look like an email: '$email'"
    fi

    if valid_lines | awk -F'|' -v p="$phone" '$3 == p { found = 1 } END { exit !found }'; then
        die "the phone number $phone is already in the directory"
    fi

    id=$(awk -F'|' '$1 ~ /^[0-9]+$/ && $1 + 0 > max { max = $1 + 0 } END { print max + 1 }' "$DATA_FILE")

    echo "$id|$name|$phone|$email" >> "$DATA_FILE"
    echo "Added contact $id: $name."
}

# list

cmd_list() {
    local lines
    lines=$(valid_lines | sort -t'|' -k2,2f)
    if [[ -z "$lines" ]]; then
        echo "No contacts yet."
        return
    fi
    print_table <<< "$lines"
}

cmd_search() {
    (( $# == 1 )) || die "usage: search WORD"
    local word="${1,,}" rows
    [[ -n "$word" ]] || die "the search word cannot be empty"

      rows=$(valid_lines \
        | awk -F'|' -v w="$word" 'index(tolower($2 "|" $3 "|" $4), w) { print }' \
        | sort -t'|' -k2,2f)

    if [[ -z "$rows" ]]; then
        echo "No contact matches '$1'."
        return
    fi
    print_table <<< "$rows"
}

# the delete option

cmd_delete() {
    local id="${1:-}" tmp
    [[ "$id" =~ ^[0-9]+$ ]] || die "delete needs a numeric ID, usage: delete ID"
    id=$(( 10#$id ))    
    grep -q "^$id|" "$DATA_FILE" || die "no contact with ID $id"

    tmp=$(mktemp)
    grep -v "^$id|" "$DATA_FILE" > "$tmp"
    mv "$tmp" "$DATA_FILE"
    echo "Deleted contact $id."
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
