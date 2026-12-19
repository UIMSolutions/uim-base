/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.numerical.integration;

import std.math;
import uim.foundation.numerics.integration : tryTrapezoid, trySimpson, tryCentralDerivative;

@safe:

/**
 * Compatibility adapter to Foundation's checked trapezoidal rule.
 * Invalid numerical input returns NaN.
 */
double trapezoid(scope double delegate(double) @safe pure f, double a, double b, size_t n = 100) pure {
    double result;
    return tryTrapezoid(f, a, b, n, result) ? result : double.nan;
}

/**
 * Compatibility adapter to Foundation's checked Simpson rule.
 * Invalid numerical input (including odd or zero panel count) returns NaN.
 */
double simpson(scope double delegate(double) @safe pure f, double a, double b, size_t n = 100) pure {
    double result;
    return trySimpson(f, a, b, n, result) ? result : double.nan;
}

/**
 * Numerical integration using adaptive Simpson's rule
 */
double adaptiveSimpson(scope double delegate(double) @safe pure f, double a, double b, double tol = 1e-10, size_t maxDepth = 50) pure {
    return adaptiveSimpsonHelper(f, a, b, tol, simpson(f, a, b, 2), 0, maxDepth);
}

private double adaptiveSimpsonHelper(scope double delegate(double) @safe pure f, double a, double b, 
                                     double tol, double S, size_t depth, size_t maxDepth) pure {
    double c = (a + b) / 2.0;
    double left = simpson(f, a, c, 2);
    double right = simpson(f, c, b, 2);
    double S2 = left + right;
    
    if (depth >= maxDepth || abs(S2 - S) <= 15.0 * tol) {
        return S2 + (S2 - S) / 15.0;
    }
    
    return adaptiveSimpsonHelper(f, a, c, tol / 2.0, left, depth + 1, maxDepth) +
           adaptiveSimpsonHelper(f, c, b, tol / 2.0, right, depth + 1, maxDepth);
}

/**
 * Numerical integration using Romberg's method
 */
double romberg(scope double delegate(double) @safe pure f, double a, double b, size_t maxIter = 10) pure {
    double[10][10] R;  // Romberg array
    
    double h = b - a;
    R[0][0] = (h / 2.0) * (f(a) + f(b));
    
    foreach (i; 1 .. maxIter) {
        h /= 2.0;
        double sum = 0;
        size_t points = 1 << (i - 1);
        foreach (k; 0 .. points) {
            sum += f(a + (2 * k + 1) * h);
        }
        R[i][0] = 0.5 * R[i - 1][0] + h * sum;
        
        foreach (j; 1 .. i + 1) {
            double power = 1 << (2 * j);
            R[i][j] = (power * R[i][j - 1] - R[i - 1][j - 1]) / (power - 1);
        }
    }
    
    return R[maxIter - 1][maxIter - 1];
}

/**
 * Numerical derivative using finite differences (forward)
 */
double derivative(scope double delegate(double) @safe pure f, double x, double h = 1e-8) pure {
    return (f(x + h) - f(x)) / h;
}

/**
 * Compatibility adapter to Foundation's checked central difference.
 * Invalid or collapsed steps return NaN.
 */
double derivativeCentral(scope double delegate(double) @safe pure f, double x, double h = 1e-5) pure {
    double result;
    return tryCentralDerivative(f, x, h, result) ? result : double.nan;
}

/**
 * Second derivative using central differences
 */
double secondDerivative(scope double delegate(double) @safe pure f, double x, double h = 1e-5) pure {
    return (f(x + h) - 2.0 * f(x) + f(x - h)) / (h * h);
}

/**
 * Numerical integration of a function with multiple variables using Monte Carlo method
 */
double monteCarloIntegration(scope double delegate(double[]) @safe f, 
                             double[] lowerBounds, double[] upperBounds, 
                             size_t numSamples = 10000) @trusted {
    import std.random : uniform;
    
    assert(lowerBounds.length == upperBounds.length, "Bounds must have same dimension");
    
    size_t dim = lowerBounds.length;
    double volume = 1.0;
    foreach (i; 0 .. dim) {
        volume *= (upperBounds[i] - lowerBounds[i]);
    }
    
    double sum = 0;
    auto point = new double[dim];
    
    foreach (_; 0 .. numSamples) {
        foreach (i; 0 .. dim) {
            point[i] = lowerBounds[i] + (upperBounds[i] - lowerBounds[i]) * uniform(0.0, 1.0);
        }
        sum += f(point);
    }
    
    return volume * sum / numSamples;
}

@safe unittest {
    import std.math : isNaN;
    double delegate(double) @safe pure square = (double x) => x * x;
    double delegate(double) @safe pure linear = (double x) => x;
    double expected;
    assert(tryTrapezoid(linear, 0, 2, 8, expected));
    assert(trapezoid(linear, 0, 2, 8) == expected);
    assert(trySimpson(square, 0, 3, 10, expected));
    assert(simpson(square, 0, 3, 10) == expected);
    assert(tryCentralDerivative(square, 3, 1e-4, expected));
    assert(derivativeCentral(square, 3, 1e-4) == expected);
    assert(isNaN(trapezoid(linear, 0, 1, 0)));
    assert(isNaN(simpson(square, 0, 1, 3)));
    assert(isNaN(derivativeCentral(square, 3, 0)));
}
