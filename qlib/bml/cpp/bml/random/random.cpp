#include <cmath>
#include <cstdint>
#include <memory>
#include <numeric>
#include <stdexcept>
#include <type_traits>
#include <variant>
#include <vector>

#include <bml/random/random.hpp>

namespace bml::random {

Registry<GeneratorVariant>& seed_registry() {
    static Registry<GeneratorVariant> reg("seed");
    return reg;
}

Registry<DistributionVariant>& rand_registry() {
    static Registry<DistributionVariant> reg("rand");
    return reg;
}

namespace {

template <typename Engine>
kx::K make_seed(kx::K seed_) {
    return kx::guard([&]() -> kx::K {
        const kx::J seed = kx::as_long(seed_);
        std::unique_ptr<Engine> eng;
        if constexpr (std::is_integral_v<typename Engine::result_type> &&
                      sizeof(typename Engine::result_type) == 8 &&
                      std::is_constructible_v<Engine, std::uint64_t>) {
            eng = std::make_unique<Engine>(static_cast<std::uint64_t>(seed));
        } else {
            eng = std::make_unique<Engine>(static_cast<std::uint32_t>(seed));
        }
        return kx::kj(seed_registry().insert(GeneratorVariant(std::move(eng))));
    });
}

template <typename Dist>
kx::K generate_samples(GeneratorVariant& gen_var, Dist& dist, kx::J n) {
    using ResultT = typename Dist::result_type;
    return std::visit(
        [&](auto& gen_ptr) -> kx::K {
            auto& gen = *gen_ptr;
            if constexpr (std::is_same_v<ResultT, bool>) {
                return kx::generate_bool_list(n, [&]() { return dist(gen); });
            } else if constexpr (std::is_integral_v<ResultT>) {
                return kx::generate_long_list(n, [&]() { return dist(gen); });
            } else {
                return kx::generate_float_list(n, [&]() { return dist(gen); });
            }
        },
        gen_var);
}

void require_positive(double v, const char* name) {
    if (!std::isfinite(v) || v <= 0.0) {
        throw std::domain_error(std::string("domain: ") + name + " must be finite and > 0");
    }
}

void require_non_negative(double v, const char* name) {
    if (!std::isfinite(v) || v < 0.0) {
        throw std::domain_error(std::string("domain: ") + name + " must be finite and >= 0");
    }
}

void require_finite(double v, const char* name) {
    if (!std::isfinite(v)) {
        throw std::domain_error(std::string("domain: ") + name + " must be finite");
    }
}

void require_prob_closed(double p, const char* name) {
    if (!std::isfinite(p) || p < 0.0 || p > 1.0) {
        throw std::domain_error(std::string("domain: ") + name + " must be in [0, 1]");
    }
}

void require_prob_open(double p, const char* name) {
    if (!std::isfinite(p) || p <= 0.0 || p >= 1.0) {
        throw std::domain_error(std::string("domain: ") + name + " must be in (0, 1)");
    }
}

void require_prob_half_open(double p, const char* name) {
    if (!std::isfinite(p) || p <= 0.0 || p > 1.0) {
        throw std::domain_error(std::string("domain: ") + name + " must be in (0, 1]");
    }
}

} // namespace
} // namespace bml::random

using namespace bml::random;

extern "C" {

// ---- 30 RNG Engines --------------------------------------------------------

#define BML_DEFINE_SEED(NAME) \
    kx::K bml_seed_##NAME(kx::K seed_) { return make_seed<boost::random::NAME>(seed_); }

BML_DEFINE_SEED(minstd_rand0)
BML_DEFINE_SEED(minstd_rand)
BML_DEFINE_SEED(rand48)
BML_DEFINE_SEED(ecuyer1988)
BML_DEFINE_SEED(knuth_b)
BML_DEFINE_SEED(kreutzer1986)
BML_DEFINE_SEED(taus88)
BML_DEFINE_SEED(hellekalek1995)
BML_DEFINE_SEED(mt11213b)
BML_DEFINE_SEED(mt19937)
BML_DEFINE_SEED(mt19937_64)
BML_DEFINE_SEED(lagged_fibonacci607)
BML_DEFINE_SEED(lagged_fibonacci1279)
BML_DEFINE_SEED(lagged_fibonacci2281)
BML_DEFINE_SEED(lagged_fibonacci3217)
BML_DEFINE_SEED(lagged_fibonacci4423)
BML_DEFINE_SEED(lagged_fibonacci9689)
BML_DEFINE_SEED(lagged_fibonacci19937)
BML_DEFINE_SEED(lagged_fibonacci23209)
BML_DEFINE_SEED(lagged_fibonacci44497)
BML_DEFINE_SEED(ranlux3)
BML_DEFINE_SEED(ranlux4)
BML_DEFINE_SEED(ranlux64_3)
BML_DEFINE_SEED(ranlux64_4)
BML_DEFINE_SEED(ranlux3_01)
BML_DEFINE_SEED(ranlux4_01)
BML_DEFINE_SEED(ranlux64_3_01)
BML_DEFINE_SEED(ranlux64_4_01)
BML_DEFINE_SEED(ranlux24)
BML_DEFINE_SEED(ranlux48)

#undef BML_DEFINE_SEED

kx::K bml_seed_del(kx::K handle_) {
    return kx::guard([&]() -> kx::K {
        return kx::kb(seed_registry().remove(kx::as_long(handle_)) ? 1 : 0);
    });
}

kx::K bml_seed_list(kx::K /*ignored*/) {
    return kx::guard([]() -> kx::K {
        return kx::make_long_list(seed_registry().list());
    });
}

kx::K bml_seed_clear(kx::K /*ignored*/) {
    return kx::guard([]() -> kx::K {
        return kx::kj(seed_registry().clear());
    });
}

// ---- 27 Random Distributions -----------------------------------------------

kx::K bml_rand_bernoulli(kx::K p_) {
    return kx::guard([&]() -> kx::K {
        double p = kx::as_double(p_);
        require_prob_closed(p, "p");
        return kx::kj(rand_registry().insert(boost::random::bernoulli_distribution<double>(p)));
    });
}

kx::K bml_rand_beta(kx::K alpha_, kx::K beta_) {
    return kx::guard([&]() -> kx::K {
        double a = kx::as_double(alpha_);
        double b = kx::as_double(beta_);
        require_positive(a, "alpha");
        require_positive(b, "beta");
        return kx::kj(rand_registry().insert(boost::random::beta_distribution<double>(a, b)));
    });
}

kx::K bml_rand_binomial(kx::K t_, kx::K p_) {
    return kx::guard([&]() -> kx::K {
        kx::J t = kx::as_long(t_);
        double p = kx::as_double(p_);
        if (t < 0) { throw std::domain_error("domain: t must be >= 0"); }
        require_prob_closed(p, "p");
        return kx::kj(rand_registry().insert(boost::random::binomial_distribution<kx::J, double>(t, p)));
    });
}

kx::K bml_rand_cauchy(kx::K median_, kx::K sigma_) {
    return kx::guard([&]() -> kx::K {
        double m = kx::as_double(median_);
        double s = kx::as_double(sigma_);
        require_finite(m, "median");
        require_positive(s, "sigma");
        return kx::kj(rand_registry().insert(boost::random::cauchy_distribution<double>(m, s)));
    });
}

kx::K bml_rand_chi_squared(kx::K n_) {
    return kx::guard([&]() -> kx::K {
        double n = kx::as_double(n_);
        require_positive(n, "n");
        return kx::kj(rand_registry().insert(boost::random::chi_squared_distribution<double>(n)));
    });
}

kx::K bml_rand_discrete(kx::K weights_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> w = kx::as_double_vec(weights_);
        if (w.empty()) { throw std::domain_error("domain: weights must be non-empty"); }
        double sum = 0.0;
        for (double v : w) {
            require_non_negative(v, "weight");
            sum += v;
        }
        if (sum <= 0.0) { throw std::domain_error("domain: weights must have positive sum"); }
        return kx::kj(rand_registry().insert(
            boost::random::discrete_distribution<kx::J, double>(w.begin(), w.end())));
    });
}

kx::K bml_rand_exponential(kx::K lambda_) {
    return kx::guard([&]() -> kx::K {
        double l = kx::as_double(lambda_);
        require_positive(l, "lambda");
        return kx::kj(rand_registry().insert(boost::random::exponential_distribution<double>(l)));
    });
}

kx::K bml_rand_extreme_value(kx::K a_, kx::K b_) {
    return kx::guard([&]() -> kx::K {
        double a = kx::as_double(a_);
        double b = kx::as_double(b_);
        require_finite(a, "a");
        require_positive(b, "b");
        return kx::kj(rand_registry().insert(boost::random::extreme_value_distribution<double>(a, b)));
    });
}

kx::K bml_rand_fisher_f(kx::K m_, kx::K n_) {
    return kx::guard([&]() -> kx::K {
        double m = kx::as_double(m_);
        double n = kx::as_double(n_);
        require_positive(m, "m");
        require_positive(n, "n");
        return kx::kj(rand_registry().insert(boost::random::fisher_f_distribution<double>(m, n)));
    });
}

kx::K bml_rand_gamma(kx::K alpha_, kx::K beta_) {
    return kx::guard([&]() -> kx::K {
        double a = kx::as_double(alpha_);
        double b = kx::as_double(beta_);
        require_positive(a, "alpha");
        require_positive(b, "beta");
        return kx::kj(rand_registry().insert(boost::random::gamma_distribution<double>(a, b)));
    });
}

kx::K bml_rand_geometric(kx::K p_) {
    return kx::guard([&]() -> kx::K {
        double p = kx::as_double(p_);
        require_prob_open(p, "p");
        return kx::kj(rand_registry().insert(boost::random::geometric_distribution<kx::J, double>(p)));
    });
}

kx::K bml_rand_hyperexponential(kx::K probs_, kx::K rates_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> p = kx::as_double_vec(probs_);
        std::vector<double> r = kx::as_double_vec(rates_);
        if (p.empty()) { throw std::domain_error("domain: probs must be non-empty"); }
        if (p.size() != r.size()) {
            throw std::invalid_argument("length: probs and rates must have equal length");
        }
        double sum = 0.0;
        for (double v : p) {
            require_non_negative(v, "prob");
            sum += v;
        }
        if (sum <= 0.0) { throw std::domain_error("domain: probs must have positive sum"); }
        for (double v : r) {
            require_positive(v, "rate");
        }
        return kx::kj(rand_registry().insert(
            boost::random::hyperexponential_distribution<double>(p.begin(), p.end(), r.begin(), r.end())));
    });
}

kx::K bml_rand_laplace(kx::K mean_, kx::K beta_) {
    return kx::guard([&]() -> kx::K {
        double m = kx::as_double(mean_);
        double b = kx::as_double(beta_);
        require_finite(m, "mean");
        require_positive(b, "beta");
        return kx::kj(rand_registry().insert(boost::random::laplace_distribution<double>(m, b)));
    });
}

kx::K bml_rand_lognormal(kx::K m_, kx::K s_) {
    return kx::guard([&]() -> kx::K {
        double m = kx::as_double(m_);
        double s = kx::as_double(s_);
        require_finite(m, "m");
        require_positive(s, "s");
        return kx::kj(rand_registry().insert(boost::random::lognormal_distribution<double>(m, s)));
    });
}

kx::K bml_rand_negative_binomial(kx::K k_, kx::K p_) {
    return kx::guard([&]() -> kx::K {
        kx::J k = kx::as_long(k_);
        double p = kx::as_double(p_);
        if (k <= 0) { throw std::domain_error("domain: k must be > 0"); }
        require_prob_half_open(p, "p");
        return kx::kj(rand_registry().insert(
            boost::random::negative_binomial_distribution<kx::J, double>(k, p)));
    });
}

kx::K bml_rand_non_central_chi_squared(kx::K k_, kx::K lambda_) {
    return kx::guard([&]() -> kx::K {
        double k = kx::as_double(k_);
        double l = kx::as_double(lambda_);
        require_positive(k, "k");
        require_non_negative(l, "lambda");
        return kx::kj(rand_registry().insert(
            boost::random::non_central_chi_squared_distribution<double>(k, l)));
    });
}

kx::K bml_rand_normal(kx::K mean_, kx::K sigma_) {
    return kx::guard([&]() -> kx::K {
        double m = kx::as_double(mean_);
        double s = kx::as_double(sigma_);
        require_finite(m, "mean");
        require_non_negative(s, "sigma");
        return kx::kj(rand_registry().insert(boost::random::normal_distribution<double>(m, s)));
    });
}

kx::K bml_rand_piecewise_constant(kx::K intervals_, kx::K weights_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> iv = kx::as_double_vec(intervals_);
        std::vector<double> w = kx::as_double_vec(weights_);
        if (iv.size() < 2) { throw std::domain_error("domain: intervals must have at least 2 points"); }
        if (w.size() != iv.size() - 1) {
            throw std::invalid_argument("length: weights length must equal count[intervals] - 1");
        }
        for (std::size_t i = 0; i < iv.size(); ++i) {
            require_finite(iv[i], "interval");
            if (i > 0 && iv[i] <= iv[i - 1]) {
                throw std::domain_error("domain: intervals must be strictly increasing");
            }
        }
        double sum = 0.0;
        for (double v : w) {
            require_non_negative(v, "weight");
            sum += v;
        }
        if (sum <= 0.0) { throw std::domain_error("domain: weights must have positive sum"); }
        return kx::kj(rand_registry().insert(
            boost::random::piecewise_constant_distribution<double>(iv.begin(), iv.end(), w.begin())));
    });
}

kx::K bml_rand_piecewise_linear(kx::K intervals_, kx::K densities_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> iv = kx::as_double_vec(intervals_);
        std::vector<double> d = kx::as_double_vec(densities_);
        if (iv.size() < 2) { throw std::domain_error("domain: intervals must have at least 2 points"); }
        if (d.size() != iv.size()) {
            throw std::invalid_argument("length: densities length must equal count[intervals]");
        }
        for (std::size_t i = 0; i < iv.size(); ++i) {
            require_finite(iv[i], "interval");
            if (i > 0 && iv[i] <= iv[i - 1]) {
                throw std::domain_error("domain: intervals must be strictly increasing");
            }
        }
        double area = 0.0;
        for (std::size_t i = 0; i < d.size(); ++i) {
            require_non_negative(d[i], "density");
            if (i > 0) {
                area += 0.5 * (d[i - 1] + d[i]) * (iv[i] - iv[i - 1]);
            }
        }
        if (area <= 0.0) { throw std::domain_error("domain: piecewise linear density area must be > 0"); }
        return kx::kj(rand_registry().insert(
            boost::random::piecewise_linear_distribution<double>(iv.begin(), iv.end(), d.begin())));
    });
}

kx::K bml_rand_poisson(kx::K mean_) {
    return kx::guard([&]() -> kx::K {
        double m = kx::as_double(mean_);
        require_positive(m, "mean");
        return kx::kj(rand_registry().insert(boost::random::poisson_distribution<kx::J, double>(m)));
    });
}

kx::K bml_rand_student_t(kx::K n_) {
    return kx::guard([&]() -> kx::K {
        double n = kx::as_double(n_);
        require_positive(n, "n");
        return kx::kj(rand_registry().insert(boost::random::student_t_distribution<double>(n)));
    });
}

kx::K bml_rand_triangle(kx::K a_, kx::K b_, kx::K c_) {
    return kx::guard([&]() -> kx::K {
        double a = kx::as_double(a_);
        double b = kx::as_double(b_);
        double c = kx::as_double(c_);
        require_finite(a, "a");
        require_finite(b, "b");
        require_finite(c, "c");
        if (!(a <= b && b <= c && a < c)) {
            throw std::domain_error("domain: require a <= b <= c and a < c");
        }
        return kx::kj(rand_registry().insert(boost::random::triangle_distribution<double>(a, b, c)));
    });
}

kx::K bml_rand_uniform_01(kx::K /*ignored*/) {
    return kx::guard([]() -> kx::K {
        return kx::kj(rand_registry().insert(boost::random::uniform_01<double>()));
    });
}

kx::K bml_rand_uniform_int(kx::K min_, kx::K max_) {
    return kx::guard([&]() -> kx::K {
        kx::J lo = kx::as_long(min_);
        kx::J hi = kx::as_long(max_);
        if (lo > hi) { throw std::domain_error("domain: min must be <= max"); }
        return kx::kj(rand_registry().insert(boost::random::uniform_int_distribution<kx::J>(lo, hi)));
    });
}

kx::K bml_rand_uniform_real(kx::K min_, kx::K max_) {
    return kx::guard([&]() -> kx::K {
        double lo = kx::as_double(min_);
        double hi = kx::as_double(max_);
        require_finite(lo, "min");
        require_finite(hi, "max");
        if (lo >= hi) { throw std::domain_error("domain: min must be < max"); }
        return kx::kj(rand_registry().insert(boost::random::uniform_real_distribution<double>(lo, hi)));
    });
}

kx::K bml_rand_uniform_smallint(kx::K min_, kx::K max_) {
    return kx::guard([&]() -> kx::K {
        kx::J lo = kx::as_long(min_);
        kx::J hi = kx::as_long(max_);
        if (lo > hi) { throw std::domain_error("domain: min must be <= max"); }
        return kx::kj(rand_registry().insert(boost::random::uniform_smallint<kx::J>(lo, hi)));
    });
}

kx::K bml_rand_weibull(kx::K a_, kx::K b_) {
    return kx::guard([&]() -> kx::K {
        double a = kx::as_double(a_);
        double b = kx::as_double(b_);
        require_positive(a, "a");
        require_positive(b, "b");
        return kx::kj(rand_registry().insert(boost::random::weibull_distribution<double>(a, b)));
    });
}

kx::K bml_rand_del(kx::K handle_) {
    return kx::guard([&]() -> kx::K {
        return kx::kb(rand_registry().remove(kx::as_long(handle_)) ? 1 : 0);
    });
}

kx::K bml_rand_list(kx::K /*ignored*/) {
    return kx::guard([]() -> kx::K {
        return kx::make_long_list(rand_registry().list());
    });
}

kx::K bml_rand_clear(kx::K /*ignored*/) {
    return kx::guard([]() -> kx::K {
        return kx::kj(rand_registry().clear());
    });
}

kx::K bml_rand_generate(kx::K seed_h_, kx::K dist_h_, kx::K n_) {
    return kx::guard([&]() -> kx::K {
        kx::J sh = kx::as_long(seed_h_);
        kx::J dh = kx::as_long(dist_h_);
        kx::J n = kx::as_long(n_);
        if (n < 0) { throw std::domain_error("domain: sample count n must be >= 0"); }
        return bml::with_two_unique(
            seed_registry(), sh, rand_registry(), dh,
            [&](GeneratorVariant& gen_var, DistributionVariant& dist_var) -> kx::K {
                return std::visit(
                    [&](auto& dist) -> kx::K { return generate_samples(gen_var, dist, n); },
                    dist_var);
            });
    });
}

} // extern "C"
