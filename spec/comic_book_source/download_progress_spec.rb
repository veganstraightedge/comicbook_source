RSpec.describe ComicBookSource::DownloadProgress do
  it 'is the share of bytes written so far' do
    progress = described_class.new bytes_written: 25, total_bytes: 100

    expect(progress.fraction_completed).to eq 0.25
  end

  it 'is unknown without a total' do
    progress = described_class.new bytes_written: 25, total_bytes: nil

    expect(progress.fraction_completed).to be_nil
  end

  it 'is complete for an empty file' do
    progress = described_class.new bytes_written: 0, total_bytes: 0

    expect(progress.fraction_completed).to eq 1.0
  end
end
