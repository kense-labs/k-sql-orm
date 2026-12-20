import std;
import sql_orm from "..";

fn main() {
    var repo = sql_orm::EntityRepo { .. };
    let r1 = sql_orm::save_entity(repo, 10, 100, 0);
    assert(r1.ok && r1.inserted && r1.new_version == 1);
    let r2 = sql_orm::save_entity(repo, 10, 200, 1);
    assert(r2.ok && !r2.inserted && r2.new_version == 2 && repo.vals[0] == 200);

    let stale = sql_orm::save_entity(repo, 10, 999, 1);
    assert(!stale.ok && stale.rc == 2 && repo.vals[0] == 200 && repo.ver[0] == 2);
    assert(sql_orm::orm_diagnostic(stale.rc) == "optimistic lock version conflict");

    var repo2 = sql_orm::EntityRepo { .. };
    assert(sql_orm::save_entity(repo2, 10, 5, 0).ok && repo.vals[0] == 200);
    // diagnostic coverage
    assert(sql_orm::orm_diagnostic(0) == "ok");
    assert(sql_orm::orm_diagnostic(1) == "invalid entity primary key");
    assert(sql_orm::orm_diagnostic(2) == "optimistic lock version conflict");
    assert(sql_orm::orm_diagnostic(99) == "repository capacity reached");
    assert(sql_orm::orm_diagnostic(-1) == "repository capacity reached");
    // edge coverage
    let e_id = sql_orm::save_entity(repo, 0, 1, 0);
    assert(!e_id.ok && e_id.rc == 1);
    let e_ver = sql_orm::save_entity(repo, 99, 1, 1);
    assert(!e_ver.ok && e_ver.rc == 2);
    var full_r = sql_orm::EntityRepo { count: 32, .. };
    let e_full = sql_orm::save_entity(full_r, 99, 1, 0);
    assert(!e_full.ok && e_full.rc == 3);
    print("E2E OK");
}
