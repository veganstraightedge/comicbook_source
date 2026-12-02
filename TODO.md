# TODO

## TODO

- Release 0.1.0 (version bump is already 0.1.0; date the CHANGELOG section).
- An OPDS source, once an OPDS gem is settled on, as its own gem: OPDS is the universal plugin.
- Fill in an item's series, number and year in `FolderSource` from its file name, once comicinfo has a filename parser, without this gem depending on comicinfo (such as a callable handed to `FolderSource`).
- A way for an app to check credentials before saving them, such as `validate_credentials`, if adapters need it.

## Decisions to review

- Files live in `lib/comic_book_source/`, required by `lib/comicbook_source.rb`, as the comicbook gem lays out `lib/comic_book/`.
- No runtime dependencies: only the standard library (`fileutils`, `uri`).
- No `Source` base class or module: a source is any object answering `name`, `home_url`, `credentials`, `browse`, `search` and `download`, documented in `doc/comic-book-sources.md`, as the comicinfo gem documents its metadata sources.
- Signatures: `browse(group = nil, cursor: nil)`, `search(query, cursor: nil)`, `download(item, to:) { |progress| }`. `browse` takes a `Group`, not a path string, mirroring how a metadata source's `issue(match)` takes a `Match`.
- Credentials: the source only describes what it needs. `Credentials.new(kind:)` with `:api_key`, `:not_required`, `:token` or `:username_and_password`; an unknown kind raises `ArgumentError`. There are no constants such as `Credentials::API_KEY`, to keep it a plain `Data`. The values go to each adapter's own initializer. Field IDs are snake_case ("api_key"), the same as in Swift.
- `CredentialField#secret?` where Swift has `isSecret`; `cover_url` and `home_url` are strings, and `download` returns a path string, where Swift has `URL`s.
- Errors are subclasses of `ComicBookSource::Error`, one per Swift `ComicBookSourceError` case, with the same messages.
- Downloads never replace a file: they raise `DestinationExistsError` rather than overwrite or pick a new name. The destination folder is made when it isn't there, and the copy is opened exclusively (`wbx`), so a file appearing meanwhile isn't overwritten either.
- Ruby has no task cancellation, so a download stops when its block raises (or breaks), removing the partial file: the counterpart of Swift's cancellation.
- `FolderSource`:
  - Items are files with the extensions cb7, cba, cbr, cbt, cbz, epub and pdf (`FolderSource::FORMATS`). Hidden files and folders (names starting with ".") are left out.
  - IDs are paths relative to the folder with "/" separators. IDs with empty, ".", ".." or hidden components are refused, so nothing outside the folder can be listed or copied. Symbolic links inside the folder are followed.
  - Order is a natural sort written here (numbers counted, case ignored, digits before letters), standing in for Swift's `localizedStandardCompare`. They agree on the fixtures but may differ on exotic names.
  - Search folds case and accents with NFKD normalization and dropping combining marks, standing in for Swift's `.caseInsensitive, .diacriticInsensitive`.
  - Items carry only title, file size and format; series, number, year and publisher are left `nil` rather than guessed from names.
  - `home_url` is the folder's `file://` URL, escaped, with a trailing slash.
