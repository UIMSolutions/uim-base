/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.         *
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.core.containers.sequential.arrays.compact;

import uim.core;
import foundation = uim.foundation.collections.arrays.compact;

mixin(ShowModule!());
@safe:

/** 
    Compacts an array by removing all `null` elements.

    Params:
        arr = The array to compact.

    Returns:
        A new array with all `null` elements removed.

    Example:
    ```d
    import uim.core.containers.sequential.arrays.compact : compact;

    auto arr = ["a", null, "b"];
    auto compactedArr = compact(arr); // Result: ["a", "b"]
    ```

    Note:
        This function works for arrays of reference types where `null` is a valid value.
*/
auto compact(T)(T[] arr) {
  return foundation.compact(arr);
}
///
unittest {
  version (show_test) writeln("Testing compact function");

  /* 
  auto arr = [1, null, 2, null, 3];
  auto compactedArr = compact(arr);
  assert(compactedArr.length == 3);
  assert(compactedArr[0] == 1);
  assert(compactedArr[1] == 2);
  assert(compactedArr[2] == 3);
  */
}

@safe unittest {
  auto item = new Object;
  Object[] values = [null, item, null];
  assert(compact(values) == [item]);
  assert(compact!Object(null).length == 0);
}
