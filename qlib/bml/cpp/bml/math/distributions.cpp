#define BOOST_MATH_ASSERT_UNDEFINED_POLICY false

#include <limits>
#include <stdexcept>
#include <variant>

#include <bml/math/distributions.hpp>

namespace bml::math {

Registry<DistributionVariant>& dist_registry() {
    static Registry<DistributionVariant> reg("dist");
    return reg;
}

namespace {

template <typename Dist>
kx::K make_dist_1f(kx::K a0) {
    return kx::guard([&]() -> kx::K {
        double p0 = kx::as_double(a0);
        return kx::kj(dist_registry().insert(Dist(p0)));
    });
}

template <typename Dist>
kx::K make_dist_2f(kx::K a0, kx::K a1) {
    return kx::guard([&]() -> kx::K {
        double p0 = kx::as_double(a0);
        double p1 = kx::as_double(a1);
        return kx::kj(dist_registry().insert(Dist(p0, p1)));
    });
}

template <typename Dist>
kx::K make_dist_3f(kx::K a0, kx::K a1, kx::K a2) {
    return kx::guard([&]() -> kx::K {
        double p0 = kx::as_double(a0);
        double p1 = kx::as_double(a1);
        double p2 = kx::as_double(a2);
        return kx::kj(dist_registry().insert(Dist(p0, p1, p2)));
    });
}

template <typename Fn>
kx::K eval_dist_vec(kx::K handle_, kx::K x_, Fn&& fn) {
    return kx::guard([&]() -> kx::K {
        const auto dist_var = dist_registry().copy_value(kx::as_long(handle_));
        return std::visit(
            [&](const auto& dist) -> kx::K {
                return kx::map_unary(x_, [&](double v) -> double { return fn(dist, v); });
            },
            dist_var);
    });
}

template <typename Fn>
kx::K eval_dist_scalar(kx::K handle_, Fn&& fn) {
    return kx::guard([&]() -> kx::K {
        const auto dist_var = dist_registry().copy_value(kx::as_long(handle_));
        return std::visit(
            [&](const auto& dist) -> kx::K { return kx::kf(fn(dist)); },
            dist_var);
    });
}

} // namespace
} // namespace bml::math

using namespace bml::math;

extern "C" {

// ---- 37 Boost.Math Distributions -------------------------------------------

kx::K bml_dist_arcsine(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::arcsine_distribution<double>>(a0, a1);
}
kx::K bml_dist_bernoulli(kx::K a0) {
    return make_dist_1f<boost::math::bernoulli_distribution<double>>(a0);
}
kx::K bml_dist_beta(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::beta_distribution<double>>(a0, a1);
}
kx::K bml_dist_binomial(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::binomial_distribution<double>>(a0, a1);
}
kx::K bml_dist_cauchy(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::cauchy_distribution<double>>(a0, a1);
}
kx::K bml_dist_chi_squared(kx::K a0) {
    return make_dist_1f<boost::math::chi_squared_distribution<double>>(a0);
}
kx::K bml_dist_exponential(kx::K a0) {
    return make_dist_1f<boost::math::exponential_distribution<double>>(a0);
}
kx::K bml_dist_extreme_value(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::extreme_value_distribution<double>>(a0, a1);
}
kx::K bml_dist_fisher_f(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::fisher_f_distribution<double>>(a0, a1);
}
kx::K bml_dist_gamma(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::gamma_distribution<double>>(a0, a1);
}
kx::K bml_dist_geometric(kx::K a0) {
    return make_dist_1f<boost::math::geometric_distribution<double>>(a0);
}
kx::K bml_dist_holtsmark(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::holtsmark_distribution<double>>(a0, a1);
}
kx::K bml_dist_hypergeometric(kx::K r_, kx::K n_, kx::K N_) {
    return kx::guard([&]() -> kx::K {
        kx::J r = kx::as_long(r_);
        kx::J n = kx::as_long(n_);
        kx::J N = kx::as_long(N_);
        if (r < 0 || n < 0 || N < 0) {
            throw std::domain_error("domain: hypergeometric parameters (r, n, N) must be >= 0");
        }
        constexpr kx::J umax = static_cast<kx::J>(std::numeric_limits<unsigned>::max());
        if (r > umax || n > umax || N > umax) {
            throw std::domain_error("domain: hypergeometric parameters exceed unsigned int range");
        }
        return kx::kj(dist_registry().insert(boost::math::hypergeometric_distribution<double>(
            static_cast<unsigned>(r), static_cast<unsigned>(n), static_cast<unsigned>(N))));
    });
}
kx::K bml_dist_inverse_chi_squared(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::inverse_chi_squared_distribution<double>>(a0, a1);
}
kx::K bml_dist_inverse_gamma(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::inverse_gamma_distribution<double>>(a0, a1);
}
kx::K bml_dist_inverse_gaussian(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::inverse_gaussian_distribution<double>>(a0, a1);
}
kx::K bml_dist_kolmogorov_smirnov(kx::K a0) {
    return make_dist_1f<boost::math::kolmogorov_smirnov_distribution<double>>(a0);
}
kx::K bml_dist_landau(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::landau_distribution<double>>(a0, a1);
}
kx::K bml_dist_laplace(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::laplace_distribution<double>>(a0, a1);
}
kx::K bml_dist_logistic(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::logistic_distribution<double>>(a0, a1);
}
kx::K bml_dist_lognormal(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::lognormal_distribution<double>>(a0, a1);
}
kx::K bml_dist_mapairy(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::mapairy_distribution<double>>(a0, a1);
}
kx::K bml_dist_negative_binomial(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::negative_binomial_distribution<double>>(a0, a1);
}
kx::K bml_dist_non_central_beta(kx::K a0, kx::K a1, kx::K a2) {
    return make_dist_3f<boost::math::non_central_beta_distribution<double>>(a0, a1, a2);
}
kx::K bml_dist_non_central_chi_squared(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::non_central_chi_squared_distribution<double>>(a0, a1);
}
kx::K bml_dist_non_central_f(kx::K a0, kx::K a1, kx::K a2) {
    return make_dist_3f<boost::math::non_central_f_distribution<double>>(a0, a1, a2);
}
kx::K bml_dist_non_central_t(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::non_central_t_distribution<double>>(a0, a1);
}
kx::K bml_dist_normal(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::normal_distribution<double>>(a0, a1);
}
kx::K bml_dist_pareto(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::pareto_distribution<double>>(a0, a1);
}
kx::K bml_dist_poisson(kx::K a0) {
    return make_dist_1f<boost::math::poisson_distribution<double>>(a0);
}
kx::K bml_dist_rayleigh(kx::K a0) {
    return make_dist_1f<boost::math::rayleigh_distribution<double>>(a0);
}
kx::K bml_dist_saspoint5(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::saspoint5_distribution<double>>(a0, a1);
}
kx::K bml_dist_skew_normal(kx::K a0, kx::K a1, kx::K a2) {
    return make_dist_3f<boost::math::skew_normal_distribution<double>>(a0, a1, a2);
}
kx::K bml_dist_students_t(kx::K a0) {
    return make_dist_1f<boost::math::students_t_distribution<double>>(a0);
}
kx::K bml_dist_triangular(kx::K a0, kx::K a1, kx::K a2) {
    return make_dist_3f<boost::math::triangular_distribution<double>>(a0, a1, a2);
}
kx::K bml_dist_uniform(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::uniform_distribution<double>>(a0, a1);
}
kx::K bml_dist_weibull(kx::K a0, kx::K a1) {
    return make_dist_2f<boost::math::weibull_distribution<double>>(a0, a1);
}

// ---- Elementwise Evaluators ------------------------------------------------

kx::K bml_dist_cdf(kx::K d_, kx::K x_) {
    return eval_dist_vec(d_, x_, [](const auto& d, double v) { return boost::math::cdf(d, v); });
}

kx::K bml_dist_cdf_comp(kx::K d_, kx::K x_) {
    return eval_dist_vec(
        d_, x_, [](const auto& d, double v) { return boost::math::cdf(boost::math::complement(d, v)); });
}

kx::K bml_dist_pdf(kx::K d_, kx::K x_) {
    return eval_dist_vec(d_, x_, [](const auto& d, double v) { return boost::math::pdf(d, v); });
}

kx::K bml_dist_quantile(kx::K d_, kx::K x_) {
    return eval_dist_vec(d_, x_, [](const auto& d, double v) { return boost::math::quantile(d, v); });
}

kx::K bml_dist_quantile_comp(kx::K d_, kx::K x_) {
    return eval_dist_vec(
        d_, x_, [](const auto& d, double v) { return boost::math::quantile(boost::math::complement(d, v)); });
}

kx::K bml_dist_hazard(kx::K d_, kx::K x_) {
    return eval_dist_vec(d_, x_, [](const auto& d, double v) { return boost::math::hazard(d, v); });
}

kx::K bml_dist_chf(kx::K d_, kx::K x_) {
    return eval_dist_vec(d_, x_, [](const auto& d, double v) { return boost::math::chf(d, v); });
}

// ---- Scalar Moments & Domain Properties ------------------------------------

kx::K bml_dist_mean(kx::K d_) {
    return eval_dist_scalar(d_, [](const auto& d) { return boost::math::mean(d); });
}

kx::K bml_dist_median(kx::K d_) {
    return eval_dist_scalar(d_, [](const auto& d) { return boost::math::median(d); });
}

kx::K bml_dist_mode(kx::K d_) {
    return eval_dist_scalar(d_, [](const auto& d) { return boost::math::mode(d); });
}

kx::K bml_dist_standard_deviation(kx::K d_) {
    return eval_dist_scalar(d_, [](const auto& d) { return boost::math::standard_deviation(d); });
}

kx::K bml_dist_variance(kx::K d_) {
    return eval_dist_scalar(d_, [](const auto& d) { return boost::math::variance(d); });
}

kx::K bml_dist_skewness(kx::K d_) {
    return eval_dist_scalar(d_, [](const auto& d) { return boost::math::skewness(d); });
}

kx::K bml_dist_kurtosis(kx::K d_) {
    return eval_dist_scalar(d_, [](const auto& d) { return boost::math::kurtosis(d); });
}

kx::K bml_dist_kurtosis_excess(kx::K d_) {
    return eval_dist_scalar(d_, [](const auto& d) { return boost::math::kurtosis_excess(d); });
}

kx::K bml_dist_support(kx::K d_) {
    return kx::guard([&]() -> kx::K {
        const auto dist_var = dist_registry().copy_value(kx::as_long(d_));
        return std::visit(
            [](const auto& dist) -> kx::K {
                auto p = boost::math::support(dist);
                return kx::make_float_list({static_cast<double>(p.first), static_cast<double>(p.second)});
            },
            dist_var);
    });
}

kx::K bml_dist_range(kx::K d_) {
    return kx::guard([&]() -> kx::K {
        const auto dist_var = dist_registry().copy_value(kx::as_long(d_));
        return std::visit(
            [](const auto& dist) -> kx::K {
                auto p = boost::math::range(dist);
                return kx::make_float_list({static_cast<double>(p.first), static_cast<double>(p.second)});
            },
            dist_var);
    });
}

// ---- Lifecycle -------------------------------------------------------------

kx::K bml_dist_del(kx::K handle_) {
    return kx::guard([&]() -> kx::K {
        return kx::kb(dist_registry().remove(kx::as_long(handle_)) ? 1 : 0);
    });
}

kx::K bml_dist_list(kx::K /*ignored*/) {
    return kx::guard([]() -> kx::K {
        return kx::make_long_list(dist_registry().list());
    });
}

kx::K bml_dist_clear(kx::K /*ignored*/) {
    return kx::guard([]() -> kx::K {
        return kx::kj(dist_registry().clear());
    });
}

} // extern "C"
