# Đề tài 43: Hệ thống Điểm danh Lớp học qua Mạng Nội bộ

> **Học phần:** Lập trình Java nâng cao (`AJP20101`)  
> **Khoa:** Công nghệ Thông tin — Trường Đại học Kiến trúc Đà Nẵng (DAU)  
> **Nhóm thực hiện:** Lê Nhật Nam (`2451220077`) & Võ Thị Thu Trinh (`2451220001`) — Lớp `CNTT 24CT1`  
> **Giảng viên hướng dẫn:** TS. Đỗ Phúc Hảo  
> **Nền tảng:** Java 21 LTS (chỉ sử dụng thư viện chuẩn Java SE và JUnit 5 cho kiểm thử tự động)

---

## 1. Giới thiệu bài toán & Bảng 15 chức năng (F01–F15)

Hệ thống điểm danh lớp học qua mạng nội bộ hoạt động theo mô hình **Client–Server qua TCP Socket** (cổng mặc định `8888`) trên mạng cục bộ phòng học (LAN / Wi-Fi).

| Mã | Tên chức năng | Phân loại | Kỹ thuật Java 21 chính | Người phụ trách | Trạng thái |
| :--- | :--- | :---: | :--- | :--- | :---: |
| **F01** | Mô hình dữ liệu bất biến & Ngoại lệ tự định nghĩa | Phần lõi | `record`, `enum`, `sealed interface`, Custom Exception | Lê Nhật Nam | Hoàn thành |
| **F02** | Đọc danh sách lớp từ tệp CSV (UTF-8) | Phần lõi | `BufferedReader`, `Files`, `Map`, `try-with-resources` | Lê Nhật Nam | Hoàn thành |
| **F03** | Quản lý vòng đời phiên điểm danh (mở / đóng) | Phần lõi | `volatile`, `synchronized`, `Optional`, `LocalDateTime` | Lê Nhật Nam | Hoàn thành |
| **F04** | Luồng hẹn giờ tự động đóng phiên & hủy khi đóng sớm | Phần lõi | `ScheduledExecutorService`, `ScheduledFuture` | Lê Nhật Nam | Hoàn thành |
| **F05** | Ghi nhận điểm danh & Chống trùng lặp mã sinh viên | Phần lõi | `ConcurrentHashMap.newKeySet()`, `CopyOnWriteArrayList` | Lê Nhật Nam | Hoàn thành |
| **F06** | Giao thức văn bản TCP & Bộ phân tích lệnh | Phần lõi | `switch expression`, `Arrays.stream()`, `GiaoThucException` | Võ Thị Thu Trinh | Hoàn thành |
| **F07** | Máy chủ TCP đa luồng qua bể luồng cố định | Phần lõi | `ServerSocket`, `ExecutorService` (15 luồng), `Runnable` | Võ Thị Thu Trinh | Hoàn thành |
| **F08** | Máy khách TCP phía sinh viên (tham số & tương tác) | Phần lõi | `Socket`, `PrintWriter` (autoFlush), `Scanner`, UTF-8 | Võ Thị Thu Trinh | Hoàn thành |
| **F09** | Tổng hợp danh sách sinh viên vắng mặt | Phải làm | Java Streams API (`filter`, `sorted`, `toList`) | Lê Nhật Nam | Hoàn thành |
| **F10** | Thống kê số lượng & tỷ lệ có mặt / vắng buổi học | Phải làm | Java Streams, `LinkedHashMap`, xử lý biên sĩ số = 0 | Lê Nhật Nam | Hoàn thành |
| **F11** | Xuất bảng kết quả điểm danh buổi học ra tệp CSV | Phải làm | `PrintWriter`, `Files.createDirectories`, UTF-8 | Lê Nhật Nam | Hoàn thành |
| **F12** | Giao diện điều khiển Console Giảng viên (Menu 0–6) | Phải làm | `TeacherConsoleUI`, `BufferedReader`, `PrintStream` | Võ Thị Thu Trinh | Hoàn thành |
| **F13** | Đóng gói tệp JAR độc lập & kịch bản chạy `.bat` | Phải làm | `jar`, `MANIFEST.MF`, `chay-server.bat`, `chay-client.bat` | Cả nhóm | Hoàn thành |
| **F14** | Chống gian lận gửi hộ theo địa chỉ IP (`1 IP – 1 SV`) | Mở rộng | `ConcurrentHashMap.putIfAbsent`, chuẩn hóa IPv6 `::1` | Võ Thị Thu Trinh | Hoàn thành |
| **F15** | Thống kê chuyên cần cả kỳ & Cảnh báo vắng $\ge 20\%$ (theo số buổi & số tiết CSV) | Mở rộng | `Files.list`, Streams, `Comparator`, `cau-hinh-mon-hoc.csv` | Lê Nhật Nam | Hoàn thành |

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
