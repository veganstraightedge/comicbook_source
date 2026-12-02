RSpec.describe ComicBookSource::Error do
  it 'describes a group that is not there' do
    error = ComicBookSource::GroupNotFoundError.new 'Marvel'

    expect(error).to have_attributes id: 'Marvel', message: 'There’s no group “Marvel” in this source.'
  end

  it 'describes an item that is not there' do
    error = ComicBookSource::ItemNotFoundError.new 'Saga 99.cbz'

    expect(error).to have_attributes id: 'Saga 99.cbz', message: 'There’s no item “Saga 99.cbz” in this source.'
  end

  it 'describes a cursor from somewhere else' do
    error = ComicBookSource::InvalidCursorError.new 'later'

    expect(error).to have_attributes cursor: 'later', message: '“later” isn’t a cursor this source gave out.'
  end

  it 'describes a file in the way' do
    error = ComicBookSource::DestinationExistsError.new '/tmp/Saga 1.cbz'

    expect(error).to have_attributes path: '/tmp/Saga 1.cbz', message: 'There’s a file at /tmp/Saga 1.cbz already.'
  end

  it 'describes credentials the source refused' do
    error = ComicBookSource::UnauthorizedError.new 'The token has expired.'

    expect(error).to have_attributes reason:  'The token has expired.',
                                     message: 'The source refused the credentials: The token has expired.'
  end

  it 'is the parent of every error a source raises' do
    errors = [
      ComicBookSource::DestinationExistsError,
      ComicBookSource::GroupNotFoundError,
      ComicBookSource::InvalidCursorError,
      ComicBookSource::ItemNotFoundError,
      ComicBookSource::UnauthorizedError
    ]

    expect(errors).to all(be < described_class)
  end
end
