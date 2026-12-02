# Getting Comic Book Files from Sources

A comic book source is how comic book files, such as .cbz, are browsed, searched and downloaded from somewhere else: a website, a server, or a folder on a mounted drive. This gem defines what one looks like, with `ComicBookSource::FolderSource` built in, and each other place gets its own gem that provides a source, depending only on this one.

It's the file-fetching twin of the [comicinfo](https://github.com/veganstraightedge/comicinfo) gem's metadata sources, which look up a comic's details.

## Browsing

```ruby
require 'comicbook_source'

source = ComicBookSource::FolderSource.new root: '/Volumes/Shop/Comics'

top   = source.browse                # the top level's first page
image = source.browse top.groups[0]
```

- A `ComicBookSource::Listing` is one page: `groups` to browse into, such as folders, publishers or series, then `items` to download.
- A `ComicBookSource::Item` is one comic book file: its `id`, `title`, and what else the source knows: `cover_url`, `file_size`, `format`, such as "cbz", `number`, `publisher`, `series` and `year`. Whatever the source doesn't know is `nil`.
- A group's and an item's `id` stay the same between visits, so they can be kept, such as to open a group again later.

## Pages

A listing comes a page at a time. While its `next_cursor` isn't `nil`, hand it back to the same call for the next page:

```ruby
listing = source.browse group
items   = listing.items

while listing.next_cursor
  listing = source.browse group, cursor: listing.next_cursor
  items  += listing.items
end
```

A cursor means something only to the source that gave it out, for the same group or query.

## Searching

```ruby
found = source.search 'saga'
```

What a search matches depends on the source. `FolderSource` matches names that have every word of the query in them, ignoring case and accents.

## Downloading

```ruby
file = source.download item, to: inbox do |progress|
  puts progress.fraction_completed # nil when the source doesn't know the file's size
end
```

The folder is made when it isn't there. A download never replaces a file: it raises `ComicBookSource::DestinationExistsError` instead. Raising in the block stops it.

## Credentials

Some sources need a person to type something in first, such as an API key. `credentials` says what, and its `fields` are what to draw a settings form from:

```ruby
source.credentials.fields.each do |field|
  field.id      # such as "api_key", to keep its value under
  field.label   # such as "API key"
  field.secret? # hide it on screen, and keep it somewhere safe
end
```

What's typed in is handed to the source's own initializer, such as `SomeSource.new api_key:`.

## Errors

Every error a source raises for these is a `ComicBookSource::Error`: `GroupNotFoundError`, `ItemNotFoundError`, `InvalidCursorError`, `DestinationExistsError`, or `UnauthorizedError`, for credentials the source refused or needs. A source may raise its own errors too, such as for a network failure.

## Credit

Show `source.name`, linked to `source.home_url`, wherever what a source lists appears.

## Writing a source

Ruby has no protocols, so a source is any object that answers these methods:

| Method                                 | Returns                                                                                        |
|----------------------------------------|------------------------------------------------------------------------------------------------|
| `name`                                 | The source's name, for the credit                                                              |
| `home_url`                             | The source's home page, as a string, for the credit                                            |
| `credentials`                          | A `ComicBookSource::Credentials`, saying what a person needs to type in first                  |
| `browse(group = nil, cursor: nil)`     | A `ComicBookSource::Listing` of what's in the group, or in the top level when it's `nil`       |
| `search(query, cursor: nil)`           | A `ComicBookSource::Listing` of what the source finds for the query                            |
| `download(item, to:) { \|progress\| }` | The downloaded file's path, as a string, yielding a `ComicBookSource::DownloadProgress` as it goes |

- Take credentials' values as keyword arguments to the source's initializer.
- Give each group and item an ID that stays the same between visits. Raise `GroupNotFoundError` for a group the source doesn't have.
- Paging, in `browse` and `search`: return at most a page, with a `next_cursor` when there's more, and `nil` on the last page. Raise `InvalidCursorError` for a cursor the source didn't give out.
- In `download`, write the item's file into the folder, making it when it isn't there. Yield progress as the file is written, and at least once when it's done, when given a block. Raise `DestinationExistsError` rather than replace a file, and `ItemNotFoundError` for an item the source doesn't have. When the block raises, remove the partial file.
- Raise `UnauthorizedError` when the source refuses its credentials.
- Test with real fixture files, never the live network.
