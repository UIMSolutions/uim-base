/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.numerical.solvers;

import std.math;
import std.algorithm;
import uim.foundation.numerics.optimization : tryGoldenSectionMinimum;
import uim.foundation.numerics.roots : tryBisection;
import uim.foundation.numerics.matrices : trySolveLinearSystem;
import uim.numerical.vector;
import uim.numerical.matrix;

@safe:

/**
 * Compatibility adapter using checked scaled partial pivoting (relative tolerance 1e-12).
 * Invalid/singular systems throw Exception.
 */
Vector solveLinearSystem(Matrix A, Vector b) pure {
    double[] values;
    if (!A.dimensionsMatchStorage() || !trySolveLinearSystem(A.data, b.data, 1e-12, values))
        throw new Exception("Invalid or singular linear system");
    Vector result;
    result.data = values;
    return result;
}

/**
 * Compatibility adapter to Foundation's checked bisection method.
 * Invalid brackets or exhausted iterations return NaN rather than an unchecked estimate.
 */
double bisection(scope double delegate(double) @safe pure f, double a, double b, double tol = 1e-10, size_t maxIter = 100) pure {
    double result;
    return tryBisection(f, a, b, tol, maxIter, result) ? result : double.nan;
}

/**
 * Finds a root of f using Newton's method
 */
double newton(scope double delegate(double) @safe pure f, 
              scope double delegate(double) @safe pure df, 
              double x0, double tol = 1e-10, size_t maxIter = 100) pure {
    double x = x0;
    
    foreach (iter; 0 .. maxIter) {
        double fx = f(x);
        double dfx = df(x);
        
        if (abs(fx) < tol) {
            return x;
        }
        
        double dx = fx / dfx;
        x -= dx;
        
        if (abs(dx) < tol) {
            return x;
        }
    }
    
    return x;
}

/**
 * Finds a root of f using the secant method
 */
double secant(scope double delegate(double) @safe pure f, double x0, double x1, double tol = 1e-10, size_t maxIter = 100) pure {
    double fx0 = f(x0);
    double fx1 = f(x1);
    
    foreach (iter; 0 .. maxIter) {
        if (abs(fx1) < tol) {
            return x1;
        }
        
        double x2 = x1 - fx1 * (x1 - x0) / (fx1 - fx0);
        
        if (abs(x2 - x1) < tol) {
            return x2;
        }
        
        x0 = x1;
        fx0 = fx1;
        x1 = x2;
        fx1 = f(x1);
    }
    
    return x1;
}

/**
 * Checked golden-section facade with a fixed 1000-iteration budget.
 * Numerical failure returns NaN.
 */
double goldenSectionSearch(scope double delegate(double) @safe pure f, double a, double b, double tol = 1e-10) pure {
    double result;
    return tryGoldenSectionMinimum(f, a, b, tol, 1000, result) ? result : double.nan;
}

/**
 * Gradient descent optimization
 */
Vector gradientDescent(scope Vector delegate(Vector) @safe pure grad, 
                       Vector x0, double alpha = 0.01, double tol = 1e-6, size_t maxIter = 1000) pure {
    auto x = Vector(x0.data);
    
    foreach (iter; 0 .. maxIter) {
        auto g = grad(x);
        if (g.norm() < tol) {
            break;
        }
        x = x - g * alpha;
    }
    
    return x;
}

@safe unittest {
    import std.math : isNaN;
    double delegate(double) @safe pure polynomial = (double x) => x * x - 2;
    double delegate(double) @safe pure identity = (double x) => x;
    double expected;
    assert(tryBisection(polynomial, 0, 2, 1e-10, 100, expected));
    assert(bisection(polynomial, 0, 2) == expected);
    assert(bisection(identity, 0, 1) == 0);
    assert(isNaN(bisection(polynomial, 2, 3)));
    assert(isNaN(bisection(polynomial, 0, 2, 1e-12, 1)));
}

@safe unittest {
    import std.exception : assertThrown;
    auto a = Matrix([[0.0, 2.0], [1.0, 3.0]]);
    auto result = solveLinearSystem(a, Vector([4.0, 5.0]));
    assert(abs(result.data[0] + 1) < 1e-12 && abs(result.data[1] - 2) < 1e-12);
    assertThrown(solveLinearSystem(Matrix([[1.0, 2.0], [2.0, 4.0]]), Vector([3.0, 6.0])));
}

@safe unittest {
    import std.math : isNaN;
    double delegate(double) @safe pure f = (double x) => (x-2)*(x-2);
    assert(abs(goldenSectionSearch(f, 0, 4) - 2) < 1e-8);
    assert(isNaN(goldenSectionSearch(f, 4, 0)));
    assert(isNaN(goldenSectionSearch(f, 0, 4, 0)));
}
