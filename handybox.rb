# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.19.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.19.0/handybox-daemon-linux-arm64"
    sha256 "1d5bf5261a94d50b5a0e1be862afd0b702d08f5306d029c52cd2221bd696b66b"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.19.0/handybox-daemon-linux-amd64"
    sha256 "52fac767e156084952f5da2083d4d69e8ea403253b058c987524b6977c879360"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.19.0/handybox-daemon-linux-amd64.minisig"
    sha256 "57cec7b0fac7c5b33b3a346f28cb28051405f5501224f2a6bef7d0e223b2348d"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.19.0/handybox-daemon-linux-arm64.minisig"
    sha256 "600ab44a9a64fa0944a67165f6c7136fb34b93bbbf28ac95888cd82c1632f78f"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.19.0/handybox-daemon-helper-linux-amd64"
    sha256 "c75502a8efe691aecdd9e9fd5528ea5b59354f1ad4abec21bf69331af7078c2f"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.19.0/handybox-daemon-helper-linux-arm64"
    sha256 "450ce40948bf49b3a5faa1628c93d4193b9568dbd890a0ffe0ea8af3f1f2ec42"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.19.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "11f93fb03b5f84b3a77c55f56aa29259504b8f7a278f95daed088e1fbc73cbaa"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.19.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "08a3d192cd5f4fd9da87a8b055af91cee6b2ef4efe955a16638c3d1ccf2b553b"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.19.0/install.sh"
    sha256 "749184ed3f03bb5039be1990c5873895d7758cf2944cd8c2e2136e8c8b33c488"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.19.0/install.sh.minisig"
    sha256 "7b720e3798afba819e485952e47613894ba05733334767352c7d6fa6342fafa3"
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
