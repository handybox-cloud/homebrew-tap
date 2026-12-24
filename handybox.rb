# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.15.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.15.0/handybox-daemon-linux-arm64"
    sha256 "86ba0bca001ec577e8c21316985fd350e9cde6cea90c50ea5cb0b1ac2af813be"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.15.0/handybox-daemon-linux-amd64"
    sha256 "70ade8cb5efc43e63bc9cd07852b7aab332f3b77b606a36b7552e64fd60b6280"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.15.0/handybox-daemon-linux-amd64.minisig"
    sha256 "071d1f44519a8b8df9d56e68af6c900e1eb91fcbb54cd11401aecb7a4e37bbc2"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.15.0/handybox-daemon-linux-arm64.minisig"
    sha256 "6993194fbed84f9e3d035b4ea2954ea0d2999570a0524acd6244aebffe1d0b83"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.15.0/handybox-daemon-helper-linux-amd64"
    sha256 "e0f2cd899d3d301b67d6b578cc3ee81951667569ecc4eaf0f748af95684afc41"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.15.0/handybox-daemon-helper-linux-arm64"
    sha256 "6b0fa6ca5bd78b903cb49ea4ace5500f180de216b9a1ab4383e367768222c7a9"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.15.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "e7e7d9d982ac896c6e26fbfc71d1a69c7d2c640a34020cc34b4cd148a093fc8a"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.15.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "6456be0fcea20a99b6cfb59808f80aed21c437a4c68472e4006518f589de3efe"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.15.0/install.sh"
    sha256 "cbc2d9046478ee1fdc693222ee5572c4c87c88818fc72877b9ca1fdddaa235c1"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.15.0/install.sh.minisig"
    sha256 "4f4f1f79a552e7969280fd0750a68dcd174afe3e5c1df9a0487161f3ab807d89"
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
