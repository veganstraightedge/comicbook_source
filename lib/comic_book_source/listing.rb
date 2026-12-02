module ComicBookSource
  # One page of what a source lists when browsing or searching: groups to browse into, and items to
  # download.
  #
  # When there's more, next_cursor is where the next page starts: hand it back to the same #browse or
  # #search as cursor:. It's nil on the last page.
  #
  # - groups: the groups on this page, to browse into
  # - items: the items on this page, to download
  # - next_cursor: where the next page starts, or nil on the last page
  Listing = Data.define :groups, :items, :next_cursor do
    def initialize groups: [], items: [], next_cursor: nil
      super
    end
  end
end
