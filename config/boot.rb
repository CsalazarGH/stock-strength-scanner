default_cert_file = "/opt/homebrew/etc/openssl@3/cert.pem"
fallback_cert_file = "/opt/homebrew/etc/ca-certificates/cert.pem"
default_cert_dir = "/opt/homebrew/etc/openssl@3/certs"

if !ENV["SSL_CERT_FILE"] && !File.exist?(default_cert_file) && File.exist?(fallback_cert_file)
  ENV["SSL_CERT_FILE"] = fallback_cert_file
end

if !ENV["SSL_CERT_DIR"] && Dir.exist?(default_cert_dir)
  ENV["SSL_CERT_DIR"] = default_cert_dir
end

ENV["BUNDLE_GEMFILE"] ||= File.expand_path("../Gemfile", __dir__)

require "bundler/setup" # Set up gems listed in the Gemfile.
require "bootsnap/setup" # Speed up boot time by caching expensive operations.
