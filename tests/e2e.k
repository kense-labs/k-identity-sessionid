import std;
import identity_sessionid from "..";

fn main() {
    // 01: rotate valid session ID and verify generation bump
    var rec = identity_sessionid::new_record("sid_initial_000001", 100, 300);
    let r1 = identity_sessionid::rotate_session(rec, "sid_initial_000001", "sid_rotated_000002", 200, 300);
    assert(r1.ok && r1.generation == 2 && r1.expires_at == 500);

    // 02: diagnostics for reusing active/prev ID, weak ID, expired
    let e1 = identity_sessionid::rotate_session(rec, "sid_rotated_000002", "sid_rotated_000002", 210, 300);
    assert(!e1.ok && e1.rc == 4 && identity_sessionid::sessionid_diagnostic(e1.rc) == "session_id_reuse_rejected");
    let e2 = identity_sessionid::rotate_session(rec, "sid_rotated_000002", "sid_initial_000001", 210, 300);
    assert(!e2.ok && e2.rc == 4);
    let e3 = identity_sessionid::rotate_session(rec, "sid_rotated_000002", "short", 210, 300);
    assert(!e3.ok && e3.rc == 3 && identity_sessionid::sessionid_diagnostic(e3.rc) == "weak_or_invalid_new_session_id");
    let e4 = identity_sessionid::rotate_session(rec, "sid_rotated_000002", "sid_rotated_000003", 500, 300);
    assert(!e4.ok && e4.rc == 1 && identity_sessionid::sessionid_diagnostic(e4.rc) == "session_revoked_or_expired");

    // 03: isolated replay
    let r2 = identity_sessionid::rotate_session(rec, "sid_rotated_000002", "sid_rotated_000003", 499, 100);
    assert(r2.ok && r2.generation == 3);
    // diagnostic coverage
    assert(identity_sessionid::sessionid_diagnostic(0) == "ok");
    assert(identity_sessionid::sessionid_diagnostic(1) == "session_revoked_or_expired");
    assert(identity_sessionid::sessionid_diagnostic(2) == "current_session_mismatch");
    assert(identity_sessionid::sessionid_diagnostic(3) == "weak_or_invalid_new_session_id");
    assert(identity_sessionid::sessionid_diagnostic(4) == "session_id_reuse_rejected");
    assert(identity_sessionid::sessionid_diagnostic(99) == "unknown_sessionid_error");
    assert(identity_sessionid::sessionid_diagnostic(-1) == "unknown_sessionid_error");
    // edge coverage
    let e5 = identity_sessionid::rotate_session(rec, "wrong_presented_id", "sid_rotated_000004", 210, 300);
    assert(!e5.ok && e5.rc == 2 && identity_sessionid::sessionid_diagnostic(e5.rc) == "current_session_mismatch");
    print("E2E OK");
}
