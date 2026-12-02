module ComicBookSource
  # One thing a person types in so a source can sign in, such as a password.
  #
  # An app draws one text field for each, hiding what's typed in a secret one, and keeps the secret
  # ones somewhere safe, such as the keychain.
  #
  # - id: the field's ID, such as "api_key", to keep its value under
  # - label: the field's label, such as "API key"
  # - secret: whether what's typed in is a secret, to hide on screen and keep safe
  CredentialField = Data.define :id, :label, :secret do
    def secret? = secret
  end
end
