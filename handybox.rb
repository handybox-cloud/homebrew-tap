# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.4.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.4.0/handybox-daemon-linux-arm64"
    sha256 "a49587fa9a8252d8a5db4b864541532e46ae564e496cf723b44d287dad296ccf"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.4.0/handybox-daemon-linux-amd64"
    sha256 "7ab113181f8a58b99ca282429809e0157597f0d88c5ae65976001d92dd53d65e"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.4.0/handybox-daemon-linux-amd64.minisig"
    sha256 "f539ae4b25b7f6f6bf188840ec55dd1fc0c2245536896ca1f173236cab3f37ce"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.4.0/handybox-daemon-linux-arm64.minisig"
    sha256 "93537f2c818462467ae344b433b0c035f6052fc559d8e6acf18809d18444af9f"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.4.0/handybox-daemon-helper-linux-amd64"
    sha256 "d514dcc4067a0da3fe9d3b6e262c21dbe05e70bfcffd68d651e4a6cd82734c6a"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.4.0/handybox-daemon-helper-linux-arm64"
    sha256 "628b408717d925948cdac4ac685b1c82ecabe9dc474f890b072f1000e8881fa9"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.4.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "412b625ab83a21e31867a584ea8852d56572311e5612633c73ec9ef3826a1bd2"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.4.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "e2d3af82c6fa3b9a12cecd3974d9516ba0c03f7d54a05f5cf728bbdd77e69a9f"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.4.0/install.sh"
    sha256 "bfb9481f337f9d6ba5ab72a3d98d50099f0e37bd5f0660cf18496e2cfa21db8d"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.4.0/install.sh.minisig"
    sha256 "345c60d379d55b35366a1c73bf97d58c9374c829ec07b6d5b122e6dd5284d11d"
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
