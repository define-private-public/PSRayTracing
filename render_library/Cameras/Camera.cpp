#include "Camera.hpp"
#include <cmath>
#include "Util.hpp"
#include "Ray.hpp"
#include "RandomGenerator.hpp"

using namespace std;
using namespace util;


Camera::Camera(
    const Vec3 &look_from, const Vec3 &look_at, const Vec3 &v_up,
    const rreal vfov, const rreal aspect_ratio,
    const rreal aperature,
    const rreal focus_dist
) NOEXCEPT
{
    const rreal theta = degrees_to_radians(vfov);
    const rreal h = std::tan(theta / 2);
    const rreal viewport_height = 2 * h;
    const rreal viewport_width = aspect_ratio * viewport_height;

    m_w = (look_from - look_at).unit_vector();
    m_u = v_up.cross(m_w).unit_vector();
    m_v = m_w.cross(m_u);

    m_origin = look_from;
    m_horizontal = focus_dist * viewport_width * m_u;
    m_vertical = focus_dist * viewport_height * m_v;
    m_lower_left_corner = m_origin - (m_horizontal / static_cast<rreal>(2)) - (m_vertical / static_cast<rreal>(2)) - (focus_dist * m_w);

    m_lens_radius = aperature / 2;
}

shared_ptr<ICamera> Camera::deep_copy() const NOEXCEPT
{
    return make_shared<Camera>(*this);
}

Ray Camera::get_ray(RandomGenerator &rng, const rreal s, const rreal t) const NOEXCEPT
{
    const Vec3 rd = m_lens_radius * rng.get_in_unit_disk();
    const Vec3 offset = (m_u * rd.x) + (m_v * rd.y);

    const Vec3 ray_dir = m_lower_left_corner
                       + (s * m_horizontal)
                       + (t * m_vertical)
                       - m_origin - offset;

    return Ray(m_origin + offset, ray_dir);
}
