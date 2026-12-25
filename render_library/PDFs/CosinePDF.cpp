#include "PDFs/CosinePDF.hpp"
#include "RandomGenerator.hpp"

rreal CosinePDF::value(
    [[maybe_unused]] RandomGenerator &rng,
    const Vec3 &direction
) const NOEXCEPT
{
    const rreal cosine = direction.unit_vector().dot(m_uvw.w());
    return (cosine <= 0) ? 0 : (cosine / Pi);
}

Vec3 CosinePDF::generate(RandomGenerator &rng) const NOEXCEPT
{
    return m_uvw.local(rng.get_cosine_direction());
}
