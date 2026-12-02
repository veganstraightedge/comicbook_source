module ComicBookSource
  # What a source needs a person to type in before it can be used, such as an API key.
  #
  # An app draws a settings form from #fields, and hands what's typed in to the source's own
  # initializer.
  #
  # - kind: what the source needs:
  #   - :api_key: an API key
  #   - :not_required: nothing
  #   - :token: a token, such as a personal access token
  #   - :username_and_password: a username and a password
  Credentials = Data.define :kind do
    def initialize kind:
      case kind
      when :api_key, :not_required, :token, :username_and_password then super
      else raise ArgumentError, "#{kind.inspect} isn’t :api_key, :not_required, :token or :username_and_password."
      end
    end

    # The fields to type these credentials into, in the order to show them
    def fields
      case kind
      when :api_key      then [CredentialField.new(id: 'api_key', label: 'API key', secret: true)]
      when :not_required then []
      when :token        then [CredentialField.new(id: 'token', label: 'Token', secret: true)]
      when :username_and_password
        [
          CredentialField.new(id: 'username', label: 'Username', secret: false),
          CredentialField.new(id: 'password', label: 'Password', secret: true)
        ]
      end
    end
  end
end
