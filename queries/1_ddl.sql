-- =====================================================================
-- SIAKAD Early Warning SMA Nusantara
-- Database akademik + deteksi dini siswa berisiko putus sekolah
-- Target: MySQL 8.0+ (InnoDB, utf8mb4)
-- =====================================================================

DROP DATABASE IF EXISTS siakad_early_warning;
CREATE DATABASE siakad_early_warning
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE siakad_early_warning;

-- ---------------------------------------------------------------------
-- 1. SEMESTER
-- ---------------------------------------------------------------------
CREATE TABLE semester (
  semester_id   INT AUTO_INCREMENT PRIMARY KEY,
  tahun_ajaran  VARCHAR(9)  NOT NULL,                  -- contoh: '2024/2025'
  semester      ENUM('Ganjil','Genap') NOT NULL,
  tgl_mulai     DATE NOT NULL,
  tgl_selesai   DATE NOT NULL,
  is_aktif      TINYINT(1) NOT NULL DEFAULT 0,
  UNIQUE KEY uq_semester (tahun_ajaran, semester),
  CONSTRAINT chk_semester_tgl CHECK (tgl_selesai > tgl_mulai)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2. GURU (atasan_id = self reference untuk latihan Self Join)
-- ---------------------------------------------------------------------
CREATE TABLE guru (
  guru_id        INT AUTO_INCREMENT PRIMARY KEY,
  nip            VARCHAR(20)  NOT NULL UNIQUE,
  nama           VARCHAR(100) NOT NULL,
  jenis_kelamin  ENUM('L','P') NOT NULL,
  jabatan        ENUM('Kepala Sekolah','Wakil Kepala','Guru Mapel','Guru BK')
                 NOT NULL DEFAULT 'Guru Mapel',
  atasan_id      INT NULL,
  tgl_masuk      DATE NOT NULL,
  CONSTRAINT fk_guru_atasan
    FOREIGN KEY (atasan_id) REFERENCES guru(guru_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 3. KELAS
-- ---------------------------------------------------------------------
CREATE TABLE kelas (
  kelas_id      INT AUTO_INCREMENT PRIMARY KEY,
  nama_kelas    VARCHAR(20) NOT NULL,                  -- contoh: 'X-IPA-1'
  tingkat       TINYINT NOT NULL,                      -- 10, 11, 12
  jurusan       ENUM('IPA','IPS') NOT NULL,
  tahun_ajaran  VARCHAR(9) NOT NULL,
  wali_guru_id  INT NULL,
  UNIQUE KEY uq_kelas (nama_kelas, tahun_ajaran),
  CONSTRAINT chk_kelas_tingkat CHECK (tingkat IN (10,11,12)),
  CONSTRAINT fk_kelas_wali
    FOREIGN KEY (wali_guru_id) REFERENCES guru(guru_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 4. SISWA
-- ---------------------------------------------------------------------
CREATE TABLE siswa (
  siswa_id       INT AUTO_INCREMENT PRIMARY KEY,
  nis            VARCHAR(12)  NOT NULL UNIQUE,
  nama           VARCHAR(100) NOT NULL,
  jenis_kelamin  ENUM('L','P') NOT NULL,
  tgl_lahir      DATE NOT NULL,
  tgl_masuk      DATE NOT NULL,
  kelas_id       INT NOT NULL,
  status         ENUM('Aktif','Lulus','Pindah','Putus Sekolah')
                 NOT NULL DEFAULT 'Aktif',
  tgl_keluar     DATE NULL,
  KEY idx_siswa_kelas (kelas_id),
  KEY idx_siswa_status (status),
  CONSTRAINT fk_siswa_kelas
    FOREIGN KEY (kelas_id) REFERENCES kelas(kelas_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 5. MATA PELAJARAN
-- ---------------------------------------------------------------------
CREATE TABLE mata_pelajaran (
  mapel_id   INT AUTO_INCREMENT PRIMARY KEY,
  kode       VARCHAR(10)  NOT NULL UNIQUE,
  nama       VARCHAR(80)  NOT NULL,
  kelompok   ENUM('Wajib','Peminatan') NOT NULL DEFAULT 'Wajib',
  kkm        TINYINT NOT NULL DEFAULT 75,
  CONSTRAINT chk_mapel_kkm CHECK (kkm BETWEEN 0 AND 100)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 6. NILAI (tabel fakta utama untuk Window Function, CTE, Rolling Total)
-- ---------------------------------------------------------------------
CREATE TABLE nilai (
  nilai_id     INT AUTO_INCREMENT PRIMARY KEY,
  siswa_id     INT NOT NULL,
  mapel_id     INT NOT NULL,
  semester_id  INT NOT NULL,
  guru_id      INT NOT NULL,
  jenis        ENUM('Tugas','UH','UTS','UAS') NOT NULL,
  skor         DECIMAL(5,2) NOT NULL,
  tgl_input    DATE NOT NULL,
  KEY idx_nilai_siswa_sem (siswa_id, semester_id),
  KEY idx_nilai_mapel (mapel_id),
  KEY idx_nilai_tgl (tgl_input),
  CONSTRAINT chk_nilai_skor CHECK (skor BETWEEN 0 AND 100),
  CONSTRAINT fk_nilai_siswa    FOREIGN KEY (siswa_id)    REFERENCES siswa(siswa_id),
  CONSTRAINT fk_nilai_mapel    FOREIGN KEY (mapel_id)    REFERENCES mata_pelajaran(mapel_id),
  CONSTRAINT fk_nilai_semester FOREIGN KEY (semester_id) REFERENCES semester(semester_id),
  CONSTRAINT fk_nilai_guru     FOREIGN KEY (guru_id)     REFERENCES guru(guru_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 7. ABSENSI
-- ---------------------------------------------------------------------
CREATE TABLE absensi (
  absensi_id  INT AUTO_INCREMENT PRIMARY KEY,
  siswa_id    INT NOT NULL,
  tanggal     DATE NOT NULL,
  status      ENUM('Hadir','Izin','Sakit','Alpha') NOT NULL,
  UNIQUE KEY uq_absensi (siswa_id, tanggal),
  KEY idx_absensi_tgl (tanggal),
  CONSTRAINT fk_absensi_siswa FOREIGN KEY (siswa_id) REFERENCES siswa(siswa_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 8. PEMBAYARAN SPP
-- ---------------------------------------------------------------------
CREATE TABLE pembayaran_spp (
  pembayaran_id   INT AUTO_INCREMENT PRIMARY KEY,
  siswa_id        INT NOT NULL,
  periode         DATE NOT NULL,                       -- tanggal 1 tiap bulan
  jumlah_tagihan  DECIMAL(10,2) NOT NULL,
  jumlah_bayar    DECIMAL(10,2) NOT NULL DEFAULT 0,
  tgl_bayar       DATE NULL,
  status          ENUM('Lunas','Sebagian','Belum') NOT NULL DEFAULT 'Belum',
  UNIQUE KEY uq_spp (siswa_id, periode),
  CONSTRAINT chk_spp_jumlah CHECK (jumlah_tagihan > 0 AND jumlah_bayar >= 0),
  CONSTRAINT fk_spp_siswa FOREIGN KEY (siswa_id) REFERENCES siswa(siswa_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 9. KONSELING BK
-- ---------------------------------------------------------------------
CREATE TABLE konseling_bk (
  konseling_id  INT AUTO_INCREMENT PRIMARY KEY,
  siswa_id      INT NOT NULL,
  guru_id       INT NOT NULL,                          -- guru BK
  tanggal       DATE NOT NULL,
  kategori      ENUM('Akademik','Perilaku','Keluarga','Ekonomi','Pribadi') NOT NULL,
  catatan       VARCHAR(255) NULL,
  KEY idx_bk_siswa (siswa_id),
  CONSTRAINT fk_bk_siswa FOREIGN KEY (siswa_id) REFERENCES siswa(siswa_id),
  CONSTRAINT fk_bk_guru  FOREIGN KEY (guru_id)  REFERENCES guru(guru_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 10. STATUS RISIKO (diisi oleh Stored Procedure / Trigger / Event)
-- ---------------------------------------------------------------------
CREATE TABLE status_risiko (
  risiko_id       INT AUTO_INCREMENT PRIMARY KEY,
  siswa_id        INT NOT NULL,
  semester_id     INT NOT NULL,
  skor_risiko     TINYINT NOT NULL DEFAULT 0,         -- 0 - 100
  level           ENUM('Rendah','Sedang','Tinggi') NOT NULL DEFAULT 'Rendah',
  dihitung_pada   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_risiko (siswa_id, semester_id),
  CONSTRAINT chk_risiko_skor CHECK (skor_risiko BETWEEN 0 AND 100),
  CONSTRAINT fk_risiko_siswa    FOREIGN KEY (siswa_id)    REFERENCES siswa(siswa_id),
  CONSTRAINT fk_risiko_semester FOREIGN KEY (semester_id) REFERENCES semester(semester_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 11. LOG NILAI (audit, diisi oleh Trigger AFTER UPDATE pada nilai)
--     Sengaja tanpa FK agar log tetap ada walau data nilai dihapus.
-- ---------------------------------------------------------------------
CREATE TABLE log_nilai (
  log_id        INT AUTO_INCREMENT PRIMARY KEY,
  nilai_id      INT NOT NULL,
  skor_lama     DECIMAL(5,2) NOT NULL,
  skor_baru     DECIMAL(5,2) NOT NULL,
  diubah_pada   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_log_nilai (nilai_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 12. RAW_SISWA (staging data kotor untuk Project 1: Data Cleaning)
--     Semua kolom VARCHAR agar data berantakan tetap bisa masuk.
-- ---------------------------------------------------------------------
CREATE TABLE raw_siswa (
  raw_id          INT AUTO_INCREMENT PRIMARY KEY,
  nis             VARCHAR(30)  NULL,
  nama            VARCHAR(150) NULL,
  jenis_kelamin   VARCHAR(20)  NULL,                   -- 'L', 'laki-laki', 'Pria', 'p', ...
  tgl_lahir       VARCHAR(30)  NULL,                   -- '2008-03-12', '12/03/2008', ...
  kelas           VARCHAR(50)  NULL,                   -- 'X IPA 1', 'x-ipa-1', ...
  no_hp           VARCHAR(30)  NULL,
  alamat          VARCHAR(255) NULL,
  sumber_data     VARCHAR(30)  NULL                    -- 'excel_tu', 'form_ppdb', ...
) ENGINE=InnoDB;

-- =====================================================================
-- Cek hasil: harus menampilkan 12 tabel
-- =====================================================================
-- SHOW TABLES;