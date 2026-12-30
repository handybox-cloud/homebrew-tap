# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.17.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.17.0/handybox-daemon-linux-arm64"
    sha256 "39cee73aeca8718fd77f01deaa206d955250a36e7db6a9335bfbdb81df7b74ba"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.17.0/handybox-daemon-linux-amd64"
    sha256 "e457e043693d3076a1eb01e83c471b2e9f1d558ce06fef6eb943cf8594ffee40"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.17.0/handybox-daemon-linux-amd64.minisig"
    sha256 "f51510ab5297d858bf1ac6427f9d76c4b5a274cc67920aa4812a586076a70c6b"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.17.0/handybox-daemon-linux-arm64.minisig"
    sha256 "b594fb567b04be30601526256551a5ccdfcdb7efb24e6a678d2844c855372815"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.17.0/handybox-daemon-helper-linux-amd64"
    sha256 "cfd78017cd6218f8d3b4e577893d474c3950d4f07ba9f2d9ff39bd7d521f80e8"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.17.0/handybox-daemon-helper-linux-arm64"
    sha256 "3b608838579c6f4a3d6f2352892ad27204c9f197c7ee93b7aa9eb6f7dc5b9fd6"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.17.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "bd5788d3589729a69f7fb1162d1ba8817794ce44a3130c4032d8abe648f84ef8"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.17.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "ccb9957698047dd25e6f7414cae365763c534ab5c81d4a27107b6128b733e3f1"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.17.0/install.sh"
    sha256 "9aa299fe31a44cb60490463ca6829c1df844aca205532708b215bcb93fa964b0"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.17.0/install.sh.minisig"
    sha256 "3520a726ca1e3db84e75be920309dd9a79e68d02eac0f8dc6c4d2844948e5582"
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
