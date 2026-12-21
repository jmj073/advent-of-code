#!/usr/bin/env roc

app [main!] { cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import cli.Stdin
import cli.Stdout

lines : Str -> Iter(Str)
lines = |str| str.trim().split_on("\n").iter()

bool2num = |bool| if (bool) 1 else 0

bools2bits : List(Bool) -> U128
bools2bits = |ls| ls.fold_rev(0.U128, |item, acc| acc.shl_wrap(1).bitwise_or(bool2num(item)))

zip : List(Iter(item)) -> Iter(List(item))
zip = |iterators| {
    iters = iterators

    wrap_next_as_try = |nxt| {
        match nxt {
            Done    => Err(NoMore)
            One(x)  => Try.Ok({ item: Try.Ok(x.item), rest: x.rest })
            Skip(x) => Try.Ok({ item:    Try.Err({}), rest: x.rest })
        }
    }

    try_next = |state| {
        nxt =
            state
            .map(Iter.next)
            .map_try(wrap_next_as_try)?
            .fold({ iters: [], items: Try.Ok([]) },
                |acc, nxt| {
                    iters: acc.iters.append(nxt.rest),
                    items: match nxt.item {
                        Ok(item) => acc.items.map_ok(|ls| ls.append(item))
                        Err(_)   => Try.Err({})
                    }
                })
        Try.Ok((nxt.items.ok_or([]), nxt.iters))
    }

    Iter.custom(iters, Err(Unknown), try_next)
}

input_processing : Str -> List(List(Bool))
input_processing = |input| {
    char2bool = |ch| ch == '#'
    str2bool = |str| str.iter_utf8().map(char2bool).collect()

    lines(input)
        .map(str2bool)
        .collect()
}

# 괜히 구현함... List 쓸걸...
join_iter : Iter(Iter(a)) -> Iter(a)
join_iter = |iiter| {
    try_next = |state| {
        match state.inner {
            Ok(inner) => {
                match inner.next() {
                    One({ item: item, rest: nxt_inner }) => {
                        Try.Ok((item, { ..state, inner: Ok(nxt_inner) }))
                    }
                    Skip({ rest: nxt_inner }) => {
                        try_next({ ..state, inner: Ok(nxt_inner) })
                    }
                    Done => {
                        try_next({ ..state, inner: Err({}) })
                    }
                }
            }
            Err(_) => {
                outer = state.outer
                match outer.next() {
                    One({ item: nxt_inner, rest: nxt_outer }) => {
                        try_next({ outer: nxt_outer, inner: Ok(nxt_inner) })
                    }
                    Skip({ rest: nxt_outer }) => {
                        try_next({ ..state, outer: nxt_outer })
                    }
                    Done => {
                        Try.Err(NoMore)
                    }
                }
            }
        }
    }

    Iter.custom({ outer: iiter, inner: Try.Err({}) }, Try.Err(Unknown), try_next)
}

combinate_iter : Iter(a), Iter(b) -> Iter((a, b))
combinate_iter = |iter1, iter2| {
    iter1.map(|v1| iter2.map(|v2| (v1, v2)))
        |> join_iter
}

range = |n| (0..<n).iter()
const_fn = |v| |_| v

solve : List(List(Bool)) -> U64
solve = |arr| {
    rows = arr
    cols : List(_)
    cols = zip(arr.map(|row| row.iter())).collect()

    # row_from_rc = |r, c| (arr1.get(r) ?? []).drop_first(c).iter()
    # col_from_rc = |r, c| (arr2.get(c) ?? []).drop_first(r).iter()
    dia_from_rc = |r, c| Iter.custom((r, c), Err(Unknown),
        |(r, c)| {
            no = const_fn(NoMore)
            Ok((((arr.get(r) ?no).get(c) ?no), (r+1, c+1)))
        }).collect()

    combinate_iter(rows.iter().with_index(), cols.iter().with_index())
        .map(|((r, ro), (c, co))| {
            if (arr.get(r)??[]).get(c) ?? False {
                row = ro.drop_first(c+1)
                col = co.drop_first(r+1)
                dia = dia_from_rc(r+1, c+1)

                List.map3(row, col, dia, |x, y, z| x and y and z)
                    .keep_if(|x| x)
                    .len()

            } else {
                0
            }
        })
        .sum()
}

main! = |_| {
    Stdin.read_to_end!()?
        |> Str.from_utf8()?
        |> input_processing
        |> solve()
        |> Str.inspect
        |> Stdout.line!()?

    Ok({})
}
