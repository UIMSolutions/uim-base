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
