# OCamlFlat

The OCamlFlat library

## Setup (recommended)

From the repo root, create/use the local `opam` switch and install deps once:

```bash
cd ..
opam switch create . 4.14.1
eval "$(opam env)"
opam install --deps-only . -y
```

Then build:

```bash
cd OCamlFlat
eval "$(opam env)"
make
```