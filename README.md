# comicbook_source

Browses, searches and downloads comic book files, such as .cbz, from sources: websites, servers, or folders.

A source answers `browse`, `search` and `download`, and `ComicBookSource::FolderSource`, a folder as a source, is built in. Every other source is its own gem that depends only on this one. See [Getting Comic Book Files from Sources](doc/comic-book-sources.md).

It's the file-fetching twin of the [comicinfo](https://github.com/veganstraightedge/comicinfo) gem's metadata sources, and the Ruby counterpart of [ComicBookSource.swift](https://github.com/veganstraightedge/ComicBookSource.swift).

## Installation

```ruby
gem 'comicbook_source'
```

## Usage

```ruby
require 'comicbook_source'

source = ComicBookSource::FolderSource.new root: '/Volumes/Shop/Comics'

top   = source.browse                 # first page of the top level
saga  = source.browse top.groups[0]   # into a group
found = source.search 'saga 1'
file  = source.download found.items[0], to: inbox do |progress|
  puts progress.fraction_completed
end
```

- `browse(group = nil, cursor: nil)` lists a group's `groups`, then its `items`, a page at a time. While a listing's `next_cursor` isn't `nil`, hand it back as `cursor:` for the next page.
- An item has a stable `id`, a `title`, and what else the source knows: `cover_url`, `file_size`, `format`, `number`, `publisher`, `series` and `year`.
- `credentials` has a `kind`, `:api_key`, `:not_required`, `:token` or `:username_and_password`, and the `fields` to draw a settings form from.
- `download(item, to:)` writes the file into a folder and returns its path, yielding progress to a block. It never replaces a file.
- Failures raise a `ComicBookSource::Error`: `DestinationExistsError`, `GroupNotFoundError`, `InvalidCursorError`, `ItemNotFoundError` or `UnauthorizedError`.

### FolderSource

A folder of comic book files, such as one on a mounted drive or a file server:

- Its groups are its subfolders, and its items are its comic book files (`FolderSource::FORMATS`: cb7, cba, cbr, cbt, cbz, epub and pdf), each in natural order, so "Saga 2" comes before "Saga 10", with its path in the folder as its ID, such as "Image/Saga/Saga 1.cbz". Hidden files and other files are left out.
- An item has its title (its file name without the extension), file size and format.
- `search` finds subfolders, then files, anywhere in the folder, whose names have every word of the query in them, ignoring case and accents.
- `download` copies the file, a chunk at a time, yielding progress after each.
- `page_size:` is how many groups and items a listing has at most, 100 unless given.

## Development

```sh
script/bootstrap # install dependencies
script/test      # RSpec, then RuboCop
script/console   # an IRB session with the gem loaded
```

The specs browse, search and download from a real folder of comic book files in `spec/fixtures/Library/`, with no network.

## License

[MIT](LICENSE.md)
