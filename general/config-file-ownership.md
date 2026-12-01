# Config file ownership

One claim file per repo says who is responsible for which config files and which keys. One shared role catalog says what a conventional filename means and which Explorer glyph it should use. Neither file copies a schema or a key-lifecycle table.

Skill: `config-file-ownership`.

## Four books, no copies

| Book | Question it answers | Where it lives |
| --- | --- | --- |
| File ownership | Who is responsible for this file, or for these keys inside a shared file? | `<repo>/.devcentr/file-ownership.sdl` |
| File roles | What does this conventional name or extension mean, and which glyph should Explorer show? | `dev-centr/agent-rules/catalogs/file-roles.sdl` |
| UniConfig vocabulary | How do you edit this settings file (glob, format, schema)? | That app's `uniconfig/catalog.sdl` |
| config-lifecycle | Is this key active, deprecated, or expired? | That tool's key index |

Switchyard (`dev-centr/switchyard`) is the only applier for Windows associations and Explorer icons. It reads the first two files. It stores pointers, not a second copy of the names. `lock-icons` does not apply this yet.

Do not start another catalog. Do not write the Windows registry from an app or an agent.

## Create and change

Update the claim in the **same change** as the config edit. That includes a later edit, not only the first time the file appears.

After the change, the claim is true:

- New file, or new keys this app writes: add them.
- Renamed path, removed file, or keys this app no longer writes: update or remove that claim.
- The file already existed and was never claimed: add the claim now. A file that looks like noise (`AI-LOCAL-LIBRARY-DOCS.local.json5` is the usual example) stays unmarked until the next edit unless you claim it.
- The claim already names the same owner, paths, keys, and a role sentence that is still true: leave it. Do not add a second block.

Editing the body of a convention file (`README`, `LICENSE`, `CONTRIBUTING`, `AGENTS.md`, and the other names in `file-roles.sdl`) does not create an ownership claim. Add a role only when you introduce a filename pattern the catalog does not already list.

These are not project claims: `harness.md`, `machine.md`, `plan-stack.kdl`, the UniConfig catalog index, and the Switchyard pointer index.

## Claim shape

Committed at the repo root: `.devcentr/file-ownership.sdl`.

```sdl
catalog "file-ownership" version "1" {
  owner "dev-centr/outdated-code-protocol" {
    repository "https://github.com/dev-centr/agent-rules"
    glyph agents
    file "AI-LOCAL-LIBRARY-DOCS.example.json5" {
      scope sole
      role "Committed template for local library-doc pins."
    }
    file "AI-LOCAL-LIBRARY-DOCS.local.json5" {
      scope sole
      role "Gitignored local pins for library docs when Context7 is down."
    }
  }

  owner "com.example.app" {
    repository "https://github.com/example/app"
    icon "assets/icons/app.ico"
    file "devcentr.project.json5" {
      scope keys
      keys "typography"
      role "Font pins this app writes. Other keys belong to other owners."
      uniconfig-profile "com.example.app/project"
    }
  }
}
```

| Field | Use |
| --- | --- |
| `owner` | App, tool, or skill id. One block per responsible party. |
| `repository` | Where that owner is published. |
| `glyph` / `icon` | Default Explorer mark for this owner's sole-owned files. `icon` is a repo-relative image. `glyph` is an id from `file-roles.sdl`. A `file` block may override either. |
| `file` | Repo-relative path or basename glob. |
| `scope sole` | This owner is the only writer of that file. |
| `scope keys` | This owner writes only the named keys. `keys` is required. Other keys stay unclaimed or belong to other `owner` blocks. |
| `role` | One sentence a person can read to see why the file exists. |
| `uniconfig-profile` | Optional profile id in that app's UniConfig catalog. Do not paste the schema. |
| `lifecycle-index` | Optional path to that tool's config-lifecycle index. Do not paste key statuses. |

`scope sole` and a list of `keys` together is an error. Shared responsibility is `scope keys` only.

## Roles

`catalogs/file-roles.sdl` is the shared list of convention names and language associations: `README` (home glyph), `LICENSE`, `CONTRIBUTING` and `contributing.*`, `AGENTS.md`, C and C++ headers, `dub.json`, and the other rows in that file.

A role is not an owner. `dub.json` is associated with D developers. It is not a claim that DevCentr writes every `dub.json`.

When you add a pattern, reuse a `glyph` id already in the catalog. Add a glyph only when none of them fit. Do not put an app-specific filename (`AI-LOCAL-LIBRARY-DOCS.local.json5`) in the role catalog.

## Explorer icon order

Windows `DefaultIcon` is per extension. It paints every `.md` file the same, so it cannot mark `README.md`. The Explorer hook has to look at the filename.

1. A `scope sole` claim matches this path and sets `icon` or `glyph`: use the owning app's mark.
2. Otherwise a file role matches the basename, extension, or repo-relative path: use that role's glyph.
3. Otherwise leave the ordinary content-type icon.

A convention role does not lose to a generic extension. A sole-owned app file (`*.local.json5` that one skill writes) beats the generic JSON icon.

Switchyard is that handler. It stores the previous thumbnail handler per extension. `switchyard thumb settings` lists them. `switchyard thumb revert .md` puts one extension back. `switchyard thumb revert --all` restores every extension and leaves the handler registered. `switchyard thumb uninstall` restores every extension and removes the handler.
