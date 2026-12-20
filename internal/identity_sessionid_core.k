namespace identity_sessionid_core;
import std;

fn valid_sid(s: const u8[:]) -> bool {
    if s.len < 16 || s.len > 128 { return false; }
    for i in s.len {
        let c = s[i];
        let ok = (c >= 97 && c <= 122) || (c >= 65 && c <= 90) || (c >= 48 && c <= 57) || c == 45 || c == 95;
        if !ok { return false; }
    }
    return true;
}

fn hash_id(s: const u8[:]) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in s.len { h = (h ^ (s[i] as u64)) * 1099511628211; }
    return h;
}
