package vn.dau.diemdanh.model;

import java.util.Objects;

/**
 * Cấu hình số buổi học và số tiết mỗi buổi của môn học (lưu trữ bằng tệp CSV).
 * Áp dụng kỹ thuật: record (Ch6).
 */
public record CauHinhMonHoc(
        String maMonHoc,
        String tenMonHoc,
        int tongSoBuoi,
        int soTietMoiBuoi,
        double nguongCanhBao
) {
    public CauHinhMonHoc {
        Objects.requireNonNull(maMonHoc, "Mã môn học không được null");
        Objects.requireNonNull(tenMonHoc, "Tên môn học không được null");

        maMonHoc = maMonHoc.strip();
        tenMonHoc = tenMonHoc.strip();

        if (maMonHoc.isEmpty()) {
            throw new IllegalArgumentException("Mã môn học không được để trống");
        }
        if (tenMonHoc.isEmpty()) {
            throw new IllegalArgumentException("Tên môn học không được để trống");
        }
        if (tongSoBuoi <= 0) {
            throw new IllegalArgumentException("Tổng số buổi học phải lớn hơn 0");
        }
        if (soTietMoiBuoi <= 0) {
            throw new IllegalArgumentException("Số tiết mỗi buổi phải lớn hơn 0");
        }
        if (nguongCanhBao <= 0 || nguongCanhBao > 100) {
            throw new IllegalArgumentException("Ngưỡng cảnh báo phải nằm trong khoảng (0, 100]");
        }
    }

    public int tongSoTiet() {
        return tongSoBuoi * soTietMoiBuoi;
    }
}
