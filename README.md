# Vulcan Augmetics — Bộ cài phần mềm R&D

Trang phát hành các phần mềm nội bộ của bộ phận R&D Vulcan Augmetics. Tải bộ cài mới nhất ở mục
**[Releases](https://github.com/TanPhan97/vulcan-releases/releases)**: mỗi phần mềm có một file `…-Setup-<phiên bản>.exe`.

| Phần mềm | Dùng để | Cần thêm |
|---|---|---|
| **Vulcan Launcher** | Mở, cài, cập nhật và gỡ các phần mềm dưới đây trong một cửa sổ. **Nên cài đầu tiên** | WebView2 |
| **Vulcan FEA** | Phân tích FEA tuyến tính (tĩnh, dao động riêng, mất ổn định, nhiệt), cụm lắp ráp, báo cáo PDF | — |
| **Vulcan Instruct** | Soạn Manufacturing Working Instruction từ STEP, xuất PDF/PPTX | WebView2 |
| **Vulcan Plastic** | Rà soát DFM chi tiết nhựa (độ dày thành, góc thoát khuôn, undercut, so sánh revision) | — |
| **Vulcan Studio** | Render ảnh/video sản phẩm từ STEP/SolidWorks | WebView2, [Blender 5.x](https://www.blender.org/download/) |
| **Vulcan Diagram** | Vẽ sơ đồ quy trình, xuất lệnh chuẩn cho AI | WebView2 |
| **Vulcan Promap** | Lập cấu trúc sản phẩm / cây BOM từ STEP hoặc SolidWorks, xuất BOM XLSX/PDF và STEP | WebView2 |
| **Vulcan Cad** | Vẽ CAD 2D/3D kiểu AutoCAD, đọc/ghi DWG và DXF ([ghi công và giấy phép](#vulcan-cad)) | — |
| **Vulcan Gear** | Thiết kế bánh răng, puli đai răng, đĩa xích, then hoa: xem 3D, kiểm bền, bản vẽ, thuyết minh Word, dựng part/assembly trong SOLIDWORKS | WebView2; SOLIDWORKS 2026 trở lên nếu muốn dựng mô hình hoặc xuất DWG/STEP |
| **Vulcan CAM** | Lập trình gia công phay, tiện, cắt dây: nhập CAD hoặc vẽ, mô phỏng theo chương trình NC, xuất NC và phiếu gá. Post **chưa chạy thử trên máy thật**: kiểm tra chương trình trước khi cắt | WebView2 |
| **Vulcan PDM** | Quản lý version và revision file SOLIDWORKS: vault trên máy, check-out/check-in, upload lên Google Drive | WebView2; Google Drive for desktop nếu muốn upload; SOLIDWORKS nếu muốn xuất PDF/STEP, đổi tên, nhân bản |
| **Vulcan Vision** | Đo chi tiết cơ khí từ ảnh, video, STL kèm bằng chứng từng số đo ([ghi công và giấy phép](#vulcan-vision)) | — |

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

**Vulcan Cad** hỏi ngay khi tải xong: bấm **Restart to Update** thì phần mềm đóng (có hỏi lưu bản vẽ), cài bản mới rồi tự mở lại.

Bản cũ hơn **Vulcan Promap** 0.5.0 và **Vulcan Cad** 0.24.0, và mọi bản **Vulcan PDM**, **Vulcan Vision**, chưa tự cập nhật: dùng **Vulcan Launcher**,
hoặc đóng phần mềm, tải bộ cài mới rồi cài đè lên.

Tắt kiểm tra cập nhật: đặt biến môi trường `VULCAN_NO_UPDATE=1`.

## Dùng với Claude (MCP)

Vulcan Instruct, Plastic, Studio, Gear và Promap (từ 0.4.0, `vulcan-promap-cli.exe`) có MCP server chạy thẳng từ bản đã cài. Thêm vào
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

## Vulcan Cad

Vulcan Cad phát triển từ [CADCraft](https://github.com/storytold/cadcraft) (giấy phép MIT hoặc Apache-2.0). Giấy phép và
phần ghi công đi kèm trong thư mục cài đặt: `LICENSE-MIT`, `LICENSE-APACHE`, `NOTICE`, `ATTRIBUTION.md`, `licenses\`.

## Vulcan Vision

Vulcan Vision phát triển từ [Argoptes](https://github.com/qbaolai/Argoptes) của qbaolai và dùng giấy phép **GPL-3.0-only**. Mã nguồn:
file `VulcanVision-Source-<phiên bản>.zip` cạnh bộ cài trong từng bản phát hành, và
[TanPhan97/Vulcan-Vision](https://github.com/TanPhan97/Vulcan-Vision). Giấy phép đi kèm trong thư mục cài đặt: `LICENSE`, `notices\`.

## Dành cho người phát hành

`latest.json` là danh sách bản mới nhất mà phần mềm đã cài đọc khi khởi động. Không sửa tay. Phát hành
bằng script (cần `gh` đã đăng nhập, Inno Setup 6, môi trường build của từng dự án):

```powershell
# 1. Tăng version trong dự án (pyproject.toml + __init__.py; Cad: Cargo.toml + Cargo.lock), commit, push
# 2. Build + đưa bộ cài lên Releases + cập nhật latest.json + gắn tag v<version> (Cad: vulcan-v<version>) cho repo nguồn
powershell -ExecutionPolicy Bypass -File publish.ps1 -App studio -Notes "Thêm vật liệu mới, sửa lỗi render"
```

`-App`: `fea`, `instruct`, `plastic`, `studio`, `diagram`, `promap`, `cad` (cần Rust), `gear`, `cam`, `pdm`, `launcher`, `vision` (tự đính kèm mã nguồn). `-SkipBuild` dùng bộ cài đã build sẵn trong `dist\`.
