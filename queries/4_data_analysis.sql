-- raw
select * from raw_siswa rs 

-- master
select * from guru 
select * from mata_pelajaran mp 
select * from kelas 
select * from siswa
select * from semester s 


-- transaksi
select * from konseling_bk
select * from absensi
select * from log_nilai
select * from nilai
select * from pembayaran_spp ps 
select * from status_risiko sr 




SELECT * FROM siswa s where siswa_id ='65'
-- ada id sisswa, id guru, kategori, catataan
select kategori, catatan from konseling_bk where catatan <> '' and kategori <> '' and kategori ='Perilaku'
select kategori, catatan from konseling_bk where catatan <> '' and kategori <> '' and kategori ='ekonomi'
select kategori, catatan from konseling_bk where catatan <> '' and kategori <> '' and kategori ='pribadi'
select kategori, catatan from konseling_bk where catatan <> '' and kategori <> '' and kategori ='akademik'
select kategori, catatan from konseling_bk where catatan <> '' and kategori <> '' and kategori ='keluarga'

select  count(*) as 'wew', kategori, kb.siswa_id  from konseling_bk kb 
group by kb.siswa_id, kategori 
order by wew desc

SELECT distinct status
FROM siswa s
WHERE siswa_id='134'

SELECT *
FROM siswa s
WHERE siswa_id IN (
  '2', '6', '14', '25', '30', '32', '34', '35', '47', '48', '49', '50',
  '53', '56', '65', '70', '76', '79', '80', '81', '83', '86', '93', '95',
  '98', '107', '112', '117', '119', '120', '121', '122', '127', '130', '134',
  '141', '147', '151', '153', '156', '158', '160', '168', '172', '174', '175',
  '176', '180'
);



-- 1. filter siswa yang putus sekolah/pindah, sudah selesai
-- 2. filter apakah dia ada di konseling bk
select * from konseling_bk kb where kb.siswa_id in (select siswa_id from siswa s where status <>'Putus Sekolah' and status <> 'Pindah')


-- 3. ambil yang jika lebih dari =>2x

-- edit pake cte biar bisa dapat
with inifilter as (  
  Select 
    -- count(*) as 'total_bk' ,
    siswa_id,
    kategori,
    catatan,
    row_number() over (partition by siswa_id order by siswa_id ) as test,
    count(*) over (partition by siswa_id) as inicount
  from 
    konseling_bk kb 
  where 
    kb.siswa_id in (select siswa_id from siswa s where status <>'Putus Sekolah' and status <> 'Pindah') 
)
select * from inifilter where inicount >2 order by inicount desc

-- 4. mapping kategori
select count(*) as 'rn', kategori from konseling_bk kb
group by kategori 
having count(*)>=1
order by rn desc

-- 5. kasi nilai??? kapan early warning dll, liat di jurnal


-- 6. report