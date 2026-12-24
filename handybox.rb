# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.14.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.14.0/handybox-daemon-linux-arm64"
    sha256 "9c6c9364cc07c7a47d06b17d69a30113514bbdc40bd986f5e451277df55c7c69"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.14.0/handybox-daemon-linux-amd64"
    sha256 "1b3ecdd3903d0d6666584f7bade3a39bc388cb00acda06350b894462c548973b"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.14.0/handybox-daemon-linux-amd64.minisig"
    sha256 "295c0f76b9d2c75ef701ce43cd7ef87e4c9e0b1a37d6165529e596f92503d580"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.14.0/handybox-daemon-linux-arm64.minisig"
    sha256 "09aa76a888c0dd5444f2780f6360ce5eaa3a709f78c4f1ae73c669bdfa34819c"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.14.0/handybox-daemon-helper-linux-amd64"
    sha256 "77d5512bdb5b43050af5433e9c1c7b2bf0db3b710102a0075719b6668a3be0e6"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.14.0/handybox-daemon-helper-linux-arm64"
    sha256 "b63ae8b79e06e764708bf65c04e31088bd9d87418873c4bf9403a8d2c0a2e39e"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.14.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "38cd795ab9e4a4039f2e159edc897f07e0526614c7a2516a1f1172e2d1522869"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.14.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "a7d9f26584519b5beffbf463261ab14c89c24c9705c5cd462e03428b0e91823f"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.14.0/install.sh"
    sha256 "d13080729c159e879209c401476950cd9c80ce2a4367dbf6140e896939b9757a"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.14.0/install.sh.minisig"
    sha256 "2e1ec603ec8eb5506301b461cdb34a37a52c8d8c1290e677a3ce1ffd3f859453"
  end

  def install
    arch = Hardware::CPU.arm? ? "arm64" : "amd64"
    binary = "handybox-daemon-linux-#{arch}"
    helper = "handybox-daemon-helper-linux-#{arch}"
    resource("signature-#{arch}").stage { buildpath.install "#{binary}.minisig" }
    resource("helper-#{arch}").stage { buildpath.install helper }
    resource("helper-signature-#{arch}").stage { buildpath.install "#{helper}.minisig" }
    resource("installer").stage { buildpath.install "install.sh" }
    resource("installer-signature").stage { buildpath.install "install.sh.minisig" }
    minisign = Formula["minisign"].opt_bin/"minisign"
    system minisign, "-V", "-q", "-P", PUBLIC_KEY, "-m", binary, "-x", "#{binary}.minisig"
    system minisign, "-V", "-q", "-P", PUBLIC_KEY, "-m", helper, "-x", "#{helper}.minisig"
    system minisign, "-V", "-q", "-P", PUBLIC_KEY, "-m", "install.sh", "-x", "install.sh.minisig"
    chmod 0755, [binary, helper, "install.sh"]
    inreplace "install.sh", /^BUNDLED_BINARY=.*$/, "BUNDLED_BINARY='#{opt_libexec}/handybox-daemon'"
    inreplace "install.sh", /^BUNDLED_HELPER=.*$/, "BUNDLED_HELPER='#{opt_libexec}/handybox-daemon-helper'"
    libexec.install binary => "handybox-daemon"
    libexec.install helper => "handybox-daemon-helper"
    bin.install "install.sh" => "handybox"
  end

  test do
    assert_match "handybox #{version}", shell_output("#{bin}/handybox --version")
  end
end
