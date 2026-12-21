#include <boost/version.hpp>
#include <kdb/kdb.hpp>

extern "C" {

__declspec(dllexport) kx::K bml_boost_version(kx::K /*ignored*/) {
    return kx::guard([]() -> kx::K {
        return kx::kp(BOOST_LIB_VERSION);
    });
}

} // extern "C"
