#!/usr/bin/env bash
set -euo pipefail

apt-get update
apt-get install -y --no-install-recommends \
  ffmpeg \
  ghostscript \
  imagemagick \
  libarchive-zip-perl \
  libimage-exiftool-perl \
  libunicode-linebreak-perl \
  libreoffice \
  pandoc \
  poppler-utils \
  qpdf \
  tesseract-ocr \
  tesseract-ocr-eng

python -m pip install --no-cache-dir \
  matplotlib \
  openpyxl \
  pandas \
  pdfplumber \
  pillow \
  pypdf \
  python-docx \
  python-pptx

if ! command -v magick >/dev/null 2>&1 && command -v convert >/dev/null 2>&1; then
  cat >/usr/local/bin/magick <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -gt 0 ]; then
  case "$1" in
    animate|compare|composite|conjure|convert|display|identify|import|mogrify|montage|stream)
      subcommand="$1"
      shift
      exec "${subcommand}" "$@"
      ;;
  esac
fi

exec convert "$@"
EOF
  chmod +x /usr/local/bin/magick
fi

apt-get clean
rm -rf /var/lib/apt/lists/*
