# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.10.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.10.0/handybox-daemon-linux-arm64"
    sha256 "de69e7b15ec590c5539566229c796e98fa4eb763aaf026dda971067e26c0e8a4"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.10.0/handybox-daemon-linux-amd64"
    sha256 "1306f266f359e8cbf7c2af03c49c5e80ceac9819d7ee94d38be2603ec1f65421"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.10.0/handybox-daemon-linux-amd64.minisig"
    sha256 "139ae46c6b54776ab8c5e45f9a72a2311efa3740fed1dc1353f62373e65acdfd"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.10.0/handybox-daemon-linux-arm64.minisig"
    sha256 "14a32e760a2e7354c43fd465e8fed9a3afcd2b2d01dd02e9ddd469b857cb0bd6"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.10.0/handybox-daemon-helper-linux-amd64"
    sha256 "c8c3631d3132746c01e34041e49d539523ac7c4856de09006f4b43a5f9e6b9e0"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.10.0/handybox-daemon-helper-linux-arm64"
    sha256 "268f76f3c2c70211179b905b6c0b9a77ef0ec7df7c19aa908731636c363bbaaa"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.10.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "d11085cda8dc287e4c311618e876e98d2c81e57e4b256408059d8f430a8291aa"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.10.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "252b019aeee9790176b79c2105d07437f3402e4775272ceb177882a815e64748"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.10.0/install.sh"
    sha256 "752f2c6625ac9fe0971bc85b5fec1577ed61f18ae639d87599c2f36507878e02"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.10.0/install.sh.minisig"
    sha256 "de0a6a884eacbc464780c1f3fcf796c1598b633af3199bacda9dee09b4b676c6"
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
