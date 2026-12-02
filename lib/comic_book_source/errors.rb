module ComicBookSource
  # Why browsing, searching or downloading from a source failed. A source may raise its own errors
  # too, such as for a network failure.
  class Error < StandardError; end

  # A download would replace the file already at path
  class DestinationExistsError < Error
    attr_reader :path

    def initialize path
      @path = path
      super("There’s a file at #{path} already.")
    end
  end

  # No group in the source has the ID
  class GroupNotFoundError < Error
    attr_reader :id

    def initialize id
      @id = id
      super("There’s no group “#{id}” in this source.")
    end
  end

  # The cursor isn't one the source gave out in a Listing
  class InvalidCursorError < Error
    attr_reader :cursor

    def initialize cursor
      @cursor = cursor
      super("“#{cursor}” isn’t a cursor this source gave out.")
    end
  end

  # No item in the source has the ID
  class ItemNotFoundError < Error
    attr_reader :id

    def initialize id
      @id = id
      super("There’s no item “#{id}” in this source.")
    end
  end

  # The source refused the credentials it was given, for the reason, or needs some it wasn't
  class UnauthorizedError < Error
    attr_reader :reason

    def initialize reason
      @reason = reason
      super("The source refused the credentials: #{reason}")
    end
  end
end
