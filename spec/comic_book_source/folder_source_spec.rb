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
end
