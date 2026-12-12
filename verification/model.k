import std;
import sql_postgres from "..";
import net;

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 64 { let ack: u8[15] = [82, 0, 0, 0, 8, 0, 0, 0, (i % 4) as u8, 90, 0, 0, 0, 5, if i < 32 { 73 } else { 69 }];
        let n = 15 - i / 4 % 8; let status = sql_postgres::ready(ack[..n]);
        law(i, i == 0, status == 1, if i % 4 != 0 && n >= 9 { status < 0 } else { status <= 1 }); }
}
