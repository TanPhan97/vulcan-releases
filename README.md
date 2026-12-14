# Vulcan Augmetics — Bộ cài phần mềm R&D

Trang phát hành các phần mềm nội bộ của bộ phận R&D Vulcan Augmetics. Tải bộ cài mới nhất ở mục
**[Releases](https://github.com/TanPhan97/vulcan-releases/releases)**: mỗi phần mềm có một file `…-Setup-<phiên bản>.exe`.

| Phần mềm | Dùng để | Cần thêm |
|---|---|---|
| **Vulcan FEA** | Phân tích FEA tuyến tính (tĩnh, dao động riêng, mất ổn định, nhiệt), cụm lắp ráp, báo cáo PDF | — |
| **Vulcan Instruct** | Soạn Manufacturing Working Instruction từ STEP, xuất PDF/PPTX | WebView2 |
| **Vulcan Plastic** | Rà soát DFM chi tiết nhựa (độ dày thành, góc thoát khuôn, undercut, so sánh revision) | — |
| **Vulcan Studio** | Render ảnh/video sản phẩm từ STEP/SolidWorks | WebView2, [Blender 5.x](https://www.blender.org/download/) |
| **Vulcan Diagram** | Vẽ sơ đồ quy trình, xuất lệnh chuẩn cho AI | WebView2 |

Yêu cầu chung: Windows 10/11 64-bit. WebView2 có sẵn trên Windows 11 (Windows 10 tải
[tại đây](https://developer.microsoft.com/microsoft-edge/webview2/) nếu bộ cài báo thiếu).

## Cài đặt

1. Tải `…-Setup-<phiên bản>.exe` ở mục Releases rồi chạy.
2. Nếu Windows hiện **"Windows protected your PC"** (bộ cài chưa ký số): bấm **More info → Run anyway**.
3. Chọn **Chỉ cài cho tôi** (không cần quyền admin), bấm Tiếp đến hết.

Gỡ cài đặt: **Settings → Apps → Installed apps**. Dự án và cài đặt của bạn được giữ lại.

## Cập nhật

Phần mềm tự kiểm tra bản mới mỗi lần mở (cần Internet). Khi có bản mới, phần mềm tải về nền,
kiểm tra toàn vẹn (sha256) rồi hỏi **"Cài bản mới khi bạn đóng phần mềm?"**. Chọn **Yes**: khi bạn
đóng phần mềm, bộ cài tự chạy và cài đè lên bản cũ. Chọn **No**: lần mở sau sẽ hỏi lại.

Tắt kiểm tra cập nhật: đặt biến môi trường `VULCAN_NO_UPDATE=1`.

## Dùng với Claude (MCP)

Vulcan Instruct, Plastic và Studio có MCP server chạy thẳng từ bản đã cài. Thêm vào
`claude_desktop_config.json` (đổi đường dẫn theo nơi cài, mặc định `%LOCALAPPDATA%\Programs\<tên phần mềm>`):

```json
{
  "mcpServers": {
    "vulcan-studio": {
      "command": "C:\\Users\\<bạn>\\AppData\\Local\\Programs\\Vulcan Studio\\vulcan-studio-cli.exe",
      "args": ["mcp"]
    }
  }
}
```

## Dành cho người phát hành

`latest.json` là danh sách bản mới nhất mà phần mềm đã cài đọc khi khởi động. Không sửa tay. Phát hành
bằng script (cần `gh` đã đăng nhập, Inno Setup 6, môi trường build của từng dự án):

```powershell
# 1. Tăng version trong dự án (pyproject.toml + __init__.py), commit, push
# 2. Build + đưa bộ cài lên Releases + cập nhật latest.json + gắn tag v<version> cho repo nguồn
powershell -ExecutionPolicy Bypass -File publish.ps1 -App studio -Notes "Thêm vật liệu mới, sửa lỗi render"
```

`-App`: `fea`, `instruct`, `plastic`, `studio`, `diagram`. `-SkipBuild` dùng bộ cài đã build sẵn trong `dist\`.
