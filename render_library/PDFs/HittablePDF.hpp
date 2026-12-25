#pragma once

#include "Interfaces/IPDF.hpp"
#include "Interfaces/IHittable.hpp"


class HittablePDF FINAL : public IPDF
{
private:
    // Data
    Vec3 m_origin;
    std::shared_ptr<IHittable> m_obj;

public:
    explicit HittablePDF(const std::shared_ptr<IHittable> &object, Vec3 &origin) NOEXCEPT :
        m_origin(origin),
        m_obj(object)
    { }

    rreal value(RandomGenerator &rng, const Vec3 &direction) const NOEXCEPT override;
    Vec3 generate(RandomGenerator &rng) const NOEXCEPT override;
};
