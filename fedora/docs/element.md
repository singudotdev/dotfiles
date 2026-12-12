[← Docs](./README.md) · [README](../README.md)

# Element: encryption with KWallet

**Symptom:** on start, Element warns that it cannot use the system keyring for encryption, and closes unless you accept to go on without it. Its log says `Error contacting kwalletd6`.

**Cause:** Element keeps the key of its local database in KWallet, but the Flathub sandbox has no permission to talk to it.

**Fix:** grant that permission to Element, which `init.sh` does:

```sh
flatpak override --user --talk-name=org.kde.kwalletd6 im.riot.Riot
```

Start Element again. Run from a terminal (`flatpak run im.riot.Riot`), it prints `Using storage mode 'encrypted' with backend 'kwallet6'`.

To undo it: `flatpak override --user --reset im.riot.Riot`.
