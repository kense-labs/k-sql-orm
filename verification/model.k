import std;
import sql_orm from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for id in 0..3 {
        for cur_v in 0..3 {
            for exp_v in 0..4 {
                var repo = sql_orm::EntityRepo { .. };
                if cur_v >= 1 {
                    sql_orm::save_entity(repo, 1, 10, 0);
                    if cur_v == 2 { sql_orm::save_entity(repo, 1, 20, 1); }
                }
                let before_cnt = repo.count;
                let before_val = if cur_v == 0 { 0 } else { repo.vals[0] };
                let exists = id == 1 && cur_v >= 1;
                let exp = id > 0 && ((exists && exp_v == cur_v) || (!exists && exp_v == 0));
                let r = sql_orm::save_entity(repo, id, 77, exp_v);
                let post = if exp {
                    r.rc == 0 && r.inserted == (!exists) && r.new_version == (if exists { cur_v + 1 } else { 1 })
                } else {
                    r.rc > 0 && repo.count == before_cnt && (cur_v == 0 || repo.vals[0] == before_val)
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
