app [main!] { cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import cli.Stdin
import cli.Stdout

lines : Str -> Iter(Str)
lines = |str| str.trim().split_on("\n").iter()

bool2num = |bool| if (bool) 1 else 0

bools2bits : List(Bool) -> U128
bools2bits = |ls| ls.fold_rev(0.U128, |item, acc| acc.shl_wrap(1).bitwise_or(bool2num(item)))

zip : List(Iter(item)) -> Iter(List(item))
zip = |ls| {
    iters : List(Iter(_))
    iters =
        ls
        .map(|it| it.iter())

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

input_processing : Str -> { rows: List(U128), cols: List(U128) }
input_processing = |input| {

    char2bool = |ch| ch == '#'
    str2bool = |str| str.iter_utf8().map(char2bool).collect()

    bool_arr : List(List(Bool))
    bool_arr =
        lines(input)
        .map(str2bool)
        .collect()

    {
        rows: bool_arr.map(bools2bits),
        cols: zip(bool_arr.map(|ls| ls.iter())).map(bools2bits).collect()
    }
}

main! = |_| {
    input = Stdin.read_to_end!()?

    a = input_processing(Str.from_utf8(input)?)

    Stdout.line!(Str.inspect(a))?

    Ok({})
}
