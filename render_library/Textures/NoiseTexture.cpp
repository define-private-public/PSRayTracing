#include "NoiseTexture.hpp"
#include "Perlin.hpp"
#include "PerlinReal.hpp"
#include "Util.hpp"

using namespace std;


NoiseTexture::NoiseTexture(const std::shared_ptr<Perlin> &noise) NOEXCEPT :
    m_noise(noise)
{ }

NoiseTexture::NoiseTexture(const std::shared_ptr<Perlin> &noise, const rreal scale) NOEXCEPT :
    m_scale(scale),
    m_noise(noise)
{ }

NoiseTexture::NoiseTexture(const std::shared_ptr<PerlinReal> &noise) NOEXCEPT :
    m_noise_real(noise)
{ }

NoiseTexture::NoiseTexture(const std::shared_ptr<PerlinReal> &noise, const rreal scale) NOEXCEPT :
    m_scale(scale),
    m_noise_real(noise)
{ }

shared_ptr<ITexture> NoiseTexture::deep_copy() const NOEXCEPT
{
    // Deep copy all shared pointers
    auto nt = make_shared<NoiseTexture>(*this);

    // TODO: if using the Book's perlin implementation, I think this would fail since there is no compiler
    //       implemented copy constructors, test it!
    if (m_noise)
    {
        nt->m_noise = make_shared<Perlin>(*m_noise);
    }
    if (m_noise_real)
    {
        nt->m_noise_real = make_shared<PerlinReal>(*m_noise_real);
    }

    return nt;
}

Vec3 NoiseTexture::value(
        [[maybe_unused]] const rreal u,
        [[maybe_unused]] const rreal v,
        const Vec3 &p
) const NOEXCEPT
{
    // First default to using the vector based perlin noise
    if (m_noise)
    {
        switch (style)
        {
            case NoiseStyle::Normal:            return Vec3(0.5) * (1 + m_noise->noise(m_scale * p));    // Non-turbulent
            case NoiseStyle::Turbulent:         return Vec3(m_noise->turb(m_scale * p));
            case NoiseStyle::Marble:            return Vec3(0.5) * (1 + util::sin((m_scale * p.z) + (10 * m_noise->turb(p))));
            case NoiseStyle::Book2FinalScene:   return Vec3(0.5) * (1 + util::sin((m_scale * p.x) + (5 * m_noise->turb(m_scale * p))));
        }

        // Use the non-turbulence version
    }

    // Default, use the `real` based noise
    return Vec3(m_noise_real->noise(m_scale * p));
}
