RSpec.describe ComicBookSource::Listing do
  let(:group) { ComicBookSource::Group.new id: 'Image/Saga', title: 'Saga' }
  let(:item)  { ComicBookSource::Item.new id: 'Loose Comic.cbz', title: 'Loose Comic' }

  it 'holds groups, items, and where the next page starts' do
    listing = described_class.new groups: [group], items: [item], next_cursor: '2'

    expect(listing).to have_attributes groups: [group], items: [item], next_cursor: '2'
  end

  it 'is empty and last by default' do
    expect(described_class.new).to have_attributes groups: [], items: [], next_cursor: nil
  end

  it 'has a group with an ID and a title' do
    expect(group).to have_attributes id: 'Image/Saga', title: 'Saga'
  end
end
