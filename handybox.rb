# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.9.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.9.0/handybox-daemon-linux-arm64"
    sha256 "16352ec4d36143c130ee7c8d2ac2f0560d173dfadadf8216305eaa13f1de80e2"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.9.0/handybox-daemon-linux-amd64"
    sha256 "38776e8ce3742a608d3bd5ae71d67c2f6b520e9da7a3eee2cd57205b9412f86f"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.9.0/handybox-daemon-linux-amd64.minisig"
    sha256 "22660934c209dd276672436721392b0fe7e120fd6a5d7da751c0b39b2e48f388"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.9.0/handybox-daemon-linux-arm64.minisig"
    sha256 "53528baa724cfdddd9f6419c42f91e9b692ce0ba43d257d270598bc4f3b91e9f"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.9.0/handybox-daemon-helper-linux-amd64"
    sha256 "5c58d63e4cddb528d7d502a8cc29d1b8c8b2bec6e077087def516c7b8e6d58c6"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.9.0/handybox-daemon-helper-linux-arm64"
    sha256 "7f1ef1c70fb6d43336aaf45176e778132913bdd9eb3cc8befc5c839c3a708bc5"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.9.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "fe0820453525345b772f2bd38eaddaf6f05a83427cbc4fccb5a7610e29d7aada"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.9.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "d139723dc82d1c55a50133a4f6f2c7937dffed6c0aa4898aaddc8ffa4f6d7566"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.9.0/install.sh"
    sha256 "f44c4cfac709bb6b9537d24d07c76caa6c4c042b9a5cdced54ad2db09b3d4589"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.9.0/install.sh.minisig"
    sha256 "8ca7669af7df5bf5e188dd57a64ed01b6bdfe581287897edd5fd26e20644a16a"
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
