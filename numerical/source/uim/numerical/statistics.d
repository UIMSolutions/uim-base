/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.numerical.statistics;

import uim.foundation.numerics.statistics : tryMean, tryVariance, tryStandardDeviation,
    tryMedian, tryCovariance, tryCorrelation, tryLinearRegression, tryRSquared,
    tryPercentile, tryQuartiles;
import uim.numerical.vector;

@safe:

/// Legacy Vector facade; checked failures return NaN.
double mean(const Vector v) pure nothrow {
    double result;
    return tryMean(v.data, result) ? result : double.nan;
}

double variance(const Vector v, bool sample = true) pure nothrow {
    double result;
    return tryVariance(v.data, sample, result) ? result : double.nan;
}

double standardDeviation(const Vector v, bool sample = true) pure nothrow {
    double result;
    return tryStandardDeviation(v.data, sample, result) ? result : double.nan;
}

double median(Vector v) pure {
    double result;
    return tryMedian(v.data, result) ? result : double.nan;
}

double covariance(const Vector x, const Vector y, bool sample = true) pure {
    double result;
    return tryCovariance(x.data, y.data, sample, result) ? result : double.nan;
}

double correlation(const Vector x, const Vector y) pure {
    double result;
    return tryCorrelation(x.data, y.data, result) ? result : double.nan;
}

/// Returns [intercept, slope]; both NaN on failure.
double[2] linearRegression(const Vector x, const Vector y) pure {
    double[2] result;
    if (!tryLinearRegression(x.data, y.data, result))
        return [double.nan, double.nan];
    return result;
}

double rSquared(const Vector x, const Vector y) pure {
    double result;
    return tryRSquared(x.data, y.data, result) ? result : double.nan;
}

double percentile(Vector v, double p) pure {
    double result;
    return tryPercentile(v.data, p, result) ? result : double.nan;
}

/// Returns [Q1, Q2, Q3]; all NaN on failure.
double[3] quartiles(Vector v) pure {
    double[3] result;
    if (!tryQuartiles(v.data, result)) return [double.nan, double.nan, double.nan];
    return result;
}

@safe unittest {
    import std.math : isNaN, abs;
    auto x = Vector([4.0, 1.0, 3.0, 2.0]);
    auto y = Vector([9.0, 3.0, 7.0, 5.0]);
    assert(mean(x) == x.mean() && mean(x) == 2.5);
    assert(abs(variance(x) - 5.0/3) < 1e-12);
    assert(abs(standardDeviation(x, false) - 1.118033988749895) < 1e-12);
    assert(covariance(x, y, false) == 2.5);
    assert(abs(correlation(x, y) - 1) < 1e-12);
    assert(abs(rSquared(x, y) - 1) < 1e-12);
    auto line = linearRegression(x, y);
    assert(abs(line[0] - 1) < 1e-12 && abs(line[1] - 2) < 1e-12);
    assert(median(x) == 2.5 && percentile(x, 100) == 4);
    assert(quartiles(x) == [1.75, 2.5, 3.25]);
    assert(x.data == [4.0, 1.0, 3.0, 2.0]);
    assert(isNaN(mean(Vector.init)) && isNaN(Vector.init.mean()));
    assert(isNaN(variance(Vector([1.0]))));
    assert(isNaN(correlation(x, Vector([1.0]))));
    assert(isNaN(percentile(x, 101)));
    assert(isNaN(linearRegression(x, Vector.init)[0]));
    assert(isNaN(quartiles(Vector.init)[2]));
}
