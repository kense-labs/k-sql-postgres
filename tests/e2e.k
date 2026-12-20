import std;
import sql_postgres from "..";
import net;

fn main() {
    let l = net::listen_tcp("127.0.0.1", 0); assert(l > 0); defer net::close(l);
    let c = net::connect_tcp("127.0.0.1", net::local_port(l), 1000); let peer = net::accept(l, 1000);
    assert(c > 0 && peer > 0); defer net::close(peer); defer net::close(c);
    assert(net::set_timeout(c, 1000, 1000) && net::set_timeout(peer, 1000, 1000));

    let ack: u8[15] = [82, 0, 0, 0, 8, 0, 0, 0, 0, 90, 0, 0, 0, 5, 73];
    assert(net::write(peer, ack) == 15 && sql_postgres::connect_database(c, "roy", "test"));
    var b: u8[>..] = []; assert(net::read(peer, b, 256) == 32 && b[3] == 32);
    let c2 = net::connect_tcp("127.0.0.1", net::local_port(l), 1000); let peer2 = net::accept(l, 1000);
    assert(c2 > 0 && peer2 > 0); defer net::close(peer2); defer net::close(c2);
    assert(net::set_timeout(c2, 1000, 1000) && net::set_timeout(peer2, 1000, 1000));
    let part: u8[9] = [82, 0, 0, 0, 8, 0, 0, 0, 0];
    assert(net::write(peer2, part) == 9 && net::shutdown_write(peer2) && !sql_postgres::connect_database(c2, "roy", "test"));
    let c3 = net::connect_tcp("127.0.0.1", net::local_port(l), 1000); let peer3 = net::accept(l, 1000);
    assert(c3 > 0 && peer3 > 0); defer net::close(peer3); defer net::close(c3);
    assert(net::set_timeout(c3, 1000, 1000) && net::set_timeout(peer3, 1000, 1000));
    let bad_tag: u8[15] = [82, 0, 0, 0, 8, 0, 0, 0, 0, 88, 0, 0, 0, 5, 73];
    assert(net::write(peer3, bad_tag) == 15 && !sql_postgres::connect_database(c3, "roy", "test"));
    print("E2E OK");
}
