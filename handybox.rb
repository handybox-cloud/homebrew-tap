# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.18.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.18.0/handybox-daemon-linux-arm64"
    sha256 "adf649395bbc435ee1be6d06496cba48a6f9f9a70223bf60fc8480e06962b56b"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.18.0/handybox-daemon-linux-amd64"
    sha256 "8060a35aeab1ff984606105ca86c0ff87a09bdc7b5e6d451900cca166673fa7e"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.18.0/handybox-daemon-linux-amd64.minisig"
    sha256 "220e1d28f9d590c3da0e646365a6c4ef9e8b93a46170c9e92239ff3779f69ec7"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.18.0/handybox-daemon-linux-arm64.minisig"
    sha256 "d46ea73197c6f014dfaa32c34f26a6ac25818b67129bec9bc2bbfad26df340ac"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.18.0/handybox-daemon-helper-linux-amd64"
    sha256 "338ac676dba5672cc6087d0ba754ec9dddc0b0ccfe57b9aa32724c7153c75fc2"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.18.0/handybox-daemon-helper-linux-arm64"
    sha256 "7f4f6b76ac204fe24cc3396a860caf861d15d459b36346f91b8ea118da4252de"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.18.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "18f3b69b1675a25bcd1cc94ed6b52e19ea41e7d1aebee5a2e625df81c82455e2"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.18.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "dbf84af21e02e6176c62a9f1285f9ef1287551041d009cf25e8add9b299fd799"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.18.0/install.sh"
    sha256 "9e1c130396e0d53c8e203887bb561da173269a55bc5f596de7d62fb7cf4151fb"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.18.0/install.sh.minisig"
    sha256 "676aaa64494294724c54ef323919905c774f4b220f30d17fd18ec3db9e2f1f20"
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
