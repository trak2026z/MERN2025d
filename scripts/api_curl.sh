#!/usr/bin/env bash
# api_curl.sh — helper script to call backend API (list, upload, download, delete)
# Usage: ./scripts/api_curl.sh <command> [args]
# Commands:
#   list                 - GET list of single files
#   upload <file-path>   - Upload single file (form field name: file)
#   download <file-path> <out-file> - Download a file by server file path (e.g. uploads/...) to local out-file
#   delete <id>          - DELETE file by id
#   info                 - show backend base URL

#./scripts/api_curl.sh list
#./scripts/api_curl.sh upload ./scripts/file1.JPG
#./scripts/api_curl.sh delete 690e1637c60937ef345395ab


set -euo pipefail

# Customize if needed
BACKEND_URL=${BACKEND_URL:-"http://localhost:5000"}
API_BASE="$BACKEND_URL/api"

print_help() {
  sed -n '1,120p' "$0"
}

cmd_list() {
  echo "GET $API_BASE/getSingleFiles"
  curl -sS "$API_BASE/getSingleFiles" | jq || curl -sS "$API_BASE/getSingleFiles"
}

cmd_upload() {
  local file_path="$1"
  if [ ! -f "$file_path" ]; then
    echo "File not found: $file_path" >&2
    return 2
  fi
  echo "POST $API_BASE/singleFile (form field: file)"
  curl -i -X POST "$API_BASE/singleFile" \
    -H "Accept: application/json" \
    -F "file=@${file_path}" \
    | tee /dev/stderr | (jq '.' || cat)
}

cmd_download() {
  local server_path="$1"
  local out_file="$2"
  if [ -z "$server_path" ] || [ -z "$out_file" ]; then
    echo "download requires two args: <server-path> <out-file>" >&2
    return 2
  fi
  # server_path may be like uploads/..., so construct full URL
  local url="$BACKEND_URL/$server_path"
  echo "GET $url -> $out_file"
  curl -sS "$url" -o "$out_file"
  echo "Saved to $out_file"
}

cmd_delete() {
  local id="$1"
  if [ -z "$id" ]; then
    echo "delete requires an id" >&2
    return 2
  fi
  echo "DELETE $API_BASE/$id"
  curl -i -X DELETE "$API_BASE/$id"
}

cmd_info() {
  echo "BACKEND_URL=$BACKEND_URL"
  echo "API endpoints:"
  echo "  LIST:    $API_BASE/getSingleFiles"
  echo "  UPLOAD:  $API_BASE/singleFile (multipart form field name 'file')"
  echo "  DELETE:  $API_BASE/<id>"
}

main() {
  if [ $# -lt 1 ]; then
    print_help
    exit 1
  fi

  case "$1" in
    help|--help|-h)
      print_help
      ;;
    list)
      cmd_list
      ;;
    upload)
      if [ $# -ne 2 ]; then
        echo "Usage: $0 upload <file-path>" >&2
        exit 2
      fi
      cmd_upload "$2"
      ;;
    download)
      if [ $# -ne 3 ]; then
        echo "Usage: $0 download <server-path> <out-file>" >&2
        echo "Example: $0 download uploads/abc.jpg ./abc.jpg" >&2
        exit 2
      fi
      cmd_download "$2" "$3"
      ;;
    delete)
      if [ $# -ne 2 ]; then
        echo "Usage: $0 delete <id>" >&2
        exit 2
      fi
      cmd_delete "$2"
      ;;
    info)
      cmd_info
      ;;
    *)
      echo "Unknown command: $1" >&2
      print_help
      exit 2
      ;;
  esac
}

main "$@"
