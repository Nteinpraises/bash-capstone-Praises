# repertoire: specification

## Problem

A phone and email directory in the terminal, with search, for [say who it's for].

## Commands

- `add NAME PHONE [EMAIL]`: add a contact
- `list`: show all contacts sorted by name
- `search WORD`: find contacts, ignoring case
- `delete ID`: delete a contact
- `help`: show the usage

## Data format

File: `~/.repertoire.txt` (or the path in `REPERTOIRE_FILE`)

```text
1|Ama Ngu|677123456|ama@mail.com
2|Kevin|699111222|
```

Fields: `id|name|phone|email`. The email may be empty.

## Rules and errors

- The phone has 9 digits and starts with 6 or 2.
- The email must look like an email (optional).
- A duplicate phone number is refused.
- The name cannot be empty or contain `|`.
- Every error prints a message on stderr and exits with status 1.
- Damaged lines in the file are ignored, never crash the program.

## Limits

- No editing of a contact (delete and add again).
- One phone number per contact.
