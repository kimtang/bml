#include <cmath>
#include <limits>
#include <stdexcept>
#include <vector>

#include <boost/math/special_functions/bessel.hpp>
#include <boost/math/special_functions/beta.hpp>
#include <boost/math/special_functions/binomial.hpp>
#include <boost/math/special_functions/cbrt.hpp>
#include <boost/math/special_functions/digamma.hpp>
#include <boost/math/special_functions/erf.hpp>
#include <boost/math/special_functions/expint.hpp>
#include <boost/math/special_functions/expm1.hpp>
#include <boost/math/special_functions/factorials.hpp>
#include <boost/math/special_functions/gamma.hpp>
#include <boost/math/special_functions/hypot.hpp>
#include <boost/math/special_functions/lambert_w.hpp>
#include <boost/math/special_functions/log1p.hpp>
#include <boost/math/special_functions/logsumexp.hpp>
#include <boost/math/special_functions/owens_t.hpp>
#include <boost/math/special_functions/polygamma.hpp>
#include <boost/math/special_functions/sinc.hpp>
#include <boost/math/special_functions/trigamma.hpp>
#include <boost/math/special_functions/zeta.hpp>

#include <kdb/kdb.hpp>

namespace {

unsigned to_nonneg_uint(double v, const char* name) {
    if (!std::isfinite(v) || v < 0.0 || std::floor(v) != v ||
        v > static_cast<double>(std::numeric_limits<unsigned>::max())) {
        throw std::domain_error(std::string("domain: ") + name + " must be a non-negative integer");
    }
    return static_cast<unsigned>(v);
}

int to_int(double v, const char* name) {
    if (!std::isfinite(v) || std::floor(v) != v ||
        v < static_cast<double>(std::numeric_limits<int>::min()) ||
        v > static_cast<double>(std::numeric_limits<int>::max())) {
        throw std::domain_error(std::string("domain: ") + name + " must be an integer");
    }
    return static_cast<int>(v);
}

} // namespace

extern "C" {

// ---- Error Functions -------------------------------------------------------

kx::K bml_spfn_erf(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) { return boost::math::erf(v); });
    });
}

kx::K bml_spfn_erfc(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) { return boost::math::erfc(v); });
    });
}

kx::K bml_spfn_erf_inv(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) { return boost::math::erf_inv(v); });
    });
}

kx::K bml_spfn_erfc_inv(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) { return boost::math::erfc_inv(v); });
    });
}

// ---- Gamma & Polygamma Functions -------------------------------------------

kx::K bml_spfn_tgamma(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) { return boost::math::tgamma(v); });
    });
}

kx::K bml_spfn_lgamma(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) { return boost::math::lgamma(v); });
    });
}

kx::K bml_spfn_digamma(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) { return boost::math::digamma(v); });
    });
}

kx::K bml_spfn_trigamma(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) { return boost::math::trigamma(v); });
    });
}

kx::K bml_spfn_polygamma(kx::K n_, kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(n_, x_, [](double n, double x) {
            int order = to_int(n, "n");
            if (order < 0) { throw std::domain_error("domain: polygamma order n must be >= 0"); }
            return boost::math::polygamma(order, x);
        });
    });
}

kx::K bml_spfn_tgamma_ratio(kx::K a_, kx::K b_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(a_, b_, [](double a, double b) { return boost::math::tgamma_ratio(a, b); });
    });
}

kx::K bml_spfn_tgamma_lower(kx::K a_, kx::K z_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(a_, z_, [](double a, double z) { return boost::math::tgamma_lower(a, z); });
    });
}

kx::K bml_spfn_tgamma_upper(kx::K a_, kx::K z_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(a_, z_, [](double a, double z) { return boost::math::tgamma(a, z); });
    });
}

kx::K bml_spfn_gamma_p(kx::K a_, kx::K z_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(a_, z_, [](double a, double z) { return boost::math::gamma_p(a, z); });
    });
}

kx::K bml_spfn_gamma_q(kx::K a_, kx::K z_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(a_, z_, [](double a, double z) { return boost::math::gamma_q(a, z); });
    });
}

kx::K bml_spfn_gamma_p_inv(kx::K a_, kx::K p_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(a_, p_, [](double a, double p) { return boost::math::gamma_p_inv(a, p); });
    });
}

kx::K bml_spfn_gamma_q_inv(kx::K a_, kx::K q_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(a_, q_, [](double a, double q) { return boost::math::gamma_q_inv(a, q); });
    });
}

// ---- Beta Functions --------------------------------------------------------

kx::K bml_spfn_beta(kx::K a_, kx::K b_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(a_, b_, [](double a, double b) { return boost::math::beta(a, b); });
    });
}

kx::K bml_spfn_ibeta(kx::K a_, kx::K b_, kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_ternary(a_, b_, x_, [](double a, double b, double x) {
            return boost::math::ibeta(a, b, x);
        });
    });
}

kx::K bml_spfn_ibetac(kx::K a_, kx::K b_, kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_ternary(a_, b_, x_, [](double a, double b, double x) {
            return boost::math::ibetac(a, b, x);
        });
    });
}

kx::K bml_spfn_ibeta_inv(kx::K a_, kx::K b_, kx::K p_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_ternary(a_, b_, p_, [](double a, double b, double p) {
            return boost::math::ibeta_inv(a, b, p);
        });
    });
}

kx::K bml_spfn_ibetac_inv(kx::K a_, kx::K b_, kx::K q_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_ternary(a_, b_, q_, [](double a, double b, double q) {
            return boost::math::ibetac_inv(a, b, q);
        });
    });
}

// ---- Bessel Functions ------------------------------------------------------

kx::K bml_spfn_cyl_bessel_j(kx::K v_, kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(v_, x_, [](double v, double x) { return boost::math::cyl_bessel_j(v, x); });
    });
}

kx::K bml_spfn_cyl_bessel_y(kx::K v_, kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(v_, x_, [](double v, double x) { return boost::math::cyl_neumann(v, x); });
    });
}

kx::K bml_spfn_cyl_bessel_i(kx::K v_, kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(v_, x_, [](double v, double x) { return boost::math::cyl_bessel_i(v, x); });
    });
}

kx::K bml_spfn_cyl_bessel_k(kx::K v_, kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(v_, x_, [](double v, double x) { return boost::math::cyl_bessel_k(v, x); });
    });
}

// ---- Zeta, Lambert W, Owens T, Expint --------------------------------------

kx::K bml_spfn_zeta(kx::K z_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(z_, [](double z) { return boost::math::zeta(z); });
    });
}

kx::K bml_spfn_lambert_w0(kx::K z_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(z_, [](double z) { return boost::math::lambert_w0(z); });
    });
}

kx::K bml_spfn_lambert_wm1(kx::K z_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(z_, [](double z) { return boost::math::lambert_wm1(z); });
    });
}

kx::K bml_spfn_owens_t(kx::K h_, kx::K a_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(h_, a_, [](double h, double a) { return boost::math::owens_t(h, a); });
    });
}

kx::K bml_spfn_expint(kx::K z_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(z_, [](double z) { return boost::math::expint(z); });
    });
}

// ---- Combinatorics & Elementary --------------------------------------------

kx::K bml_spfn_factorial(kx::K n_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(n_, [](double n) {
            return boost::math::factorial<double>(to_nonneg_uint(n, "n"));
        });
    });
}

kx::K bml_spfn_binomial_coefficient(kx::K n_, kx::K k_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(n_, k_, [](double n, double k) {
            unsigned un = to_nonneg_uint(n, "n");
            unsigned uk = to_nonneg_uint(k, "k");
            if (uk > un) { throw std::domain_error("domain: k must be <= n"); }
            return boost::math::binomial_coefficient<double>(un, uk);
        });
    });
}

kx::K bml_spfn_rising_factorial(kx::K x_, kx::K n_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(x_, n_, [](double x, double n) {
            return boost::math::rising_factorial(x, to_int(n, "n"));
        });
    });
}

kx::K bml_spfn_falling_factorial(kx::K x_, kx::K n_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(x_, n_, [](double x, double n) {
            return boost::math::falling_factorial(x, to_nonneg_uint(n, "n"));
        });
    });
}

kx::K bml_spfn_expm1(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) { return boost::math::expm1(v); });
    });
}

kx::K bml_spfn_log1p(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) { return boost::math::log1p(v); });
    });
}

kx::K bml_spfn_cbrt(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) { return boost::math::cbrt(v); });
    });
}

kx::K bml_spfn_hypot(kx::K x_, kx::K y_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(x_, y_, [](double x, double y) { return boost::math::hypot(x, y); });
    });
}

kx::K bml_spfn_sinc_pi(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) { return boost::math::sinc_pi(v); });
    });
}

kx::K bml_spfn_logaddexp(kx::K x_, kx::K y_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_binary(x_, y_, [](double x, double y) { return boost::math::logaddexp(x, y); });
    });
}

kx::K bml_spfn_logsumexp(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        if (x.empty()) { throw std::domain_error("domain: logsumexp requires a non-empty vector"); }
        return kx::kf(boost::math::logsumexp(x));
    });
}

// ---- Hyperbolic, Normal, & ML Activations ----------------------------------

kx::K bml_spfn_sinh(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) {
            const double r = std::sinh(v);
            if (!std::isfinite(r)) throw std::overflow_error("overflow: sinh");
            return r;
        });
    });
}

kx::K bml_spfn_cosh(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) {
            const double r = std::cosh(v);
            if (!std::isfinite(r)) throw std::overflow_error("overflow: cosh");
            return r;
        });
    });
}

kx::K bml_spfn_tanh(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) { return std::tanh(v); });
    });
}

kx::K bml_spfn_ncdf(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        constexpr double kInvSqrt2 = 0.70710678118654752440084436210485;
        return kx::map_unary(x_, [](double v) { return 0.5 * boost::math::erfc(-v * kInvSqrt2); });
    });
}

kx::K bml_spfn_npdf(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        constexpr double kInvSqrt2Pi = 0.39894228040143267793994605993438;
        return kx::map_unary(x_, [](double v) { return kInvSqrt2Pi * std::exp(-0.5 * v * v); });
    });
}

kx::K bml_spfn_sigmoid(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) {
            if (v >= 0.0) {
                return 1.0 / (1.0 + std::exp(-v));
            }
            const double e = std::exp(v);
            return e / (1.0 + e);
        });
    });
}

kx::K bml_spfn_softplus(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        return kx::map_unary(x_, [](double v) {
            return (v > 0.0 ? v : 0.0) + boost::math::log1p(std::exp(-std::abs(v)));
        });
    });
}

} // extern "C"
