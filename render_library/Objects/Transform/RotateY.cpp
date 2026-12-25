#include "Objects/Transform/RotateY.hpp"
#include "Util.hpp"

using namespace std;


RotateY::RotateY(const shared_ptr<IHittable> &obj, const rreal angle) NOEXCEPT :
    m_obj(obj)
{
    const rreal radians = util::degrees_to_radians(angle);
    m_sin_theta = util::sin(radians);
    m_cos_theta = util::cos(radians);
    m_has_box = m_obj->bounding_box(0, 1, m_bbox);

    Vec3 lower(Infinity);
    Vec3 upper(-Infinity);

    for (int i = 0; i < 2; i++)
    {
        for (int j = 0; j < 2; j++)
        {
            for (int k = 0; k < 2; k++)
            {
                const auto ri = static_cast<rreal>(i);
                const auto rj = static_cast<rreal>(j);
                const auto rk = static_cast<rreal>(k);

                const rreal x = (ri * m_bbox.max.x) + ((1 - ri) * m_bbox.min.x);
                const rreal y = (rj * m_bbox.max.y) + ((1 - rj) * m_bbox.min.y);
                const rreal z = (rk * m_bbox.max.z) + ((1 - rk) * m_bbox.min.z);

                const rreal x_prime =  (m_cos_theta * x) + (m_sin_theta * z);
                const rreal z_prime = (-m_sin_theta * x) + (m_cos_theta * z);

                const Vec3 tester(x_prime, y, z_prime);

                // Have to expand things out here compared to the original book code since I don't use elements
                lower.x = min(lower.x, tester.x);
                upper.x = max(upper.x, tester.x);
                lower.y = min(lower.y, tester.y);
                upper.y = max(upper.y, tester.y);
                lower.z = min(lower.z, tester.z);
                upper.z = max(upper.z, tester.z);
            }
        }
    }

    m_bbox = AABB(lower, upper);
}

std::shared_ptr<IHittable> RotateY::deep_copy() const NOEXCEPT
{
    auto trans = make_shared<RotateY>(*this);
    trans->m_obj = m_obj->deep_copy();

    return trans;
}

bool RotateY::hit(RandomGenerator &rng, const Ray &r, const rreal t_min, const rreal t_max, HitRecord &rec) const NOEXCEPT
{
    // Need to modify the direction and orientation of the ray

    Vec3 o_prime(
        (m_cos_theta * r.origin.x) - (m_sin_theta * r.origin.z),
        r.origin.y,
        (m_sin_theta * r.origin.x) + (m_cos_theta * r.origin.z)
    );

    Vec3 d_prime(
        (m_cos_theta * r.direction.x) - (m_sin_theta * r.direction.z),
        r.direction.y,
        (m_sin_theta * r.direction.x) + (m_cos_theta * r.direction.z)
    );

    Ray r_rotated(o_prime, d_prime, r.time);

    // Hit check
    if (!m_obj->hit(rng, r_rotated, t_min, t_max, rec))
    {
        return false;
    }

    // Now need to rotate the hit record
    Vec3 p_prime(
        ( m_cos_theta * rec.p.x) + (m_sin_theta * rec.p.z),
        rec.p.y,
        (-m_sin_theta * rec.p.x) + (m_cos_theta * rec.p.z)
    );

    Vec3 n_prime(
        ( m_cos_theta * rec.normal.x) + (m_sin_theta * rec.normal.z),
        rec.normal.y,
        (-m_sin_theta * rec.normal.x) + (m_cos_theta * rec.normal.z)
    );

    rec.p = p_prime;
    rec.set_face_normal(r_rotated, n_prime);

    return true;
}

bool RotateY::bounding_box(
    [[maybe_unused]] const rreal t0,
    [[maybe_unused]] const rreal t1,
    AABB &output_box
) const NOEXCEPT
{
    output_box = m_bbox;
    return m_has_box;
}
