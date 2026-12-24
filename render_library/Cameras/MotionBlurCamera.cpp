#include "MotionBlurCamera.hpp"
#include <cmath>
#include "RandomGenerator.hpp"
#include "Ray.hpp"


MotionBlurCamera::MotionBlurCamera(
    const Vec3 &look_from,
    const Vec3 &look_at,
    const Vec3 &v_up,
    const rreal vfov,
    const rreal aspect_ratio,
    const rreal aperature,
    const rreal focus_dist,
    const rreal t0, const rreal t1
) NOEXCEPT :
    Camera(look_from, look_at, v_up, vfov, aspect_ratio, aperature, focus_dist),
    m_time0(t0), m_time1(t1)
{ }

std::shared_ptr<ICamera> MotionBlurCamera::deep_copy() const NOEXCEPT  {
    return std::make_shared<MotionBlurCamera>(*this);
}

Ray MotionBlurCamera::get_ray(RandomGenerator &rng, const rreal s, const rreal t) const NOEXCEPT {
    const Vec3 rd = m_lens_radius * rng.get_in_unit_disk();
    const Vec3 offset = (m_u * rd.x) + (m_v * rd.y);

    const Vec3 ray_dir = m_lower_left_corner
                       + (s * m_horizontal)
                       + (t * m_vertical)
                       - m_origin - offset;

    return Ray(m_origin + offset, ray_dir, rng.get_real(m_time0, m_time1));
}
