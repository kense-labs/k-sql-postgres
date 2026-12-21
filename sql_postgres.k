namespace sql_postgres;

import std;
import net;

inline fn startup(user: const u8[:], db: const u8[:], out: u8[>..]&) -> bool {
    if user.len == 0 || db.len == 0 || user.len > 63 || db.len > 63 || contains(user, 0) || contains(db, 0) { return false; }
    let header: u8[8] = [0, 0, 0, (25 + user.len + db.len) as u8, 0, 3, 0, 0]; out.append(header);
    for part in ["user", user, "database", db] { out.append(part); out.push(0); } out.push(0); return true;
}
inline fn ready(data: const u8[:]) -> i64 {
    var p = 0; var authed = false;
    while p + 5 <= data.len {
        let hdr = data[p..p + 5];
        let tag = hdr[0];
        let n = ((hdr[1] as i64) << 24) | ((hdr[2] as i64) << 16) | ((hdr[3] as i64) << 8) | (hdr[4] as i64);
        if n < 4 || n > 65536 { return -1; }
        if p + n + 1 > data.len { return 0; }
        if tag == 'R' {
            if authed || n != 8 || data[p + 5] != 0 || data[p + 6] != 0 || data[p + 7] != 0 || data[p + 8] != 0 { return -1; } authed = true; }
        else if tag == 'Z' { if !authed || n != 5 || data[p + 5] != 'I' || p + 6 != data.len { return -1; } return 1; }
        else if tag != 'K' && tag != 'S' { return -1; }
        p += n + 1; }
    return 0;
}
fn connect_database(sock: i64, user: const u8[:], db: const u8[:]) -> bool {
    var b: u8[>..] = []; if !startup(user, db, b) || net::write(sock, b) != b.len { return false; }
    var data: u8[>..] = []; while data.len < 65536 { if net::read(sock, data, 1024) <= 0 { return false; }
        let status = ready(data); if status != 0 { return status == 1; } } return false;
}
