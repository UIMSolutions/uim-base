/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.base;

public import uim.main;

// Exercise legacy collection adapters in the existing full-package CI.
@safe unittest {
    import chunking = uim.core.containers.sequential.arrays.chunks;
    import compaction = uim.core.containers.sequential.arrays.compact;
    import adjacent = uim.core.containers.sequential.arrays.deduplicate;
    import counting = uim.core.containers.sequential.arrays.duplicates;
    import flattening = uim.core.containers.sequential.arrays.flatten;
    import distinct = uim.core.containers.sequential.arrays.unique;
    import exclusion = uim.core.containers.sequential.arrays.without;

    auto values = [1, 2, 1, 3];
    assert(chunking.chunks(values, size_t.max) == [values]);
    assert(chunking.chunks(values, 0).length == 0);
    auto item = new Object;
    Object[] refs = [null, item, null];
    assert(compaction.compact(refs) == [item]);
    assert(adjacent.deduplicate([1, 1, 2, 1]) == [1, 2, 1]);
    assert(counting.duplicates(values)[1] == 1);
    assert(counting.duplicates([1.0, 1.0])[1.0] == 1);
    assert(counting.duplicates([double.nan, double.nan], double.nan) == 0);
    int[][] empty;
    assert(flattening.flatten(empty).length == 0);
    assert(flattening.flatten([[1, 2], [3]]) == [1, 2, 3]);
    assert(distinct.unique(values) == [1, 2, 3]);
    assert(distinct.unique([double.nan, double.nan, 0.0, -0.0]).length == 3);
    assert(exclusion.without(values, 1) == [2, 3]);
    assert(exclusion.withoutMany(values, [1, 2]) == [3]);
    assert(values == [1, 2, 1, 3]);
}

// Exercise the map compatibility surface in the full-package CI.

@safe unittest {
    import checks = uim.core.containers.associative.maps.check;
    import visits = uim.core.containers.associative.maps.every;
    import membership = uim.core.containers.associative.maps.has;
    import splitting = uim.core.containers.associative.maps.pairs;
    import update = uim.core.containers.associative.maps.set;

    int[string] empty;
    assert(checks.isNull(empty) && checks.isEmpty(empty));
    assert(!membership.hasValue(empty, 0));
    auto map = ["a": 0, "b": 2];
    assert(checks.isMulti(map) && !checks.isSingle(map));
    assert(membership.hasValue(map, 0) && !membership.hasValue(map, 1));
    int sum = 0, count = 0;
    visits.every(map, (string key, int value) @safe { sum += value; ++count; });
    assert(sum == 2 && count == 2);
    visits.everyKey(map, (string key) @safe { ++count; });
    assert(count == 4);
    sum = 0;
    visits.everyValue(map, (int value) @safe { sum += value; });
    assert(sum == 2);
    sum = 0;
    visits.every(map, (int value) @safe { sum += value; map["a"] = 5; map["b"] = 5; });
    assert(sum == 2);
    auto pairs = splitting.pairs(map);
    assert(pairs.length == 2 && splitting.pairKeys(pairs).length == 2);
    assert(splitting.pairValues(pairs) == [5, 5]);
    assert(splitting.pairsMany([map, map]).length == 4);
    auto copy = update.setValue(map, "a", 9);
    assert(map["a"] == 5 && copy["a"] == 9);
    assert(update.setValue(empty, "a", 1) == ["a": 1] && empty is null);
}
