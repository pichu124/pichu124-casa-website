#!/usr/bin/env bash
# Áp dụng tệp mẫu deploy/casa-website.caddy lên /etc/caddy/sites/casa-website.caddy,
# GIỮ NGUYÊN dòng tên miền và các dòng mật khẩu (mã băm) đang dùng trên máy.
# Cách chạy (bằng user có sudo):
#   sudo bash /opt/casa-website/src/deploy/cap-nhat-caddy.sh
# Đổi sang dòng tên miền trong tệp mẫu (ví dụ thêm moi.casadeibambini.edu.vn), vẫn giữ mật khẩu:
#   sudo bash /opt/casa-website/src/deploy/cap-nhat-caddy.sh --doi-ten-mien
#   Kịch bản từ chối nếu tên miền mới chưa trỏ về cùng IP với tên miền bản thử đang chạy.
# Bỏ mật khẩu xem bản thử (giữ noindex; mã băm mật khẩu được giữ lại dạng chú thích để bật lại):
#   sudo bash /opt/casa-website/src/deploy/cap-nhat-caddy.sh --bo-mat-khau
# Bật lại mật khẩu cũ:
#   sudo bash /opt/casa-website/src/deploy/cap-nhat-caddy.sh --bat-mat-khau
# Các tuỳ chọn dùng chung được, ví dụ: --doi-ten-mien --bo-mat-khau. Trạng thái "không mật khẩu" được nhớ
# (tệp /etc/caddy/casa-website/khong-mat-khau), các lần chạy sau giữ nguyên cho tới khi --bat-mat-khau.
# Cấu hình mới sai thì tự khôi phục bản cũ; khối của app casa-mamnon không bị đụng tới.
# Kịch bản cũng chép bảng chuyển hướng URL cũ vào /etc/caddy/casa-website/redirects.caddy
# (thư mục riêng, KHÔNG đặt trong /etc/caddy/sites/ vì Caddyfile nạp mọi tệp ở đó như một site).
set -euo pipefail

MAU="/opt/casa-website/src/deploy/casa-website.caddy"
TEP="/etc/caddy/sites/casa-website.caddy"
CADDYFILE="/etc/caddy/Caddyfile"
REDIR_MAU="/opt/casa-website/src/deploy/redirects.caddy"
REDIR="/etc/caddy/casa-website/redirects.caddy"
GOC_WEB="/var/www/casa-website"
KHONG_MK="/etc/caddy/casa-website/khong-mat-khau"

DOI_TEN_MIEN=0; DOI_MK=""
for thamso in "$@"; do
  case "$thamso" in
    --doi-ten-mien) DOI_TEN_MIEN=1 ;;
    --bo-mat-khau) DOI_MK="bo" ;;
    --bat-mat-khau) DOI_MK="bat" ;;
    *) echo "✘ Tham số lạ: $thamso (chỉ nhận --doi-ten-mien, --bo-mat-khau, --bat-mat-khau)"; exit 1 ;;
  esac
done
[ "$(id -u)" -eq 0 ] || { echo "✘ Cần chạy bằng sudo: sudo bash $0"; exit 1; }
[ -f "$TEP" ] || { echo "✘ Không thấy $TEP. Làm Bước 5 trong docs/TRIEN-KHAI.md trước."; exit 1; }
[ -f "$MAU" ] || { echo "✘ Không thấy tệp mẫu $MAU. Chạy lệnh cập nhật bản thử trước."; exit 1; }
[ -f "$REDIR_MAU" ] || { echo "✘ Không thấy $REDIR_MAU. Chạy lệnh cập nhật bản thử trước."; exit 1; }

# Bản thử đọc thư mục "xem-truoc" (từ 23/11/2026). Máy cài trước ngày đó chưa có: tạo, trỏ cùng bản với "current".
if [ ! -e "${GOC_WEB}/xem-truoc" ]; then
  [ -L "${GOC_WEB}/current" ] || { echo "✘ Không thấy ${GOC_WEB}/current. Chạy lệnh cập nhật bản thử trước."; exit 1; }
  ln -sfn "$(readlink "${GOC_WEB}/current")" "${GOC_WEB}/xem-truoc"
  chown -h casa-website:casa-website "${GOC_WEB}/xem-truoc"
  echo "ℹ Đã tạo ${GOC_WEB}/xem-truoc (cùng bản với current)."
fi

# Bảng chuyển hướng: chép vào chỗ riêng; giữ bản cũ để khôi phục nếu cấu hình mới sai
install -d -m 755 "$(dirname "$REDIR")"
CO_REDIR_CU=0
if [ -f "$REDIR" ]; then cp -a "$REDIR" "${REDIR}.bak"; CO_REDIR_CU=1; fi
install -m 644 "$REDIR_MAU" "$REDIR"

# Dòng tên miền đang dùng: dòng đầu tiên không thụt lề, không phải chú thích, kết thúc bằng "{"
DIA_CHI="$(grep -m1 -E '^[^[:space:]#].*\{[[:space:]]*$' "$TEP" || true)"
DIA_CHI_MAU="$(grep -m1 -E '^[^[:space:]#].*\{[[:space:]]*$' "$MAU" || true)"
# Các dòng mật khẩu: "<tên> <mã băm bcrypt>", kể cả khi đang tắt (dòng có "#" ở đầu)
MAT_KHAU="$(grep -E '^#?[[:space:]]+[A-Za-z0-9._-]+[[:space:]]+\$2[aby]\$' "$TEP" | sed 's/^#//' || true)"
[ -n "$DIA_CHI" ] && [ -n "$DIA_CHI_MAU" ] || { echo "✘ Không đọc được dòng tên miền. Chưa đổi gì."; exit 1; }
[ -n "$MAT_KHAU" ] || { echo "✘ Không thấy dòng mật khẩu nào trong $TEP. Chưa đổi gì."; exit 1; }

# --doi-ten-mien: dùng dòng tên miền của tệp mẫu. Trước đó kiểm tra mọi tên miền trong dòng mẫu
# đã trỏ về cùng IP với tên miền đang chạy (nếu chưa, Caddy không cấp được HTTPS cho tên mới).
if [ "$DOI_TEN_MIEN" = 1 ]; then
  ip_cua() { getent ahostsv4 "$1" | awk 'NR==1 {print $1}'; }
  CU_DAU="$(echo "${DIA_CHI%\{*}" | tr ',' ' ' | awk '{print $1}')"
  IP_VPS="$(ip_cua "$CU_DAU")"
  [ -n "$IP_VPS" ] || { echo "✘ Không tra được IP của $CU_DAU. Chưa đổi gì."; exit 1; }
  for ten in $(echo "${DIA_CHI_MAU%\{*}" | tr ',' ' '); do
    ip="$(ip_cua "$ten")"
    if [ "$ip" != "$IP_VPS" ]; then
      echo "✘ $ten đang trỏ về '${ip:-chưa có}', chưa phải $IP_VPS. Thêm bản ghi A trên trang quản lý DNS,"
      echo "  chờ vài phút (kiểm bằng: getent hosts $ten) rồi chạy lại. Chưa đổi gì."
      exit 1
    fi
    echo "  ✔ $ten → $ip"
  done
  DIA_CHI="$DIA_CHI_MAU"
fi

# Trạng thái mật khẩu muốn có; chỉ ghi nhớ (tệp KHONG_MK) sau khi Caddy nạp cấu hình mới thành công
TAT_MK=0; [ -f "$KHONG_MK" ] && TAT_MK=1
case "$DOI_MK" in bo) TAT_MK=1 ;; bat) TAT_MK=0 ;; esac
nho_trang_thai() { if [ "$TAT_MK" = 1 ]; then touch "$KHONG_MK"; else rm -f "$KHONG_MK"; fi; }

TAM="$(mktemp)"; trap 'rm -f "$TAM"' EXIT
DIA_CHI="$DIA_CHI" DIA_CHI_MAU="$DIA_CHI_MAU" MAT_KHAU="$MAT_KHAU" TAT_MK="$TAT_MK" awk '
  # Khi tắt mật khẩu: cả khối basic_auth thành chú thích (giữ mã băm để bật lại)
  function ra(dong) { if (trong_khoi && ENVIRON["TAT_MK"] == "1") { gsub(/\n/, "\n#", dong); print "#" dong } else print dong }
  $0 == ENVIRON["DIA_CHI_MAU"] && !da_thay_dia_chi { print ENVIRON["DIA_CHI"]; da_thay_dia_chi = 1; next }
  $1 == "basic_auth" && $2 == "{" { trong_khoi = 1; ra($0); next }
  $1 !~ /^#/ && $2 == "MA_BAM_MAT_KHAU" { ra(ENVIRON["MAT_KHAU"]); da_thay_mk++; next }
  trong_khoi && $1 == "}" { ra($0); trong_khoi = 0; next }
  { print }
  END { if (!da_thay_dia_chi || da_thay_mk != 1) exit 3 }
' "$MAU" > "$TAM" || { echo "✘ Tệp mẫu không đúng dạng. Chưa đổi gì."; exit 1; }

if cmp -s "$TAM" "$TEP" && [ "$CO_REDIR_CU" = 1 ] && cmp -s "$REDIR" "${REDIR}.bak"; then
  nho_trang_thai; echo "✔ Cấu hình Caddy đã là bản mới nhất, không cần đổi."; exit 0
fi

cp -a "$TEP" "${TEP}.bak"
cat "$TAM" > "$TEP"
if ! caddy validate --config "$CADDYFILE" --adapter caddyfile >/dev/null 2>&1; then
  cat "${TEP}.bak" > "$TEP"
  if [ "$CO_REDIR_CU" = 1 ]; then cp -a "${REDIR}.bak" "$REDIR"; fi
  echo "✘ Cấu hình mới không hợp lệ, đã khôi phục bản cũ. Website vẫn chạy như trước."
  echo "  Xem lỗi: sudo caddy validate --config $CADDYFILE --adapter caddyfile"
  exit 1
fi
systemctl reload caddy
nho_trang_thai
if [ "$TAT_MK" = 1 ]; then
  echo "✔ Đã áp dụng cấu hình Caddy mới (tên miền: ${DIA_CHI%\{*}; KHÔNG cần mật khẩu, vẫn chặn Google lập chỉ mục)."
  echo "  Bật lại mật khẩu cũ: sudo bash $0 --bat-mat-khau"
else
  echo "✔ Đã áp dụng cấu hình Caddy mới (tên miền: ${DIA_CHI%\{*}; có mật khẩu xem, giữ mật khẩu cũ)."
fi
[ "$DOI_TEN_MIEN" = 1 ] && echo "  Caddy tự xin HTTPS cho tên mới trong khoảng 1 phút; mở thử bằng trình duyệt."
echo "  Bản trước khi đổi: ${TEP}.bak"
