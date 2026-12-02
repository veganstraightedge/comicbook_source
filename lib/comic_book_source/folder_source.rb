require 'fileutils'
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

    attr_reader :chunk_size, :name, :page_size, :root

    # - root: the folder
    # - chunk_size: how many bytes a download copies between progress reports
    # - name: the source's name, the folder's name unless given
    # - page_size: how many groups and items, together, a listing has at most
    def initialize root:, chunk_size: 1_048_576, name: nil, page_size: 100
      raise ArgumentError, 'A chunk needs room for at least one byte.' unless chunk_size.positive?
      raise ArgumentError, 'A page needs room for at least one group or item.' unless page_size.positive?

      @root       = root
      @chunk_size = chunk_size
      @name       = name || File.basename(root)
      @page_size  = page_size
    end

    # The folder, as a file URL
    def home_url
      path = URI::RFC2396_PARSER.escape File.join(File.expand_path(root), '')

      URI::File.build(path:).to_s
    end

    # A folder needs no credentials
    def credentials = Credentials.new(kind: :not_required)

    # Lists a folder's subfolders, then its comic book files, each in natural order, as a Listing, a
    # page at a time, starting at cursor, or at the first page when cursor is nil.
    #
    # The folder is the group's, or the source's own when group is nil.
    def browse group = nil, cursor: nil
      folder        = folder_path group
      groups, items = contents folder:, id: group&.id

      page groups:, items:, cursor:
    end

    # Finds the subfolders, then the comic book files, anywhere in the folder, whose names have every
    # word of query in them, ignoring case and accents, each in natural order of their paths, as a
    # Listing, a page at a time.
    #
    # A file's name is searched without its extension.
    def search query, cursor: nil
      words = query.split.map { folded it }
      return page(groups: [], items: [], cursor:) if words.empty?

      all_groups, all_items = everything folder: root, id: nil
      groups = all_groups.select { name_has_every?(it.title, words:) }.sort_by { natural_order it.id }
      items  = all_items.select { name_has_every?(it.title, words:) }.sort_by { natural_order it.id }

      page groups:, items:, cursor:
    end

    # Copies the item's file into the folder to, making it when it isn't there, under the same name, a
    # chunk at a time, and returns the copy's path.
    #
    # Yields a DownloadProgress before the first chunk and after each one. When the block raises, the
    # copy stops, its partial file is removed, and the error is raised.
    def download item, to:, &progress
      file        = file_path item
      destination = File.join to, File.basename(file)

      FileUtils.mkdir_p to
      raise DestinationExistsError, destination if File.exist? destination

      copy(file:, destination:, &progress)
      destination
    end

    private

    # Copies file to destination a chunk at a time, yielding progress, and removes the partial copy
    # when it doesn't finish. A file already at destination is never opened, so never removed.
    def copy file:, destination:
      total_bytes   = File.size file
      bytes_written = 0
      created       = false
      finished      = false

      File.open file, 'rb' do |reader|
        File.open destination, 'wbx' do |writer|
          created = true
          yield DownloadProgress.new(bytes_written:, total_bytes:) if block_given?

          while (chunk = reader.read chunk_size)
            writer.write chunk
            bytes_written += chunk.bytesize
            yield DownloadProgress.new(bytes_written:, total_bytes:) if block_given?
          end
        end
      end

      finished = true
    ensure
      FileUtils.rm_f destination if created && !finished
    end

    # The comic book file the item is
    def file_path item
      path = path_for item.id
      raise ItemNotFoundError, item.id unless path && File.file?(path) && comic_book_file?(path)

      path
    end

    # The subfolders and comic book files in folder, whose ID is id, and in all its subfolders
    def everything folder:, id:
      groups, items = contents(folder:, id:)

      groups.each do |group|
        subgroups, subitems = everything folder: File.join(folder, group.title), id: group.id
        groups += subgroups
        items  += subitems
      end

      [groups, items]
    end

    # Whether name has every one of the (folded) words in it, ignoring case and accents
    def name_has_every? name, words:
      folded_name = folded name

      words.all? { folded_name.include? it }
    end

    # The text in lowercase without accents, so "Pokémon" is "pokemon"
    def folded(text) = text.unicode_normalize(:nfkd).gsub(/\p{Mn}/, '').downcase

    # The page of groups, then items, that starts at cursor: how many come before it, or none when
    # it's nil
    def page groups:, items:, cursor:
      start       = offset_of cursor
      finish      = start + page_size
      item_start  = (start - groups.size).clamp(0..)
      item_finish = (finish - groups.size).clamp(0..)
      next_cursor = finish.to_s if finish < groups.size + items.size

      Listing.new groups:      groups[start...finish] || [],
                  items:       items[item_start...item_finish] || [],
                  next_cursor:
    end

    # How many groups and items come before the page cursor starts
    def offset_of cursor
      return 0 if cursor.nil?
      raise InvalidCursorError, cursor unless cursor.match?(/\A(0|[1-9]\d*)\z/)

      cursor.to_i
    end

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
