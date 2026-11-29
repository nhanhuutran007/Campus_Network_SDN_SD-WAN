# Script đo và kiểm thử (scripts/lab)

Các script tự động hóa phép đo trong Chương 4 và Phụ lục A.8 của báo cáo. Script
kết nối máy chủ EVE-NG qua SSH (`eve.py`), mở console thiết bị qua cổng console
của EVE-NG, hoặc chạy đầu đo trong network namespace gắn vào phân đoạn mạng cần đo.

Trước khi chạy, đặt biến môi trường:

| Biến | Ý nghĩa |
|---|---|
| `EVE_HOST` | Địa chỉ IP máy chủ EVE-NG |
| `EVE_TENANT` | Tenant EVE-NG chạy lab (mặc định 0) |
| `CAMPUS_CRED` | Tệp mật khẩu cục bộ, dạng bảng Markdown `\| thiết bị \| tài khoản \| mật khẩu \|` |
| `SDN_CTL` | REST API của SDN Controller, ví dụ `http://10.1.99.10:8080` |

Mật khẩu chỉ đọc từ tệp cục bộ lúc chạy, không nằm trong mã.

| Script | Phép đo |
|---|---|
| `sdn_realcut_test.py` | Cắt liên kết thật trên OVS, đo gián đoạn (kịch bản S1–S6) |
| `sdn_recovery_test.py`, `cut_compare.py` | Tự phục hồi SDN, đối chứng với RSTP |
| `sdn_vlan_test.py`, `sdn_policy_test.py` | Thời gian thêm VLAN, áp chính sách |
| `sdn_load_test.py`, `sdn_perf_test.py`, `sdn_stress_test.py` | Tải cao, thông lượng, Packet-in |
| `branch_failover_test.py`, `fw_failover_test.py` | Cắt đường truyền, vEdge, tường lửa HA |
| `icmp_probe.py` | Đầu đo ICMP 5 gói/giây, tách luồng mới và luồng đang chạy |
| `qos_probe.py`, `qos_ns.sh`, `aar_degrade_test.py` | QoS và AAR theo lớp ứng dụng |
| `sec_test.py` | Bắt gói trên transport và quét cổng |
| `site_join_test.py`, `cfgload_test.py`, `sdwan_policy_time.py`, `sla_stats.py`, `bw_util.py`, `mttr_test.py` | Năm tiêu chí vận hành |
| `hc.py`, `rd.py`, `asa.py`, `scon.py`, `vpc.py`, `vpcping.py`, `nsrelay.py`, `node_sampler.py`, `ovs_mode.py` | Hàm hỗ trợ: console thiết bị, máy trạm VPCS, lấy mẫu CPU |
