namespace sql_orm_core;

import std;

inline fn find_entity(ids: const i64[:], n: i64, id: i64) -> i64 {
    for i in 0..n {
        if ids[(i) & 31] == id { return i; }
    }
    return -1;
}
