module ComicBookSource
  # A place in a source to browse into, such as a folder, a publisher, or a series.
  #
  # Hand it to the source's #browse to list what's in it.
  #
  # - id: the source's ID for the group, which stays the same between visits, so it can be kept
  # - title: how the group is listed, such as "Saga"
  Group = Data.define :id, :title
end
