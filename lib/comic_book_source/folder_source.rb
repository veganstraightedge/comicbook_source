require 'uri'

module ComicBookSource
  # A folder of comic book files as a source, such as one on a mounted drive or a file server.
  #
  # Its groups are its subfolders, and its items are the comic book files in them, both with their
  # path in the folder as their ID, such as "Image/Saga/Saga 1.cbz". Hidden files and files of other
  # formats are left out. Downloading an item copies its file.
  class FolderSource
    attr_reader :name, :root

    # - root: the folder
    # - name: the source's name, the folder's name unless given
    def initialize root:, name: nil
      @root = root
      @name = name || File.basename(root)
    end

    # The folder, as a file URL
    def home_url
      path = URI::RFC2396_PARSER.escape File.join(File.expand_path(root), '')

      URI::File.build(path:).to_s
    end

    # A folder needs no credentials
    def credentials = Credentials.new(kind: :not_required)
  end
end
