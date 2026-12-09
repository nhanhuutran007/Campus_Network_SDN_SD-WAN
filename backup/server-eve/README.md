# Sao lưu server EVE-NG (09/12/2026)

Bản chụp những gì cần để dựng lại lab khi VM EVE-NG bị xoá hoặc hỏng.

| Mục | Giá trị |
|---|---|
| VM | `EVE-NG SDWAN_LAB` trên ESXi 10.215.26.20 (48 vCPU, 192 GB RAM) |
| IP quản trị | `10.215.27.150/23`, gateway `10.215.26.1` (đổi từ 10.215.26.50 ngày 09/12/2026 vì trùng IP) |
| EVE-NG | 6.2.0-4, Ubuntu 22.04, hostname `eve-ng`, tenant 0 |
| Lab | `/opt/unetlab/labs/TranHuuNhan-PKT/Campus Network SDN SD-WAN.unl` |
| Thư mục node | `/opt/unetlab/tmp/0/ecf7c5b8-8c91-4616-953e-10b367b388e6/` |

## Nội dung

| Đường dẫn | Là gì |
|---|---|
| `Campus Network SDN SD-WAN.unl` | File lab (topology, cấu hình nhúng), trùng md5 với bản ở gốc repo |
| `lab-config/<id>/` | Thư mục cấu hình đi kèm lab (`/opt/unetlab/labs/TranHuuNhan-PKT/Campus Network SDN SD-WAN/`) |
| `node-state/<id>/` | Trạng thái nhỏ của từng node: `nvram_*`, `vlan.dat-*` (IOL), `startup-config`, `startup.vpc`, `NETMAP`, `wrapper.txt` |
| `system/images-md5.txt`, `images-size.txt` | Danh mục image trong `/opt/unetlab/addons` kèm md5 để đối chiếu khi chép lại |
| `system/node-disks.txt` | Danh sách overlay qcow2 của từng node (kích thước, image gốc) |
| `system/interfaces`, `hostname`, `versions.txt` | Cấu hình mạng và phiên bản hệ thống |
| `root-scripts/` | Script quản trị trong `/root` (console, start/stop node, chép/kiểm tra image) và `loadtest/` (đo tải, failover, demo QoS/AAR) |

## Không có trong repo (cần giữ riêng)

- **Image** (~23 GB, `/opt/unetlab/addons/qemu`, `iol/bin`): quá lớn cho git; dùng `system/images-md5.txt` để kiểm tra bản chép lại.
- **Overlay qcow2 của node** (~116 GB): chứa trạng thái vManage/vSmart/vBond/vEdge, ASAv, Windows, Ubuntu. Mất overlay thì phải cấu hình lại các node qemu theo `configs/`.
- **`iourc`** (license IOL): sinh lại cho hostname `eve-ng`.
- **Mật khẩu, `.env` của bot**: không đưa lên repo public.

## Khôi phục nhanh

1. Cài EVE-NG 6.x, đặt hostname `eve-ng`, sửa `/etc/network/interfaces` theo `system/interfaces`.
2. Chép image vào `/opt/unetlab/addons/...`, kiểm tra bằng `md5sum -c system/images-md5.txt` (chạy trong `/opt/unetlab/addons`), rồi `/opt/unetlab/wrappers/unl_wrapper -a fixpermissions`.
3. Tạo thư mục `/opt/unetlab/labs/TranHuuNhan-PKT/`, chép file `.unl` và `lab-config/` vào thư mục `Campus Network SDN SD-WAN/`.
4. Mở lab một lần trên web để EVE tạo thư mục node, rồi chép `node-state/<id>/*` vào `/opt/unetlab/tmp/0/<lab-uuid>/<id>/` (IOL giữ nguyên cấu hình nhờ `nvram_*`).
5. Các node qemu (Viptela, ASAv, OVS, Linux) cấu hình lại theo `configs/` ở gốc repo; bot NetOps theo `tools/campus-netops-bot/`.
