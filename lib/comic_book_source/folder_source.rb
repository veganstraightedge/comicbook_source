require 'uri'

module ComicBookSource
  # A folder of comic book files as a source, such as one on a mounted drive or a file server.
  #
  # Its groups are its subfolders, and its items are the comic book files in them, both with their
  # path in the folder as their ID, such as "Image/Saga/Saga 1.cbz". Hidden files and files of other
  # formats are left out. Downloading an item copies its file.
  class FolderSource
    # The formats of the files listed as items, as lowercase extensions
    FORMATS = %w[cb7 cba cbr cbt cbz epub pdf].freeze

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

    # Lists a folder's subfolders, then its comic book files, each in natural order, as a Listing.
    #
    # The folder is the group's, or the source's own when group is nil.
    def browse group = nil
      folder        = folder_path group
      groups, items = contents folder:, id: group&.id

      Listing.new groups:, items:
    end

    private

    # The folder the group is, or the root when group is nil
    def folder_path group
      return root if group.nil?

      path = path_for group.id
      raise GroupNotFoundError, group.id unless path && File.directory?(path)

      path
    end

    # The subfolders and comic book files in folder, whose ID is id, or the root's when id is nil,
    # each in natural order
    def contents folder:, id:
      names  = Dir.children(folder).reject { it.start_with? '.' }.sort_by { natural_order it }
      groups = []
      items  = []

      names.each do |name|
        path     = File.join folder, name
        child_id = [id, name].compact.join '/'

        if File.directory? path
          groups << Group.new(id: child_id, title: name)
        elsif comic_book_file? path
          items << item(id: child_id, path:)
        end
      end

      [groups, items]
    end

    # The comic book file at path as an item
    def item id:, path:
      Item.new id:,
               title:     File.basename(path, '.*'),
               file_size: File.size(path),
               format:    format_of(path)
    end

    # The path of id in the folder, or nil when id isn't a path in it, such as one that leads out of
    # it with "..", or into a hidden file
    def path_for id
      names = id.to_s.split '/', -1
      return if names.empty? || names.any? { it.empty? || it.start_with?('.') }

      File.join root, *names
    end

    def comic_book_file?(path) = FORMATS.include?(format_of(path))
    def format_of(path)        = File.extname(path).delete_prefix('.').downcase

    # A key to sort names by that counts the numbers in them, so "Saga 2" comes before "Saga 10",
    # ignoring case, then the name itself to break ties
    def natural_order name
      parts = name.downcase.scan(/\d+|\D+/).map do |part|
        part.match?(/\A\d/) ? [0, part.to_i, ''] : [1, 0, part]
      end

      [parts, name]
    end
  end
end
