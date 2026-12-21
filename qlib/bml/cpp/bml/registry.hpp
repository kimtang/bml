#ifndef BML_REGISTRY_HPP
#define BML_REGISTRY_HPP

#include <algorithm>
#include <cstdint>
#include <limits>
#include <mutex>
#include <shared_mutex>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

#include <kdb/kdb.hpp>

namespace bml {

template <typename VariantT>
class Registry {
public:
    explicit Registry(const char* kind) : kind_(kind) {}

    kx::J insert(VariantT&& value) {
        std::unique_lock<std::shared_mutex> lock(mu_);
        if (next_id_ == std::numeric_limits<kx::J>::max()) {
            throw std::overflow_error(std::string("overflow: ") + kind_ + " handle counter exhausted");
        }
        const kx::J id = next_id_++;
        items_.emplace(id, std::move(value));
        return id;
    }

    VariantT copy_value(kx::J id) const {
        std::shared_lock<std::shared_mutex> lock(mu_);
        auto it = items_.find(id);
        if (it == items_.end()) {
            throw std::invalid_argument(std::string("invalid ") + kind_ + " handle");
        }
        return it->second;
    }

    template <typename Fn>
    decltype(auto) with_unique(kx::J id, Fn&& fn) {
        std::unique_lock<std::shared_mutex> lock(mu_);
        auto it = items_.find(id);
        if (it == items_.end()) {
            throw std::invalid_argument(std::string("invalid ") + kind_ + " handle");
        }
        return fn(it->second);
    }

    template <typename Fn>
    decltype(auto) with_shared(kx::J id, Fn&& fn) const {
        std::shared_lock<std::shared_mutex> lock(mu_);
        auto it = items_.find(id);
        if (it == items_.end()) {
            throw std::invalid_argument(std::string("invalid ") + kind_ + " handle");
        }
        return fn(it->second);
    }

    bool remove(kx::J id) {
        std::unique_lock<std::shared_mutex> lock(mu_);
        auto it = items_.find(id);
        if (it == items_.end()) {
            throw std::invalid_argument(std::string("invalid ") + kind_ + " handle");
        }
        items_.erase(it);
        return true;
    }

    std::vector<kx::J> list() const {
        std::shared_lock<std::shared_mutex> lock(mu_);
        std::vector<kx::J> ids;
        ids.reserve(items_.size());
        for (const auto& kv : items_) {
            ids.push_back(kv.first);
        }
        std::sort(ids.begin(), ids.end());
        return ids;
    }

    kx::J clear() {
        std::unique_lock<std::shared_mutex> lock(mu_);
        const kx::J n = static_cast<kx::J>(items_.size());
        items_.clear();
        return n;
    }

    std::shared_mutex& mutex() noexcept { return mu_; }

    VariantT& get_unlocked(kx::J id) {
        auto it = items_.find(id);
        if (it == items_.end()) {
            throw std::invalid_argument(std::string("invalid ") + kind_ + " handle");
        }
        return it->second;
    }

private:
    const char* kind_;
    mutable std::shared_mutex mu_;
    std::unordered_map<kx::J, VariantT> items_;
    kx::J next_id_ = 1;
};

template <typename A, typename B, typename Fn>
decltype(auto) with_two_unique(Registry<A>& regA, kx::J idA, Registry<B>& regB, kx::J idB, Fn&& fn) {
    std::scoped_lock lock(regA.mutex(), regB.mutex());
    return fn(regA.get_unlocked(idA), regB.get_unlocked(idB));
}

} // namespace bml

#endif // BML_REGISTRY_HPP
