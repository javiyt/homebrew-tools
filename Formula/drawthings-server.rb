class DrawthingsServer < Formula
  desc "Run the Draw Things gRPC image generation server on demand"
  homepage "https://github.com/drawthingsai/draw-things-community"
  url "https://github.com/drawthingsai/draw-things-community/releases/download/v26.1128.0/gRPCServerCLI-macOS"
  version "26.1128.0"
  sha256 "2f5a7949408ba78d6d0b14106cb5b1b71dae92b11b8aeaec333d824e5974cd10"

  depends_on :macos
  depends_on arch: :arm64

  def install
    libexec.install "gRPCServerCLI-macOS"
    chmod 0755, libexec/"gRPCServerCLI-macOS"
    (bin/"drawthings-server").write <<~EOS
      #!/bin/bash
      set -euo pipefail
      binary="#{libexec}/gRPCServerCLI-macOS"
      if [[ $# -gt 0 ]]; then exec "$binary" "$@"; fi
      base="$HOME/.drawthings"
      umask 077
      mkdir -p "$base/models"
      if [[ ! -e "$base/server.key" ]]; then
        ( set -C; /usr/bin/openssl rand -hex 24 > "$base/server.key" )
      fi
      key=$(cat "$base/server.key")
      [[ -n "$key" ]] || { echo "Missing shared secret" >&2; exit 1; }
      if [[ -f "$base/address" ]]; then
        ip=$(cat "$base/address")
      else
        iface=$(/sbin/route -n get default | /usr/bin/awk '/interface:/{print $2; exit}')
        ip=$(/usr/sbin/ipconfig getifaddr "$iface")
      fi
      case "$ip" in
        10.*|192.168.*|172.1[6-9].*|172.2[0-9].*|172.3[01].*) ;;
        *) echo "Set a private LAN IPv4 in $base/address" >&2; exit 1 ;;
      esac
      echo "Draw Things gRPC $ip:7859"
      exec "$binary" "$base/models" --address "$ip" --port 7859 --name "Mac Studio" --model-browser --shared-secret "$key"
    EOS
    chmod 0755, bin/"drawthings-server"
  end

  service do
    run [opt_bin/"drawthings-server"]
    run_at_load true
    log_path var/"log/drawthings-server.log"
    error_log_path var/"log/drawthings-server.log"
  end

  test do
    assert_match "--model-browser", shell_output("#{bin}/drawthings-server --help")
  end
end
