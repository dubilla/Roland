Rails.application.config.after_initialize do
  Rails.application.config.action_dispatch.cookies_rotations.tap do |cookies|
    config = Rails.application.config.action_dispatch
    key_generator = ActiveSupport::KeyGenerator.new(
      Rails.application.secret_key_base, iterations: 1000, hash_digest_class: OpenSSL::Digest::SHA1
    )

    cbc_secret = key_generator.generate_key(config.encrypted_cookie_salt, ActiveSupport::MessageEncryptor.key_len("aes-256-cbc"))
    cbc_sign_secret = key_generator.generate_key(config.encrypted_signed_cookie_salt)
    cookies.rotate :encrypted, cbc_secret, cbc_sign_secret, cipher: "aes-256-cbc", digest: "SHA1"

    cookies.rotate :signed, key_generator.generate_key(config.signed_cookie_salt), digest: "SHA1"
  end
end
