#include <algorithm>
#include <cmath>
#include <cstddef>
#include <iterator>
#include <numeric>
#include <stdexcept>
#include <utility>
#include <vector>

#include <boost/math/distributions/normal.hpp>
#include <boost/math/statistics/anderson_darling.hpp>
#include <boost/math/statistics/bivariate_statistics.hpp>
#include <boost/math/statistics/chatterjee_correlation.hpp>
#include <boost/math/statistics/linear_regression.hpp>
#include <boost/math/statistics/ljung_box.hpp>
#include <boost/math/statistics/runs_test.hpp>
#include <boost/math/statistics/signal_statistics.hpp>
#include <boost/math/statistics/t_test.hpp>
#include <boost/math/statistics/univariate_statistics.hpp>

#include <kdb/kdb.hpp>

namespace {

void require_min_size(std::size_t n, std::size_t min_n, const char* fn) {
    if (n < min_n) {
        throw std::domain_error(
            std::string("domain: ") + fn + " requires at least " + std::to_string(min_n) + " samples");
    }
}

void require_equal_size(std::size_t nx, std::size_t ny, std::size_t min_n, const char* fn) {
    if (nx != ny) {
        throw std::invalid_argument(std::string("length: ") + fn + " requires equal-length vectors");
    }
    require_min_size(nx, min_n, fn);
}

} // namespace

extern "C" {

// ---- Univariate Statistics -------------------------------------------------

kx::K bml_stat_mean(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 1, "mean");
        return kx::kf(boost::math::statistics::mean(x.begin(), x.end()));
    });
}

kx::K bml_stat_variance(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 1, "variance");
        return kx::kf(boost::math::statistics::variance(x.begin(), x.end()));
    });
}

kx::K bml_stat_sample_variance(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 2, "sample_variance");
        return kx::kf(boost::math::statistics::sample_variance(x.begin(), x.end()));
    });
}

kx::K bml_stat_mean_and_sample_variance(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 2, "mean_and_sample_variance");
        auto [mu, var] = boost::math::statistics::mean_and_sample_variance(x.begin(), x.end());
        return kx::make_dict({{"mean", mu}, {"variance", var}});
    });
}

kx::K bml_stat_skewness(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 1, "skewness");
        return kx::kf(boost::math::statistics::skewness(x.begin(), x.end()));
    });
}

kx::K bml_stat_kurtosis(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 1, "kurtosis");
        return kx::kf(boost::math::statistics::kurtosis(x.begin(), x.end()));
    });
}

kx::K bml_stat_excess_kurtosis(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 1, "excess_kurtosis");
        return kx::kf(boost::math::statistics::excess_kurtosis(x.begin(), x.end()));
    });
}

kx::K bml_stat_first_four_moments(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 1, "first_four_moments");
        auto [m1, m2, m3, m4] = boost::math::statistics::first_four_moments(x.begin(), x.end());
        return kx::make_dict({{"m1", m1}, {"m2", m2}, {"m3", m3}, {"m4", m4}});
    });
}

kx::K bml_stat_median(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        // Copy via as_double_vec so q's vector is never mutated in-place by Boost's nth_element.
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 1, "median");
        return kx::kf(boost::math::statistics::median(x.begin(), x.end()));
    });
}

kx::K bml_stat_interquartile_range(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 3, "interquartile_range");
        return kx::kf(boost::math::statistics::interquartile_range(x.begin(), x.end()));
    });
}

kx::K bml_stat_median_absolute_deviation(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 1, "median_absolute_deviation");
        return kx::kf(boost::math::statistics::median_absolute_deviation(x.begin(), x.end()));
    });
}

kx::K bml_stat_gini_coefficient(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 1, "gini_coefficient");
        double sum = 0.0;
        for (double v : x) {
            if (v < 0.0) { throw std::domain_error("domain: gini_coefficient requires non-negative values"); }
            sum += v;
        }
        if (sum == 0.0) { return kx::kf(0.0); }
        return kx::kf(boost::math::statistics::gini_coefficient(x.begin(), x.end()));
    });
}

kx::K bml_stat_sample_gini_coefficient(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 2, "sample_gini_coefficient");
        double sum = 0.0;
        for (double v : x) {
            if (v < 0.0) { throw std::domain_error("domain: sample_gini_coefficient requires non-negative values"); }
            sum += v;
        }
        if (sum == 0.0) { return kx::kf(0.0); }
        return kx::kf(boost::math::statistics::sample_gini_coefficient(x.begin(), x.end()));
    });
}

kx::K bml_stat_absolute_gini_coefficient(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 2, "absolute_gini_coefficient");
        return kx::kf(boost::math::statistics::absolute_gini_coefficient(x.begin(), x.end()));
    });
}

kx::K bml_stat_mode(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 1, "mode");
        std::sort(x.begin(), x.end());
        std::vector<double> modes;
        boost::math::statistics::mode(x.begin(), x.end(), std::back_inserter(modes));
        return kx::make_float_list(modes);
    });
}

// ---- Bivariate & Linear Regression -----------------------------------------

kx::K bml_stat_covariance(kx::K x_, kx::K y_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        std::vector<double> y = kx::as_double_vec(y_);
        require_equal_size(x.size(), y.size(), 1, "covariance");
        return kx::kf(boost::math::statistics::covariance(x, y));
    });
}

kx::K bml_stat_means_and_covariance(kx::K x_, kx::K y_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        std::vector<double> y = kx::as_double_vec(y_);
        require_equal_size(x.size(), y.size(), 1, "means_and_covariance");
        auto [m1, m2, cov] = boost::math::statistics::means_and_covariance(x, y);
        return kx::make_dict({{"m1", m1}, {"m2", m2}, {"cov", cov}});
    });
}

kx::K bml_stat_correlation_coefficient(kx::K x_, kx::K y_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        std::vector<double> y = kx::as_double_vec(y_);
        require_equal_size(x.size(), y.size(), 1, "correlation_coefficient");
        return kx::kf(boost::math::statistics::correlation_coefficient(x, y));
    });
}

kx::K bml_stat_chatterjee_correlation(kx::K x_, kx::K y_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        std::vector<double> y = kx::as_double_vec(y_);
        require_equal_size(x.size(), y.size(), 2, "chatterjee_correlation");
        std::vector<std::size_t> idx(x.size());
        std::iota(idx.begin(), idx.end(), 0);
        std::stable_sort(idx.begin(), idx.end(), [&](std::size_t a, std::size_t b) { return x[a] < x[b]; });
        std::vector<double> xs(x.size()), ys(y.size());
        for (std::size_t i = 0; i < idx.size(); ++i) {
            xs[i] = x[idx[i]];
            ys[i] = y[idx[i]];
        }
        return kx::kf(boost::math::statistics::chatterjee_correlation(xs, ys));
    });
}

kx::K bml_stat_simple_ordinary_least_squares(kx::K x_, kx::K y_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        std::vector<double> y = kx::as_double_vec(y_);
        require_equal_size(x.size(), y.size(), 2, "simple_ordinary_least_squares");
        auto [c0, c1] = boost::math::statistics::simple_ordinary_least_squares(x, y);
        return kx::make_dict({{"intercept", c0}, {"slope", c1}});
    });
}

kx::K bml_stat_simple_ordinary_least_squares_with_R_squared(kx::K x_, kx::K y_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        std::vector<double> y = kx::as_double_vec(y_);
        require_equal_size(x.size(), y.size(), 2, "simple_ordinary_least_squares_with_R_squared");
        auto [c0, c1, r2] = boost::math::statistics::simple_ordinary_least_squares_with_R_squared(x, y);
        return kx::make_dict({{"intercept", c0}, {"slope", c1}, {"r_squared", r2}});
    });
}

// ---- Hypothesis Tests ------------------------------------------------------

kx::K bml_stat_one_sample_t_test(kx::K x_, kx::K assumed_mean_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 2, "one_sample_t_test");
        double mu0 = kx::as_double(assumed_mean_);
        auto [mu, var] = boost::math::statistics::mean_and_sample_variance(x.begin(), x.end());
        if (var <= 0.0) {
            throw std::domain_error("domain: one_sample_t_test requires positive sample variance");
        }
        auto [t, p] = boost::math::statistics::one_sample_t_test(mu, var, static_cast<double>(x.size()), mu0);
        return kx::make_dict({{"t", t}, {"p", p}});
    });
}

kx::K bml_stat_two_sample_t_test(kx::K x_, kx::K y_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        std::vector<double> y = kx::as_double_vec(y_);
        require_min_size(x.size(), 2, "two_sample_t_test");
        require_min_size(y.size(), 2, "two_sample_t_test");
        double vx = boost::math::statistics::sample_variance(x.begin(), x.end());
        double vy = boost::math::statistics::sample_variance(y.begin(), y.end());
        if (vx <= 0.0 && vy <= 0.0) {
            throw std::domain_error("domain: two_sample_t_test requires positive variance in at least one sample");
        }
        auto [t, p] = boost::math::statistics::two_sample_t_test(x, y);
        return kx::make_dict({{"t", t}, {"p", p}});
    });
}

kx::K bml_stat_paired_samples_t_test(kx::K x_, kx::K y_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        std::vector<double> y = kx::as_double_vec(y_);
        require_equal_size(x.size(), y.size(), 2, "paired_samples_t_test");
        std::vector<double> diff(x.size());
        for (std::size_t i = 0; i < x.size(); ++i) { diff[i] = x[i] - y[i]; }
        if (boost::math::statistics::sample_variance(diff.begin(), diff.end()) <= 0.0) {
            throw std::domain_error("domain: paired_samples_t_test requires non-constant differences");
        }
        auto [t, p] = boost::math::statistics::paired_samples_t_test(x, y);
        return kx::make_dict({{"t", t}, {"p", p}});
    });
}

kx::K bml_stat_one_sample_z_test(kx::K x_, kx::K assumed_mean_, kx::K assumed_sd_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 1, "one_sample_z_test");
        double mu0 = kx::as_double(assumed_mean_);
        double sd0 = kx::as_double(assumed_sd_);
        if (!std::isfinite(sd0) || sd0 <= 0.0) {
            throw std::domain_error("domain: assumed_sd must be finite and > 0");
        }
        double mu = boost::math::statistics::mean(x.begin(), x.end());
        double z = (mu - mu0) / (sd0 / std::sqrt(static_cast<double>(x.size())));
        boost::math::normal_distribution<double> norm(0.0, 1.0);
        double p = 2.0 * boost::math::cdf(norm, -std::abs(z));
        return kx::make_dict({{"z", z}, {"p", p}});
    });
}

kx::K bml_stat_two_sample_z_test(kx::K x_, kx::K y_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        std::vector<double> y = kx::as_double_vec(y_);
        require_min_size(x.size(), 2, "two_sample_z_test");
        require_min_size(y.size(), 2, "two_sample_z_test");
        auto [m1, v1] = boost::math::statistics::mean_and_sample_variance(x.begin(), x.end());
        auto [m2, v2] = boost::math::statistics::mean_and_sample_variance(y.begin(), y.end());
        double se = std::sqrt(v1 / static_cast<double>(x.size()) + v2 / static_cast<double>(y.size()));
        if (se <= 0.0) {
            throw std::domain_error("domain: combined standard error must be > 0");
        }
        double z = (m1 - m2) / se;
        boost::math::normal_distribution<double> norm(0.0, 1.0);
        double p = 2.0 * boost::math::cdf(norm, -std::abs(z));
        return kx::make_dict({{"z", z}, {"p", p}});
    });
}

kx::K bml_stat_anderson_darling_normality_statistic(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 2, "anderson_darling_normality_statistic");
        if (boost::math::statistics::sample_variance(x.begin(), x.end()) <= 0.0) {
            throw std::domain_error("domain: anderson_darling_normality_statistic requires positive variance");
        }
        std::sort(x.begin(), x.end());
        return kx::kf(boost::math::statistics::anderson_darling_normality_statistic(x));
    });
}

kx::K bml_stat_ljung_box(kx::K x_, kx::K lags_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 2, "ljung_box");
        if (boost::math::statistics::variance(x.begin(), x.end()) <= 0.0) {
            throw std::domain_error("domain: ljung_box requires positive variance");
        }
        kx::J lags = kx::as_long(lags_);
        auto [q, p] = boost::math::statistics::ljung_box(x, static_cast<std::int64_t>(lags));
        return kx::make_dict({{"q", q}, {"p", p}});
    });
}

kx::K bml_stat_runs_above_and_below_median(kx::K x_) {
    return kx::guard([&]() -> kx::K {
        std::vector<double> x = kx::as_double_vec(x_);
        require_min_size(x.size(), 2, "runs_above_and_below_median");
        if (boost::math::statistics::variance(x.begin(), x.end()) <= 0.0) {
            throw std::domain_error("domain: runs_above_and_below_median requires non-constant samples");
        }
        auto [z, p] = boost::math::statistics::runs_above_and_below_median(x);
        return kx::make_dict({{"z", z}, {"p", p}});
    });
}

} // extern "C"
