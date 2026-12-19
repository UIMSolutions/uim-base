/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.         *
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.core.containers.sequential.arrays.unique;

import uim.core;
import foundation = uim.foundation.collections.arrays.unique;

mixin(ShowModule!());

@safe:

T[] unique(T)(T[] values) {
  return foundation.unique(values);
}
/// 
unittest {
  mixin(ShowTest!"Testing unique function");
  auto arr = [1, 2, 2, 3, 4, 4, 5];

  auto uniqueArr = unique(arr);
  assert(uniqueArr.length == 5);
  assert(uniqueArr[0] == 1);
  assert(uniqueArr[1] == 2);
  assert(uniqueArr[2] == 3);
  assert(uniqueArr[3] == 4);
  assert(uniqueArr[4] == 5);
}

@safe unittest {
  assert(unique([3, 1, 3, 2]) == [3, 1, 2]);
  assert(unique!int(null).length == 0);
  struct Item { int id; }
  assert(unique([Item(1), Item(2), Item(1)]) == [Item(1), Item(2)]);
  assert(unique([double.nan, double.nan, 0.0, -0.0]).length == 3);
}
