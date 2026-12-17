# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.8.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.8.0/handybox-daemon-linux-arm64"
    sha256 "6aae1176533a72d7d4449af076d709f5fc8a21abe944f81c38fd456f7bb1c51b"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.8.0/handybox-daemon-linux-amd64"
    sha256 "f834cd932ecbf3ae9362013eaeb92a2ca5592339d419454e97af079f13b4af06"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.8.0/handybox-daemon-linux-amd64.minisig"
    sha256 "e49b669f853870f2175f849fd84df1f26554ba1a4db1651e6daa4692f9460875"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.8.0/handybox-daemon-linux-arm64.minisig"
    sha256 "51606d9159bc517bd7fd07eefa0607d7029a33be9ba219352fbf828c322c35e7"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.8.0/handybox-daemon-helper-linux-amd64"
    sha256 "e74f95c0f33a88f595b629de93881ac5dd60cba687c21bf2407868ca43e74f2b"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.8.0/handybox-daemon-helper-linux-arm64"
    sha256 "1e578523d1c75668f90fdfe79f0e828ba31b77f7271bbe2c7db6e140818cc8ba"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.8.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "5b26ff6eb1eb2ea08d980b54e23b11e05de594fb7f948a104b2d944c09922d97"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.8.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "e204bd7a5291b187be0d17ab8921859a104fd71a21099a614a069026c5a20a6f"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.8.0/install.sh"
    sha256 "cd7ef85968b7eb43e9639b8de33718aa1a441e04fa83db1204137afc857c21d7"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.8.0/install.sh.minisig"
    sha256 "3154fe99efac6ac87af420241d3d9cc8f1f9c576a491a39b69d64f271dd86fc0"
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
