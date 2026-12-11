# Gunny 9.2 (DDTank 9.2) - repo gộp

Repo này gom toàn bộ server, web, Flash client, tài nguyên, mã nguồn và database của Gunny 9.2 vào **một repo duy nhất**.
Đây là ảnh chụp (snapshot) trạng thái đang chạy được trên máy local ngày 2026-12-11.
Lịch sử commit chi tiết của từng phần vẫn nằm ở các repo gốc bên dưới.

Đọc thêm:

- `AI_HANDOFF.md`: nhật ký kỹ thuật rất chi tiết của các đợt sửa trước (packet, công thức lực chiến, đồng bộ item Zing).
- `docs/README-cu-nhieu-repo.md`: README cũ khi dự án còn chia nhiều repo (ports, GM tool, xử lý sự cố, build launcher).

## Cấu trúc và nguồn gốc

| Thư mục | Nội dung | Repo gốc | Commit |
| :--- | :--- | :--- | :--- |
| `/` | Script triển khai, tools, tài liệu | `ngoclieu1996vn/gunny92-root` | `558ffc6` |
| `WebPortal/` | Web cổng 8888: trang chủ, đăng ký, `play.aspx`, `api.ashx`, `gm.aspx` | `ngoclieu1996vn/gunny92-webportal` | `0747b2c` |
| `Gunny92/Server/` | Bản build chạy được: `center`, `fight`, `road` | `ngoclieu1996vn/gunny92-server` | `f418084` |
| `Gunny92/gameSrc/` | Mã nguồn C# của server | `ngoclieu1996vn/gunny92-gamesrc` | `ecb1aee` |
| `Gunny92/Request/` | Request handler cho Flash (`ServerList.ashx`, `TemplateAlllist.xml`...) | `ngoclieu1996vn/gunny92-request` | `9bad884` |
| `Gunny92/Flash/` | Flash client (`Loading.swf`, `config.xml`) | `ngoclieu1996vn/gunny92-flash` | `e90a98a` |
| `Gunny92/Resource.Server/` | Tài nguyên đồ họa, âm thanh, icon item | `ngoclieu1996vn/gunny92-resource` | `c7fdd22c0` |
| `Gunny92/db/` | Backup SQL Server | `ngoclieu1996vn/gunny92-db` | `0fa54e6` |
| `Gunny92/db/current/` | **Backup database đang chạy trên máy local lúc tạo repo** | (mới) | |
| `Gunny92/launcher_base/` | Mã nguồn Electron launcher Windows | `ngoclieu1996vn/gunny92-launcher` | `6140438` |

So với repo gốc, snapshot này có thêm các thay đổi để chạy local:

- `Gunny92/Flash/config.xml`, `Gunny92/Request/Web.config`, `Gunny92/Server/*/*.config`: đổi IP `221.121.4.241` thành `127.0.0.1:8888`.
- `WebPortal/play.aspx`, `play2.aspx`, `Default.aspx`, `api.ashx` và thư mục `WebPortal/ruffle/`: chơi trong trình duyệt bằng Ruffle (giả lập Flash).
- `start-g92.ps1`, `play.cmd`, `play-flash.cmd`, `play-flash.ps1`, `stop.cmd`, `.iis/applicationhost.config`, `tools/flash/flashplayer.exe`: bộ chạy 1 lệnh trên máy local.

## Tình trạng hiện tại

Đang chạy được trên máy local (Windows 11) với:

- SQL Server 2022 trong Docker (container `g92-sql`, cổng `127.0.0.1:1433`, tài khoản `sa` / `abcd@12344`).
- IIS Express phục vụ web ở `http://127.0.0.1:8888/` (gồm `/flash`, `/res`, `/request`).
- Ba tiến trình game: Center (9302), Fighting (9308), Road (9200).
- `websockify` ở cổng 9300 để Ruffle trong trình duyệt nối được vào socket game 9200.
- Vào game bằng trình duyệt (`play.cmd`) hoặc bằng Adobe Flash Player thật (`play-flash.cmd admin`), Flash Player thật ổn định hơn Ruffle.

Tài khoản đang dùng để test: nhân vật `GMTest` (tài khoản web `admin`, cấp 65).
Server trong `Db_Tank41.dbo.Server_List` là ID 4 "Gà Chọi", IP `127.0.0.1`, cổng 9200.

Đã làm xong (chi tiết trong `AI_HANDOFF.md`):

- Sửa hiển thị Máu/Ma công/Ma kháng trong Túi (gói 67, 164, 619).
- Bỏ mã xác thực trong game (đăng nhập tài khoản và RSA vẫn giữ).
- Đồng bộ danh mục item Zing vào `Request/TemplateAlllist.xml` (23.362 món) và tải thêm 141 icon.
- GM tool `gm.aspx` gửi item qua thư, có kiểm tra template trước khi gửi.

Còn dở hoặc chưa làm:

- **Database và danh mục item lệch nhau.**
  `Request/TemplateAlllist.xml` có 23.362 món, nhưng database trong `Gunny92/db/current/` mới có 19.122 món (`Db_Tank`) và 12.919 món (`Db_Tank41`).
  Đợt đồng bộ trong `AI_HANDOFF.md` đã chạy trên một máy khác và không nằm trong backup này.
  Muốn đồng bộ lại thì chạy `tools/Sync-ZingCatalog.ps1 -SourceXml <xml>` (mặc định chạy thử), rồi thêm `-Apply`, đọc `tools/item-data/README.md` trước.
- Công thức lực chiến ma thuật `MagicPowerV92` chỉ là thử nghiệm, chỉ bật cho người chơi ID 228 qua `Road.Service.exe.config`.
- Gói 74 (xem trang bị người khác) vẫn dùng schema cũ, có thể lỗi hiển thị khi xem người khác.
- Ma thạch, Tu luyện, Thú cưỡi và sát thương phép trong trận chưa có backend đầy đủ.
- Khoảng 233 icon trả về 404 và 305 item chưa xác định được đường dẫn icon.

## Chạy trên máy local (Windows)

Cần cài: Git, Docker Desktop, IIS Express 10, .NET Framework 4.8 và 3.5, Python 3.

```powershell
git clone https://github.com/HuyVu12/gunny92.git
cd gunny92

# 1. SQL Server trong Docker
docker run -d --name g92-sql -p 127.0.0.1:1433:1433 -e ACCEPT_EULA=Y -e MSSQL_SA_PASSWORD=abcd@12344 -e MSSQL_COLLATION=Vietnamese_CI_AS -v g92-sqldata:/var/opt/mssql mcr.microsoft.com/mssql/server:2022-latest

# 2. Khôi phục 5 database từ bản đang chạy (đợi khoảng 20 giây sau bước 1 để SQL khởi động xong)
docker exec g92-sql mkdir -p /var/opt/mssql/backup
foreach ($d in 'Db_Admin','Db_GM','Db_Member','Db_Tank','Db_Tank41') {
  docker cp "Gunny92\db\current\$d.bak" "g92-sql:/var/opt/mssql/backup/$d.bak"
  $files = docker exec g92-sql /opt/mssql-tools18/bin/sqlcmd -S 127.0.0.1 -U sa -P abcd@12344 -C -h -1 -W -Q "SET NOCOUNT ON; RESTORE FILELISTONLY FROM DISK='/var/opt/mssql/backup/$d.bak'" | ForEach-Object { ($_ -split ' ')[0] } | Where-Object { $_ }
  $move = ($files | ForEach-Object -Begin { $i = 0 } { $i++; "MOVE '$_' TO '/var/opt/mssql/data/${d}_$i." + $(if ($i -eq 1) { 'mdf' } else { 'ldf' }) + "'" }) -join ', '
  docker exec g92-sql /opt/mssql-tools18/bin/sqlcmd -S 127.0.0.1 -U sa -P abcd@12344 -C -Q "RESTORE DATABASE [$d] FROM DISK='/var/opt/mssql/backup/$d.bak' WITH REPLACE, $move"
}

# 3. websockify cho Ruffle trong trình duyệt
python -m venv tools\venv
tools\venv\Scripts\pip install websockify

# 4. Chạy tất cả rồi mở game
.\play.cmd
```

`start-g92.ps1` tự sửa đường dẫn tuyệt đối trong `.iis/applicationhost.config` và `Gunny92/Request/Web.config` theo thư mục bạn clone về.
Vì vậy hai file này sẽ hiện là đã thay đổi trong `git status`, đó là bình thường.
Dừng tất cả bằng `stop.cmd`.

Nếu muốn dùng bản database gốc (chưa có thay đổi local) thì dùng các file `.bak` trong `Gunny92/db/`.
`admin.bak` phải giải nén từ `admin.bak.zip` trước vì file gốc lớn hơn 100MB nên không đưa lên GitHub được.

## Đưa lên host (VPS Windows)

Snapshot này đang cấu hình cho `127.0.0.1`.
Các bước dưới đây chưa được chạy thử trên VPS, hãy kiểm tra từng bước.

1. Dùng Windows Server có IIS thật thay cho IIS Express: `setup_iis.ps1` tạo site cổng 8888 và các virtual directory `/flash`, `/res`, `/request`.
   Script này đang trỏ tới `C:\Gunny92`, nên clone repo vào đó hoặc tạo junction `C:\Gunny92` trỏ vào thư mục `Gunny92`.
2. Cài SQL Server (Docker hoặc bản cài thật) và khôi phục database như bước 2 ở trên.
   **Đổi mật khẩu `sa`**, vì `abcd@12344` đã công khai trong repo này, rồi sửa mật khẩu trong các file `*.config` và `restore_dbs.ps1`, `apply_network_config.ps1`.
   Không mở cổng 1433 ra Internet.
3. Đổi mọi `127.0.0.1` thành IP public hoặc domain trong:
   `Gunny92/Flash/config.xml`, `Gunny92/Request/Web.config` (các mục `*URL`, `*IP`), `Gunny92/Server/road/Road.Service.exe.config` (`IP` về `0.0.0.0`), `WebPortal/play*.aspx`,
   và bảng `Db_Tank41.dbo.Server_List` (ID 4).
   `apply_network_config.ps1` làm sẵn phần lớn việc này nhưng đang ghi cứng IP `221.121.4.241`, hãy sửa IP trong script trước khi chạy.
4. Mở firewall cổng 8888 (web), 9200 (game) và 9300 (nếu cho chơi bằng Ruffle qua trình duyệt).
5. Đổi các khóa `LoginKey`, `ChargeKey` trong `Gunny92/Request/Web.config` và `WebPortal/play*.aspx` (phải giống nhau) vì giá trị hiện tại đã công khai.
6. Chạy `start_all_services.ps1` (hoặc `start-g92.ps1` sau khi bỏ phần Docker/IIS Express nếu không dùng).
