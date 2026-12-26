# Where the records store is kept

## The question

Asked of the record keeper of the lending library; for another system, its own name stands in place of the lending library's:

    Where is the records store of the lending library kept? We recommend a folder outside its repository. Name one, or it is kept under ~/.local/share/the-recs-files/stores/. Either way, the folder is the service's own: keep no file of yours in it.

## docs/records-store.name

Written only where the record keeper names no folder. It holds one line, the name of the records store's folder under `~/.local/share/the-recs-files/stores/`:

    lending-library-7k3m9x2q

- First a name by which a person knows the system's folder from another's: words of lowercase letters a to z and digits, a hyphen between two words.
- Then a hyphen, and eight characters drawn at random, each a lowercase letter a to z or a digit.
- Then one line end, and nothing after it.

Have a command draw the eight characters, as characters you think of yourself repeat from one system to another. From the root of the repository, with the system's own readable name in place of lending-library:

    mkdir -p docs
    printf 'lending-library-%s\n' "$(LC_ALL=C tr -dc 'a-z0-9' </dev/urandom | head -c 8)" >docs/records-store.name

The file is written once. Drawn again, the characters name another folder, and the service no longer finds the records it wrote.
