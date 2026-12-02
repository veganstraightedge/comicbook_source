RSpec.describe ComicBookSource::CredentialField do
  it 'says whether it is a secret' do
    field = described_class.new id: 'token', label: 'Token', secret: true

    expect(field).to be_secret
  end

  it 'is not a secret when what is typed in can be shown' do
    field = described_class.new id: 'username', label: 'Username', secret: false

    expect(field).not_to be_secret
  end
end
