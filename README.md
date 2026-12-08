# repertoire

A phone and email directory for the terminal, written in Bash. Add contacts,
list them sorted by name, search them, and delete them.

## add NAME PHONE [EMAIL]

Adds a contact. Put names with spaces in quotes. The email is optional.

```bash
./repertoire.sh add "Ntein Praises" 654099754 nteinpraiseh@gmail.com
```

```text
Added contact 1: Ntein Praises.
```

Rules: the phone has 9 digits and starts with 6 or 2, the email must look like
an email, and a phone number that is already saved is refused.

### list

Shows all contacts sorted by name, ignoring upper and lower case.

```bash
./repertoire.sh list
```

```text
ID   NAME                 PHONE      EMAIL
1    Ntein Praises        654099754  nteinpraiseh@gmail.com
2    Kevin                699111222  kevin@gmail.com
```

### search WORD

Finds contacts whose name, phone or email contains the word, ignoring case.

```bash
./repertoire.sh search Ntein
```

```text
ID   NAME                 PHONE      EMAIL
1    Ntein Praises        654099754  nteinpraiseh@gmail.com
```

### delete ID

Deletes the contact with this ID.

```bash
./repertoire.sh delete 2
```

```text
Deleted contact 2.
```

### help

Shows the list of commands.

```bash
./repertoire.sh help
```

## screenshots

![img1](<assets/img/Pasted image (2).png>)
![img2](<assets/img/Pasted image.png>)

## Errors

Every error prints a message on stderr and exits with status 1.

```bash
./repertoire.sh add Paul 12345
```

```text
Error: the phone must be 9 digits starting with 6 or 2, got '12345'
```

Damaged lines in the data file are skipped and never crash the program.

## Data format

One contact per line, with four fields separated by `|`:

```text
id|name|phone|email
```

Example (the email may be empty):

```text
1|Ama Ngu|677123456|ama@mail.com
2|Kevin|699111222|
```

## Author

Ntein Praises, Ai automation engineer
