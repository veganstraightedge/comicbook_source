RSpec.describe ComicBookSource::Item do
  it 'holds what a source knows about a file' do
    item = described_class.new id:        'Image/Saga/Saga 1.cbz',
                               title:     'Saga 1',
                               cover_url: 'https://example.com/saga-1.jpg',
                               file_size: 1_234,
                               format:    'cbz',
                               number:    '1',
                               publisher: 'Image',
                               series:    'Saga',
                               year:      2012

    expect(item).to have_attributes id:        'Image/Saga/Saga 1.cbz',
                                    title:     'Saga 1',
                                    cover_url: 'https://example.com/saga-1.jpg',
                                    file_size: 1_234,
                                    format:    'cbz',
                                    number:    '1',
                                    publisher: 'Image',
                                    series:    'Saga',
                                    year:      2012
  end

  it 'needs only an ID and a title' do
    item = described_class.new id: '42', title: 'Saga 1'

    expect(item).to have_attributes cover_url: nil,
                                    file_size: nil,
                                    format:    nil,
                                    number:    nil,
                                    publisher: nil,
                                    series:    nil,
                                    year:      nil
  end
end
