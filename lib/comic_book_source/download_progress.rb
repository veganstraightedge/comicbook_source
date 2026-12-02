module ComicBookSource
  # How far along a download is, yielded to the block given to a source's #download as the file is
  # written.
  #
  # - bytes_written: how many bytes are written so far
  # - total_bytes: how many bytes the whole file is, or nil when the source doesn't know
  DownloadProgress = Data.define :bytes_written, :total_bytes do
    # The share of the file written so far, from 0 to 1, or nil when the total isn't known
    def fraction_completed
      return if total_bytes.nil?
      return 1.0 if total_bytes.zero?

      bytes_written.fdiv total_bytes
    end
  end
end
