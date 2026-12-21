#ifndef BML_RANDOM_RANDOM_HPP
#define BML_RANDOM_RANDOM_HPP

#include <cstdint>
#include <memory>
#include <variant>

#include <boost/random.hpp>

#include <bml/registry.hpp>
#include <kdb/kdb.hpp>

namespace bml::random {

using GeneratorVariant = std::variant<
    std::unique_ptr<boost::random::minstd_rand0>,
    std::unique_ptr<boost::random::minstd_rand>,
    std::unique_ptr<boost::random::rand48>,
    std::unique_ptr<boost::random::ecuyer1988>,
    std::unique_ptr<boost::random::knuth_b>,
    std::unique_ptr<boost::random::kreutzer1986>,
    std::unique_ptr<boost::random::taus88>,
    std::unique_ptr<boost::random::hellekalek1995>,
    std::unique_ptr<boost::random::mt11213b>,
    std::unique_ptr<boost::random::mt19937>,
    std::unique_ptr<boost::random::mt19937_64>,
    std::unique_ptr<boost::random::lagged_fibonacci607>,
    std::unique_ptr<boost::random::lagged_fibonacci1279>,
    std::unique_ptr<boost::random::lagged_fibonacci2281>,
    std::unique_ptr<boost::random::lagged_fibonacci3217>,
    std::unique_ptr<boost::random::lagged_fibonacci4423>,
    std::unique_ptr<boost::random::lagged_fibonacci9689>,
    std::unique_ptr<boost::random::lagged_fibonacci19937>,
    std::unique_ptr<boost::random::lagged_fibonacci23209>,
    std::unique_ptr<boost::random::lagged_fibonacci44497>,
    std::unique_ptr<boost::random::ranlux3>,
    std::unique_ptr<boost::random::ranlux4>,
    std::unique_ptr<boost::random::ranlux64_3>,
    std::unique_ptr<boost::random::ranlux64_4>,
    std::unique_ptr<boost::random::ranlux3_01>,
    std::unique_ptr<boost::random::ranlux4_01>,
    std::unique_ptr<boost::random::ranlux64_3_01>,
    std::unique_ptr<boost::random::ranlux64_4_01>,
    std::unique_ptr<boost::random::ranlux24>,
    std::unique_ptr<boost::random::ranlux48>
>;

using DistributionVariant = std::variant<
    boost::random::bernoulli_distribution<double>,
    boost::random::beta_distribution<double>,
    boost::random::binomial_distribution<kx::J, double>,
    boost::random::cauchy_distribution<double>,
    boost::random::chi_squared_distribution<double>,
    boost::random::discrete_distribution<kx::J, double>,
    boost::random::exponential_distribution<double>,
    boost::random::extreme_value_distribution<double>,
    boost::random::fisher_f_distribution<double>,
    boost::random::gamma_distribution<double>,
    boost::random::geometric_distribution<kx::J, double>,
    boost::random::hyperexponential_distribution<double>,
    boost::random::laplace_distribution<double>,
    boost::random::lognormal_distribution<double>,
    boost::random::negative_binomial_distribution<kx::J, double>,
    boost::random::non_central_chi_squared_distribution<double>,
    boost::random::normal_distribution<double>,
    boost::random::piecewise_constant_distribution<double>,
    boost::random::piecewise_linear_distribution<double>,
    boost::random::poisson_distribution<kx::J, double>,
    boost::random::student_t_distribution<double>,
    boost::random::triangle_distribution<double>,
    boost::random::uniform_01<double>,
    boost::random::uniform_int_distribution<kx::J>,
    boost::random::uniform_real_distribution<double>,
    boost::random::uniform_smallint<kx::J>,
    boost::random::weibull_distribution<double>
>;

Registry<GeneratorVariant>& seed_registry();
Registry<DistributionVariant>& rand_registry();

} // namespace bml::random

#endif // BML_RANDOM_RANDOM_HPP
