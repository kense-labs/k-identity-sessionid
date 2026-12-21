namespace identity_sessionid;
import std;
import .internal.identity_sessionid_core;

struct SessionRecord {
    active_hash: u64  = 0,
    prev_hash:   u64  = 0,
    generation:  i64  = 0,
    expires_at:  i64  = 0,
    revoked:     bool = false,
}

struct RotateResult {
    ok:         bool = false,
    rc:         i64  = 0,
    generation: i64  = 0,
    expires_at: i64  = 0,
}

inline fn new_record(init_id: const u8[:], now_sec: i64, ttl_sec: i64) -> SessionRecord {
    return SessionRecord {
        active_hash: identity_sessionid_core::hash_id(init_id),
        prev_hash:   0,
        generation:  1,
        expires_at:  now_sec + ttl_sec,
        revoked:     false,
    };
}

inline fn sessionid_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "session_revoked_or_expired"; }
    if rc == 2 { return "current_session_mismatch"; }
    if rc == 3 { return "weak_or_invalid_new_session_id"; }
    if rc == 4 { return "session_id_reuse_rejected"; }
    return "unknown_sessionid_error";
}

inline fn rotate_session(
    st:           SessionRecord&,
    presented_id: const u8[:],
    new_id:       const u8[:],
    now_sec:      i64,
    ttl_sec:      i64,
) -> RotateResult {
    if st.revoked || now_sec >= st.expires_at || ttl_sec <= 0 {
        return RotateResult { ok: false, rc: 1, generation: st.generation, expires_at: st.expires_at };
    }
    if identity_sessionid_core::hash_id(presented_id) != st.active_hash {
        return RotateResult { ok: false, rc: 2, generation: st.generation, expires_at: st.expires_at };
    }
    if !identity_sessionid_core::valid_sid(new_id) {
        return RotateResult { ok: false, rc: 3, generation: st.generation, expires_at: st.expires_at };
    }
    let new_hash = identity_sessionid_core::hash_id(new_id);
    if new_hash == st.active_hash || new_hash == st.prev_hash {
        return RotateResult { ok: false, rc: 4, generation: st.generation, expires_at: st.expires_at };
    }
    st.prev_hash = st.active_hash;
    st.active_hash = new_hash;
    st.generation += 1;
    st.expires_at = now_sec + ttl_sec;
    return RotateResult { ok: true, rc: 0, generation: st.generation, expires_at: st.expires_at };
}
