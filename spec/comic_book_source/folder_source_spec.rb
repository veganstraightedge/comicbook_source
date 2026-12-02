RSpec.describe ComicBookSource::FolderSource do
  subject(:source) { described_class.new root: library }

  let(:library) { fixture_path 'Library' }

  it 'is named for its folder' do
    expect(source.name).to eq 'Library'
  end

  it 'can be named' do
    source = described_class.new root: library, name: 'Shop Scans'

    expect(source.name).to eq 'Shop Scans'
  end

  it 'has its folder as its home, as a file URL' do
    source = described_class.new root: '/Volumes/Shop Drive/Pokémon'

    expect(source.home_url).to eq 'file:///Volumes/Shop%20Drive/Pok%C3%A9mon/'
  end

  it 'needs no credentials' do
    expect(source.credentials).to eq ComicBookSource::Credentials.new(kind: :not_required)
  end

  describe '#browse' do
    let(:saga) { ComicBookSource::Group.new id: 'Image/Saga', title: 'Saga' }

    it 'browses its top level, subfolders first' do
      listing = source.browse

      expect(listing.groups).to eq [
        ComicBookSource::Group.new(id: 'Dark Horse', title: 'Dark Horse'),
        ComicBookSource::Group.new(id: 'Image', title: 'Image')
      ]
      expect(listing.items.map(&:id)).to eq ['Loose Comic.cbt', 'Pokémon Adventures 1.cbz']
      expect(listing.next_cursor).to be_nil
    end

    it 'lists a comic book file as an item' do
      listing = source.browse

      expect(listing.items.first).to eq ComicBookSource::Item.new(id:        'Loose Comic.cbt',
                                                                  title:     'Loose Comic',
                                                                  file_size: 2_048,
                                                                  format:    'cbt')
    end

    it 'browses into a subfolder, in number order' do
      listing = source.browse saga

      expect(listing.groups).to be_empty
      expect(listing.items.map(&:id)).to eq ['Image/Saga/Saga 1.cbz', 'Image/Saga/Saga 2.cbz', 'Image/Saga/Saga 10.cbz']
    end

    it 'leaves out hidden files and files that are not comic books' do
      titles = source.browse(saga).items.map(&:title)

      expect(titles).not_to include 'notes', '.Saga 3'
    end

    it 'lists a page at a time' do
      source = described_class.new root: library, page_size: 3

      first  = source.browse
      second = source.browse cursor: first.next_cursor

      expect(first.groups.map(&:id)).to eq ['Dark Horse', 'Image']
      expect(first.items.map(&:id)).to eq ['Loose Comic.cbt']
      expect(first.next_cursor).to eq '3'
      expect(second.groups).to be_empty
      expect(second.items.map(&:id)).to eq ['Pokémon Adventures 1.cbz']
      expect(second.next_cursor).to be_nil
    end

    it 'starts a page among the groups' do
      source  = described_class.new root: library, page_size: 2
      listing = source.browse cursor: '1'

      expect(listing.groups.map(&:id)).to eq ['Image']
      expect(listing.items.map(&:id)).to eq ['Loose Comic.cbt']
      expect(listing.next_cursor).to eq '3'
    end

    it 'is an empty last page for a cursor past the end' do
      expect(source.browse(cursor: '40')).to eq ComicBookSource::Listing.new
    end

    ['later', '-1', '1.5', '01', ''].each do |cursor|
      it "raises for a cursor it didn’t give out: #{cursor.inspect}" do
        expect { source.browse cursor: }.to raise_error(
          an_instance_of(ComicBookSource::InvalidCursorError).and(having_attributes(cursor:))
        )
      end
    end

    it 'needs room on a page for at least one group or item' do
      expect { described_class.new root: library, page_size: 0 }.to raise_error ArgumentError
    end

    ['Marvel', 'Image/Saga/Saga 1.cbz', '../Library', 'Image/../Image', '/Image', ''].each do |id|
      it "raises for a group it doesn’t have: #{id.inspect}" do
        group = ComicBookSource::Group.new id:, title: 'Elsewhere'

        expect { source.browse group }.to raise_error(
          an_instance_of(ComicBookSource::GroupNotFoundError).and(having_attributes(id:))
        )
      end
    end
  end

  describe '#search' do
    it 'searches the names of everything in it for every word' do
      listing = source.search 'SAGA 1'

      expect(listing.groups).to be_empty
      expect(listing.items.map(&:id)).to eq ['Image/Saga/Saga 1.cbz', 'Image/Saga/Saga 10.cbz']
      expect(listing.next_cursor).to be_nil
    end

    it 'finds subfolders too, first' do
      listing = source.search 'saga'

      expect(listing.groups).to eq [ComicBookSource::Group.new(id: 'Image/Saga', title: 'Saga')]
      expect(listing.items.map(&:id)).to eq ['Image/Saga/Saga 1.cbz', 'Image/Saga/Saga 2.cbz', 'Image/Saga/Saga 10.cbz']
    end

    it 'ignores accents' do
      expect(source.search('pokemon').items.map(&:id)).to eq ['Pokémon Adventures 1.cbz']
    end

    it 'searches titles, not formats' do
      expect(source.search('cbz')).to eq ComicBookSource::Listing.new
    end

    it 'finds nothing for a blank query' do
      expect(source.search('  ')).to eq ComicBookSource::Listing.new
    end

    it 'searches a page at a time' do
      source = described_class.new root: library, page_size: 2

      first  = source.search 'saga'
      second = source.search 'saga', cursor: first.next_cursor

      expect(first.groups.map(&:id)).to eq ['Image/Saga']
      expect(first.items.map(&:id)).to eq ['Image/Saga/Saga 1.cbz']
      expect(second.items.map(&:id)).to eq ['Image/Saga/Saga 2.cbz', 'Image/Saga/Saga 10.cbz']
      expect(second.next_cursor).to be_nil
    end
  end
end
