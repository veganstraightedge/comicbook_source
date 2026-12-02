module ComicBookSource
  # One comic book file a source has, to list and download.
  #
  # It holds what a person needs to pick the right one from a list, and the source's own ID to
  # download it with the source's #download. A source fills in what it knows and leaves the rest nil.
  #
  # - id: the source's ID for the file, which stays the same between visits, so it can be kept
  # - title: how the file is listed, such as "Saga 1"
  # - cover_url: a picture of the cover, to show in a list, as a string
  # - file_size: the file's size in bytes
  # - format: the file's format, as its extension in lowercase without the dot, such as "cbz"
  # - number: the issue number, as the source writes it
  # - publisher: the publisher's name, as the source writes it
  # - series: the series name, as the source writes it
  # - year: the year the issue came out
  Item = Data.define :id, :title, :cover_url, :file_size, :format, :number, :publisher, :series, :year do
    def initialize id:, title:, cover_url: nil, file_size: nil, format: nil, number: nil, publisher: nil, series: nil,
                   year: nil
      super
    end
  end
end
