import std;
import identity_sessionid from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let pres = ["sid_aaa_11111111", "sid_wrong_000000"];
    let news = ["sid_bbb_22222222", "sid_aaa_11111111", "too_short"];
    let nows = [150, 400];
    for pi in 2 {
        for ni in 3 {
            for ti in 2 {
                var rec = identity_sessionid::new_record("sid_aaa_11111111", 100, 300);
                let r = identity_sessionid::rotate_session(rec, pres[pi], news[ni], nows[ti], 200);
                let exp = pi == 0 && ni == 0 && ti == 0;
                let post = if exp {
                    r.rc == 0 && rec.generation == 2 && rec.expires_at == 350
                } else {
                    r.rc != 0 && rec.generation == 1
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
