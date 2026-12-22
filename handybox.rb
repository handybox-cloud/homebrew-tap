# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.12.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.12.0/handybox-daemon-linux-arm64"
    sha256 "0cf9a2e53b357ae38f74b7666ed8e23e474b0f04303cb048b17bb6157f62df45"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.12.0/handybox-daemon-linux-amd64"
    sha256 "f4a7f5b5ca665e68fdd0b33f34a4ff73413299bb1c8c97c63b160227d6ced723"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.12.0/handybox-daemon-linux-amd64.minisig"
    sha256 "3b3333c20eb491cf2470fc579c3e40ddb2f74f6b218aa4f1ffcae8e07abc0090"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.12.0/handybox-daemon-linux-arm64.minisig"
    sha256 "4bf82d8c8d38d61153ca7d90389a11619e23850576b4097e9a7ddaa58f4fbd30"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.12.0/handybox-daemon-helper-linux-amd64"
    sha256 "67ecb7fc30fbc58598dddd1876bfc401f8f895b7482c5e6a8e7b807f380d765e"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.12.0/handybox-daemon-helper-linux-arm64"
    sha256 "ed05413916bd0f7f6e0649a14745d28aec4b6e68ecf1826e3c43283ffa3820c7"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.12.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "f6b402098c123fe21e67bd9d0b45bf2028c69ca2663cd9534a2a2c371b6dcee2"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.12.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "0574122d1b5fc88810cf6fb9eb1171de73714626478b5287ba123fc30659faac"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.12.0/install.sh"
    sha256 "c7637e41fc5b33f3a412d615baaa491c2a19779f27a8fbccce9f2c36f96ed94c"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.12.0/install.sh.minisig"
    sha256 "588250aab1be752558ab13421b47d67c95b624e43fe7abeb3b2827b3fb927d92"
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
