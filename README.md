# Đề tài 43: Hệ thống Điểm danh Lớp học qua Mạng Nội bộ

> **Học phần:** Lập trình Java nâng cao (`AJP20101`)  
> **Khoa:** Công nghệ Thông tin — Trường Đại học Kiến trúc Đà Nẵng (DAU)  
> **Nhóm thực hiện:** Lê Nhật Nam (`2451220077`) & Võ Thị Thu Trinh (`2451220001`) — Lớp `CNTT 24CT1`  
> **Giảng viên hướng dẫn:** TS. Đỗ Phúc Hảo  
> **Nền tảng:** Java 21 LTS (chỉ sử dụng thư viện chuẩn Java SE và JUnit 5 cho kiểm thử tự động)

---

## 1. Giới thiệu bài toán

Hệ thống điểm danh lớp học qua mạng nội bộ hoạt động theo mô hình **Client–Server qua TCP Socket** (cổng mặc định `8888`) trên mạng cục bộ phòng học (LAN / Wi-Fi).

### Các tính năng chính (15 / 15 chức năng F01–F15)
- **Quản lý phiên điểm danh & hẹn giờ tự động (F03, F04):** Mở/đóng phiên điểm danh với thời lượng tùy chỉnh, tự động đóng phiên khi hết hạn bằng `ScheduledExecutorService`, hủy hẹn giờ an toàn khi đóng sớm.
- **Máy chủ TCP đa luồng & Giao thức văn bản UTF-8 (F06, F07, F08):** Xử lý đồng thời nhiều sinh viên bằng bể luồng cố định `ExecutorService` (15 luồng), bộ lệnh văn bản `DIEMDANH`, `STATUS`, `PING` phân tích bằng `switch expression`.
- **Chống trùng mã sinh viên & Chống gửi hộ qua IP (F05, F14):** Ghi nhận nguyên tử bằng `ConcurrentHashMap.newKeySet()` và khóa `1 IP – 1 Mã SV` (chuẩn hóa IPv6 loopback `::1` → `127.0.0.1`).
- **Lưu trữ & Xuất dữ liệu CSV chuẩn UTF-8 (F02, F11):** Nạp danh sách lớp, lưu cấu hình số buổi/số tiết môn học (`data/cau-hinh-mon-hoc.csv`) và xuất bảng kết quả từng buổi ra `data/ket-qua/`.
- **Thống kê Java Streams & Cảnh báo chuyên cần cả kỳ (F09, F10, F15):** Lọc danh sách sinh viên vắng mặt, thống kê tỷ lệ có mặt/vắng từng buổi và tự động quét lịch sử nhiều buổi CSV để cảnh báo sinh viên vắng $\ge 20\%$ tổng số tiết của môn học.
- **Giao diện dòng lệnh & Đóng gói JAR (F12, F13):** Ứng dụng Console tiếng Việt UTF-8 cho Giảng viên (`TeacherConsoleUI`) và Sinh viên (`StudentClient` hỗ trợ cả truyền tham số lẫn nhập tương tác), đóng gói thành 2 tệp JAR độc lập.

---

## 2. Cấu trúc thư mục dự án

```text
Project_Diem_Danh_Lop_Hoc_Qua_Mang_Noi_Bo/
├── data/
│   ├── danh-sach-lop.csv               # Danh sách sinh viên của lớp (UTF-8)
│   ├── cau-hinh-mon-hoc.csv            # Cấu hình tổng số buổi, số tiết/buổi, ngưỡng cảnh báo
│   └── ket-qua/                        # Thư mục lưu kết quả điểm danh từng buổi (.csv)
├── lib/
│   └── junit-platform-console-standalone-1.10.2.jar
├── scripts/
│   └── kiemthu.ps1                     # Kịch bản biên dịch và chạy kiểm thử JUnit 5
├── src/vn/dau/diemdanh/
│   ├── model/                          # Thực thể bất biến (record, enum)
│   │   ├── SinhVien.java
│   │   ├── PhienDiemDanh.java
│   │   ├── LuotDiemDanh.java
│   │   ├── BuoiDiemDanh.java
│   │   ├── CanhBaoChuyenCan.java
│   │   ├── CauHinhMonHoc.java
│   │   ├── TrangThaiPhien.java
│   │   └── TrangThaiDiemDanh.java
│   ├── exception/                      # Phân cấp ngoại lệ nghiệp vụ tự định nghĩa
│   │   ├── DiemDanhException.java
│   │   ├── PhienHetHanException.java
│   │   ├── DaDiemDanhException.java
│   │   ├── SinhVienKhongTonTaiException.java
│   │   ├── IPDaDiemDanhException.java
│   │   └── GiaoThucException.java
│   ├── nghiepvu/                       # Tầng Nghiệp vụ ĐỘC LẬP (không phụ thuộc Mạng/UI)
│   │   ├── KetQua.java                 # sealed interface kết quả nghiệp vụ dùng chung
│   │   ├── PhienManager.java
│   │   ├── ChongGianLanService.java
│   │   ├── ThongKeService.java
│   │   └── DiemDanhService.java
│   ├── luutru/                         # Tầng Đọc/Ghi tệp CSV chuẩn UTF-8
│   │   └── CsvStorageService.java
│   ├── mang/                           # Tầng Mạng TCP Client–Server
│   │   ├── RequestCommand.java
│   │   ├── ProtocolParser.java
│   │   ├── ClientHandler.java
│   │   ├── DiemDanhServer.java
│   │   └── StudentClient.java
│   └── giaodien/                       # Tầng Giao diện điều khiển Console Giảng viên
│       └── TeacherConsoleUI.java
├── test/vn/dau/diemdanh/               # 10 lớp kiểm thử JUnit 5 (56 ca kiểm thử)
│   ├── model/                          # SinhVienTest, PhienDiemDanhTest, LuotDiemDanhTest
│   ├── luutru/                         # CsvStorageServiceTest
│   ├── nghiepvu/                       # PhienManagerTest, DiemDanhServiceTest, ThongKeServiceTest
│   ├── mang/                           # ProtocolParserTest, NetworkIntegrationTest
│   └── giaodien/                       # TeacherConsoleUITest
├── chay-server.bat                     # Script biên dịch và chạy nhanh Máy chủ Giảng viên
├── chay-client.bat                     # Script biên dịch và chạy nhanh Máy khách Sinh viên
├── kiemthu.bat                         # Script chạy toàn bộ 56 ca kiểm thử bằng 1 lệnh
└── README.md
```

---

## 3. Cấu hình dữ liệu CSV

### 3.1. Danh sách lớp (`data/danh-sach-lop.csv`)
```csv
maSV,hoTen,lop
2451220077,Le Nhat Nam,24CT1
2451220001,Vo Thi Thu Trinh,24CT1
```

### 3.2. Cấu hình số buổi & số tiết môn học (`data/cau-hinh-mon-hoc.csv`)
Dùng tự động cho chức năng thống kê chuyên cần cả kỳ (mục `6` trên Teacher Console):
```csv
maMonHoc,tenMonHoc,tongSoBuoi,soTietMoiBuoi,nguongCanhBao
AJP20101,Lap trinh Java nang cao,15,3,20.0
```
- Công thức tính tỷ lệ vắng cả kỳ:
  $$\text{Tỷ lệ vắng (\%)} = \frac{\text{soBuoiVang} \times \text{soTietMoiBuoi}}{\text{tongSoBuoi} \times \text{soTietMoiBuoi}} \times 100$$

---

## 4. Hướng dẫn chạy chương trình

### Cách 1: Chạy nhanh bằng tệp `.bat` (Khuyên dùng)
Các script đã tự động chọn **JDK 21** theo `JAVA_HOME`, cấu hình bảng mã **UTF-8 (`chcp 65001`)** và tự biên dịch bản mã nguồn mới nhất:

- **Terminal 1 — Máy chủ Giảng viên:**
  ```powershell
  .\chay-server.bat
  ```
- **Terminal 2 — Máy khách Sinh viên (chế độ tương tác nhập từng mục):**
  ```powershell
  .\chay-client.bat
  ```
- **Hoặc truyền tham số nhanh cho Sinh viên:**
  ```powershell
  .\chay-client.bat 127.0.0.1 8888 P01 2451220077
  ```

### Cách 2: Biên dịch và chạy thủ công bằng PowerShell (JDK 21)
```powershell
# 1. Biên dịch toàn bộ src/ vào bin/
if (-not (Test-Path bin)) { mkdir bin | Out-Null }
$files = Get-ChildItem -Path src -Recurse -Filter *.java | ForEach-Object { Resolve-Path -Relative $_.FullName }
[System.IO.File]::WriteAllLines('sources.txt', $files, (New-Object System.Text.UTF8Encoding $false))
& "$env:JAVA_HOME\bin\javac.exe" -encoding UTF-8 -d bin "@sources.txt"
Remove-Item sources.txt -Force

# 2. Chạy Server Giảng viên
& "$env:JAVA_HOME\bin\java.exe" "-Dfile.encoding=UTF-8" -cp bin vn.dau.diemdanh.giaodien.TeacherConsoleUI

# 3. Chạy Client Sinh viên (ở cửa sổ Terminal khác)
& "$env:JAVA_HOME\bin\java.exe" "-Dfile.encoding=UTF-8" -cp bin vn.dau.diemdanh.mang.StudentClient 127.0.0.1 8888 P01 2451220077
```

---

## 5. Kiểm thử tự động với JUnit 5

Chạy toàn bộ **10 lớp kiểm thử (56 ca kiểm thử đơn vị và tích hợp mạng)** bằng một lệnh duy nhất:
```powershell
.\kiemthu.bat
```
Hoặc chạy lặp lại 5 lần để kiểm chứng độ ổn định đa luồng:
```powershell
.\kiemthu.bat 5
```

Script tự động xoá `bin/` cũ, biên dịch lại toàn bộ `src/` và `test/` bằng JDK 21, chạy JUnit 5 (`--fail-if-no-tests`), in dòng tổng kết **`ĐẠT`** / **`HỎNG`** và lưu nhật ký kết quả.

---

## 6. Đóng gói và chạy tệp JAR độc lập (F13)

```powershell
# Đóng gói 2 tệp JAR sau khi biên dịch src/ vào bin/
& "$env:JAVA_HOME\bin\jar.exe" --create --file bin\diemdanh-server.jar --main-class vn.dau.diemdanh.giaodien.TeacherConsoleUI -C bin vn
& "$env:JAVA_HOME\bin\jar.exe" --create --file bin\diemdanh-client.jar --main-class vn.dau.diemdanh.mang.StudentClient -C bin vn

# Chạy Server và Client từ tệp JAR bằng JDK 21
& "$env:JAVA_HOME\bin\java.exe" "-Dfile.encoding=UTF-8" -jar bin\diemdanh-server.jar
& "$env:JAVA_HOME\bin\java.exe" "-Dfile.encoding=UTF-8" -jar bin\diemdanh-client.jar
```
