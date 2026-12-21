namespace sql_orm;

import std;
import .internal.sql_orm_core;

struct EntityRepo {
    count: i64     = 0,
    ids:   i64[32] = [0; 32],
    vals:  i64[32] = [0; 32],
    ver:   i64[32] = [0; 32],
}

struct SaveResult {
    ok:          bool = false,
    rc:          i64  = 0,
    new_version: i64  = 0,
    inserted:    bool = false,
}

fn orm_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid entity primary key"; }
    if rc == 2 { return "optimistic lock version conflict"; }
    return "repository capacity reached";
}

fn save_entity(repo: EntityRepo&, id: i64, val: i64, expected_ver: i64) -> SaveResult {
    if id <= 0 || expected_ver < 0 {
        return SaveResult { ok: false, rc: 1, new_version: 0, inserted: false };
    }
    let pos = sql_orm_core::find_entity(repo.ids[..], repo.count, id);
    if pos < 0 {
        if expected_ver != 0 {
            return SaveResult { ok: false, rc: 2, new_version: 0, inserted: false };
        }
        if repo.count >= 32 {
            return SaveResult { ok: false, rc: 3, new_version: 0, inserted: false };
        }
        let idx = repo.count;
        repo.ids[(idx) & 31] = id;
        repo.vals[(idx) & 31] = val;
        repo.ver[(idx) & 31] = 1;
        repo.count = idx + 1;
        return SaveResult { ok: true, rc: 0, new_version: 1, inserted: true };
    } else {
        if repo.ver[pos] != expected_ver {
            return SaveResult { ok: false, rc: 2, new_version: repo.ver[(pos) & 31], inserted: false };
        }
        repo.vals[(pos) & 31] = val;
        repo.ver[(pos) & 31] += 1;
        return SaveResult { ok: true, rc: 0, new_version: repo.ver[(pos) & 31], inserted: false };
    }
}
