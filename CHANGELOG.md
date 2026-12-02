# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- The gem's scaffolding: `ComicBookSource`, scripts, RSpec and RuboCop
- `ComicBookSource::Item`: one comic book file a source has: its stable `id`, `title`, and what else the source knows: `cover_url`, `file_size`, `format`, such as "cbz", `number`, `publisher`, `series` and `year`
- `ComicBookSource::Group`: a place in a source to browse into, such as a folder or a series, with a stable `id` and a `title`
- `ComicBookSource::Listing`: one page of groups and items, and the `next_cursor` where the next page starts, `nil` on the last page
- `ComicBookSource::Credentials`: what a source needs typed in before it can be used, its `kind`: `:api_key`, `:not_required`, `:token` or `:username_and_password`, with the `fields` to draw a settings form from
- `ComicBookSource::CredentialField`: one field of that form: its `id`, such as "api_key", its `label`, and whether it's `secret?`
- `ComicBookSource::DownloadProgress`: how far along a download is: `bytes_written`, `total_bytes` when known, and `fraction_completed`
- `ComicBookSource::Error` and its subclasses `DestinationExistsError`, `GroupNotFoundError`, `InvalidCursorError`, `ItemNotFoundError` and `UnauthorizedError`, each with a sentence saying what went wrong
- `ComicBookSource::FolderSource`: a folder of comic book files as a source, such as one on a mounted drive. It's named for its folder unless given a `name:`, its `home_url` is the folder's file URL, and it needs no credentials
- `ComicBookSource::FolderSource#browse`: a folder's subfolders as groups, then its comic book files (`FolderSource::FORMATS`: cb7, cba, cbr, cbt, cbz, epub and pdf) as items, each in natural order, so "Saga 2" comes before "Saga 10", with their path in the folder as their ID, such as "Image/Saga/Saga 1.cbz". An item has its title, file size and format. Hidden files and other files are left out
- `ComicBookSource::FolderSource.new(page_size:)` and `#browse(cursor:)`: a listing has at most `page_size` groups and items, together, 100 unless given. Its cursors count what came before, such as "100". A cursor past the end is an empty last page
- `ComicBookSource::FolderSource#search`: the subfolders, then the comic book files, anywhere in the folder, whose names have every word of the query in them, ignoring case and accents, each in natural order of their paths. A file's name is searched without its extension. A blank query finds nothing
- `ComicBookSource::FolderSource#download(item, to:)`: copies an item's file into a folder, making the folder when it isn't there, under the same name, a chunk at a time (`chunk_size:`, 1 MiB unless given), and returns the copy's path. It yields a `DownloadProgress` before the first chunk and after each one. It never replaces a file, and when the block raises it stops and removes the partial file
- Getting Comic Book Files from Sources (`doc/comic-book-sources.md`): how to browse, page, search and download, draw a credentials form, and write a source
