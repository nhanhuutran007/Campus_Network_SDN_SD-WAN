"""Thư viện SSH dùng chung cho các script đo trong scripts/lab.

    python eve.py h1 "<lệnh>"                 chạy một lệnh trên máy chủ EVE-NG
    python eve.py h1 put|get <local> <remote> chép tệp qua SFTP

Địa chỉ máy chủ EVE-NG và đường dẫn tệp mật khẩu được lấy từ biến môi trường,
không ghi trong mã:
    EVE_HOST    địa chỉ IP máy chủ EVE-NG
    EVE_TENANT  số tenant EVE-NG đang chạy lab (mặc định 0)
    CAMPUS_CRED tệp mật khẩu dạng bảng Markdown | thiết bị | tài khoản | mật khẩu |
Mật khẩu chỉ được đọc lúc chạy, không in ra màn hình.
"""
import os
import sys

import paramiko

CRED = os.environ.get("CAMPUS_CRED", os.path.expanduser("~/campus-lab-credentials.md"))
EVE_HOST = os.environ.get("EVE_HOST", "")
EVE_TAG = os.environ.get("EVE_TAG", "EVE")  # nhãn dòng mật khẩu root của máy chủ EVE-NG
TENANT = int(os.environ.get("EVE_TENANT", "0"))
PORT_BASE = 32768 + 128 * TENANT  # cổng console = PORT_BASE + node id


def password(tag):
    """Trả về mật khẩu ở dòng bảng có chứa nhãn tag."""
    with open(CRED, encoding="utf-8") as f:
        for line in f:
            if line.startswith("|") and tag in line:
                cells = [c.strip() for c in line.strip().strip("|").split("|")]
                return cells[2].strip("`")
    raise SystemExit("Không tìm thấy mật khẩu cho " + tag)


def client(_host="h1"):
    """Mở phiên SSH tới máy chủ EVE-NG (tham số giữ để tương thích các script)."""
    if not EVE_HOST:
        raise SystemExit("Chưa đặt biến môi trường EVE_HOST")
    c = paramiko.SSHClient()
    c.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    c.connect(EVE_HOST, username="root", password=password(EVE_TAG), timeout=15,
              look_for_keys=False, allow_agent=False)
    return c


if __name__ == "__main__":
    c = client(sys.argv[1])
    if sys.argv[2] in ("put", "get"):
        s = c.open_sftp()
        (s.put if sys.argv[2] == "put" else s.get)(sys.argv[3], sys.argv[4])
        s.close()
    else:
        _, out, err = c.exec_command(sys.argv[2], timeout=600)
        sys.stdout.write(out.read().decode("utf-8", "replace"))
        sys.stderr.write(err.read().decode("utf-8", "replace"))
    c.close()
