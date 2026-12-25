#include "Objects/Transform/Translate.hpp"
#include "AABB.hpp"

using namespace std;


Translate::Translate(const shared_ptr<IHittable> &obj, const Vec3 &displacement) NOEXCEPT :
    m_obj(obj),
    m_offset(displacement)
{ }

std::shared_ptr<IHittable> Translate::deep_copy() const NOEXCEPT
{
    auto trans = make_shared<Translate>(*this);
    trans->m_obj = m_obj->deep_copy();

    return trans;
}

bool Translate::hit(
    [[maybe_unused]] RandomGenerator &rng,
    const Ray &r,
    const rreal t_min,
    const rreal t_max,
    HitRecord &rec
) const NOEXCEPT
{
    const Ray moved_r(r.origin - m_offset, r.direction, r.time);
    if (!m_obj->hit(rng, moved_r, t_min, t_max, rec))
    {
        return false;
    }

    rec.p += m_offset;
    rec.set_face_normal(moved_r, rec.normal);

    return true;
}

bool Translate::bounding_box(const rreal t0, const rreal t1, AABB &output_box) const NOEXCEPT
{
    if (!m_obj->bounding_box(t0, t1, output_box))
    {
        return false;
    }

    output_box = AABB(
        output_box.min + m_offset,
        output_box.max + m_offset
    );

    return true;
}
