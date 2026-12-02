RSpec.describe ComicBookSource::Credentials do
  it 'has no fields when none are required' do
    expect(described_class.new(kind: :not_required).fields).to be_empty
  end

  it 'has one secret field for an API key' do
    expect(described_class.new(kind: :api_key).fields).to eq [
      ComicBookSource::CredentialField.new(id: 'api_key', label: 'API key', secret: true)
    ]
  end

  it 'has two fields for a username and a password, and only the password is secret' do
    expect(described_class.new(kind: :username_and_password).fields).to eq [
      ComicBookSource::CredentialField.new(id: 'username', label: 'Username', secret: false),
      ComicBookSource::CredentialField.new(id: 'password', label: 'Password', secret: true)
    ]
  end

  it 'has one secret field for a token' do
    expect(described_class.new(kind: :token).fields).to eq [
      ComicBookSource::CredentialField.new(id: 'token', label: 'Token', secret: true)
    ]
  end

  it 'refuses a kind it does not know' do
    expect { described_class.new kind: :password }.to raise_error ArgumentError, /password/
  end
end
