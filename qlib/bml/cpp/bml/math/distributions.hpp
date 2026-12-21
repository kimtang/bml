#ifndef BML_MATH_DISTRIBUTIONS_HPP
#define BML_MATH_DISTRIBUTIONS_HPP

#ifndef BOOST_MATH_ASSERT_UNDEFINED_POLICY
#define BOOST_MATH_ASSERT_UNDEFINED_POLICY false
#endif

#include <variant>

#include <boost/math/distributions.hpp>

#include <bml/registry.hpp>
#include <kdb/kdb.hpp>

namespace bml::math {

using DistributionVariant = std::variant<
    boost::math::arcsine_distribution<double>,
    boost::math::bernoulli_distribution<double>,
    boost::math::beta_distribution<double>,
    boost::math::binomial_distribution<double>,
    boost::math::cauchy_distribution<double>,
    boost::math::chi_squared_distribution<double>,
    boost::math::exponential_distribution<double>,
    boost::math::extreme_value_distribution<double>,
    boost::math::fisher_f_distribution<double>,
    boost::math::gamma_distribution<double>,
    boost::math::geometric_distribution<double>,
    boost::math::holtsmark_distribution<double>,
    boost::math::hypergeometric_distribution<double>,
    boost::math::inverse_chi_squared_distribution<double>,
    boost::math::inverse_gamma_distribution<double>,
    boost::math::inverse_gaussian_distribution<double>,
    boost::math::kolmogorov_smirnov_distribution<double>,
    boost::math::landau_distribution<double>,
    boost::math::laplace_distribution<double>,
    boost::math::logistic_distribution<double>,
    boost::math::lognormal_distribution<double>,
    boost::math::mapairy_distribution<double>,
    boost::math::negative_binomial_distribution<double>,
    boost::math::non_central_beta_distribution<double>,
    boost::math::non_central_chi_squared_distribution<double>,
    boost::math::non_central_f_distribution<double>,
    boost::math::non_central_t_distribution<double>,
    boost::math::normal_distribution<double>,
    boost::math::pareto_distribution<double>,
    boost::math::poisson_distribution<double>,
    boost::math::rayleigh_distribution<double>,
    boost::math::saspoint5_distribution<double>,
    boost::math::skew_normal_distribution<double>,
    boost::math::students_t_distribution<double>,
    boost::math::triangular_distribution<double>,
    boost::math::uniform_distribution<double>,
    boost::math::weibull_distribution<double>
>;

Registry<DistributionVariant>& dist_registry();

} // namespace bml::math

#endif // BML_MATH_DISTRIBUTIONS_HPP
