# FCode

Điều khiển các trợ lý lập trình (omp, Claude Code, Codex) đang chạy trên một máy Linux của bạn, ngay từ iPhone: trò chuyện, trả lời y/n, xem hạn mức. Mỗi trợ lý chạy trong một phiên tmux nên vẫn sống khi bạn khóa điện thoại, và bạn vào lại đúng phiên đó từ laptop.

Gồm ba phần: máy chủ nhỏ chạy trên máy Linux ("box"), app iPhone, và lệnh `fcode` cho laptop Windows (tùy chọn).

## Cài đặt

1. **Máy chủ**, trên box (cần Node 22, tmux và thư mục `/data/home` mà bạn ghi được):
   ```sh
   git clone https://github.com/lkquoc2101/fcoding.git && cd fcoding && bash install.sh
   ```
2. **Địa chỉ HTTPS**: dùng Caddy (hoặc tương tự) chuyển tên miền của bạn vào cổng 7681 của box. Mở địa chỉ đó thấy `fcoding ok` là được.
3. **App iPhone**: tải `fcode.ipa` ở mục Releases, cài bằng Sideloadly.
4. **Ghép iPhone**: trên box chạy `fcode-pair "iPhone của tôi"`, rồi nhập địa chỉ và mã 6 số vào app.
5. **Laptop Windows** (tùy chọn), trong PowerShell:
   ```powershell
   irm https://raw.githubusercontent.com/lkquoc2101/fcoding/main/laptop/install.ps1 | iex
   ```

Cập nhật máy chủ: `git pull` rồi chạy lại `bash install.sh`.

## Kiểm tra

```sh
node --test test/server.test.mjs    # không cần tmux
node --test test/fcode-add.test.mjs
bash test/tmux-integration.sh       # cần tmux thật
```

GitHub Actions dựng app iOS và đăng `fcode.ipa` lên Releases.

## Tài liệu

- [docs/HUONG-DAN.md](docs/HUONG-DAN.md): hướng dẫn đầy đủ, dùng hằng ngày, bảo mật, lỗi thường gặp.
- [ios/README.md](ios/README.md): dùng và dựng app iPhone.
- [box/README.md](box/README.md): các dịch vụ và lệnh trên box.
- [CONTRACT.md](CONTRACT.md): hợp đồng giữa máy chủ và app.
