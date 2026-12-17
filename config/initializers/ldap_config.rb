require "sheffield_ldap_lookup"
require "devise_ldap_authenticatable"

source = ERB.new(File.read(Rails.root.join("config/ldap.yml"))).result
ldap_config = if defined?(Psych::VERSION) && Psych::VERSION > "4.0"
  YAML.unsafe_load(source)[Rails.env]
else
  YAML.load(source)[Rails.env]
end

SheffieldLdapLookup::LdapFinder.ldap_config = ldap_config
if Devise.respond_to?(:ldap_use_admin_to_bind=)
  Devise.ldap_use_admin_to_bind = true
end

if Devise.respond_to?(:ldap_config=)
  Devise.ldap_config = lambda do
    config = ldap_config.dup
    config["admin_user"] = config.delete("username")
    config["admin_password"] = config.delete("password")
    config
  end
end
