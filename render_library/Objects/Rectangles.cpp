#include "Objects/Rectangles.hpp"
#include "RandomGenerator.hpp"

using namespace std;


// the bounding box must have non-zero width in each dimension, so pad the Z dimension a small amount
constexpr auto ThinPadding = static_cast<rreal>(0.0001);

/** This function is a common implementation for each rectangle's `pdf_value()` method */
inline rreal _rect_pdf(
    const IHittable *rect,            // Should be one of the *Rect objects
    RandomGenerator &rng,
    const Vec3 &origin,
    const Vec3 &v,
    const rreal a0, const rreal a1,
    const rreal b0, const rreal b1
) NOEXCEPT
{
    HitRecord rec;
    const bool did_hit = rect->hit(rng, Ray(origin, v), 0.001, Infinity, rec);

    if (!did_hit)
    {
        return 0;
    }

    const rreal area = (a1 - a0) * (b1 - b0);
    const rreal distance_squared = rec.t * rec.t * v.length_squared();
    const rreal cosine = std::fabs(v.dot(rec.normal)) / v.length();

    return distance_squared / (cosine * area);
}

/** This function is a common implementation for each rectangle's `random()` method */
inline Vec3 _rect_random(
    RandomGenerator &rng,
    const Vec3 &origin,
    const rreal a0, const rreal a1,
    const rreal b0, const rreal b1,
    const rreal k
) NOEXCEPT
{
    const Vec3 random_point(rng.get_real(a0, a1), k, rng.get_real(b0, b1));
    return random_point - origin;
}





XYRect::XYRect(
    const rreal x0,
    const rreal x1,
    const rreal y0,
    const rreal y1,
    const rreal k,
    shared_ptr<IMaterial> mat
) NOEXCEPT :
    m_x0(x0),
    m_x1(x1),
    m_y0(y0),
    m_y1(y1),
    m_k(k),
    m_mat_ptr(mat)
{ }

shared_ptr<IHittable> XYRect::deep_copy() const NOEXCEPT
{
    auto r = make_shared<XYRect>(*this);
    r->m_mat_ptr = m_mat_ptr->deep_copy();

    return r;
}

bool XYRect::hit(
    [[maybe_unused]] RandomGenerator &rng,
    const Ray &r,
    const rreal t_min,
    const rreal t_max,
    HitRecord &rec
) const NOEXCEPT
{
#ifdef USE_BOOK_RECT_HIT
    const rreal t = (m_k - r.origin.z) / r.direction.z;
    if ((t < t_min) || (t > t_max))
    {
        return false;
    }

    const rreal x = r.origin.x + (t * r.direction.x);
    const rreal y = r.origin.y + (t * r.direction.y);
    if ((x < m_x0) || (x > m_x1) || (y < m_y0) || (y > m_y1))
    {
        return false;
    }

    rec.u = (x - m_x0) / (m_x1 - m_x0);
    rec.v = (y - m_y0) / (m_y1 - m_y0);
    rec.t = t;
    rec.p = r.at(t);
#else
    // This is slighlty faster than the book's code because we're avoiding an extra branch check, and the compiler
    // is moving things around to compute them with vector instructions
    const rreal t = (m_k - r.origin.z) / r.direction.z;
    const rreal x = r.origin.x + (t * r.direction.x);
    const rreal y = r.origin.y + (t * r.direction.y);

    // TODO [performance] would it be faster to compute this result after the branch?
    const rreal u = (x - m_x0) / (m_x1 - m_x0);
    const rreal v = (y - m_y0) / (m_y1 - m_y0);
    const Vec3 p = r.at(t);

    if (((t < t_min) || (t > t_max)) || ((x < m_x0) || (x > m_x1) || (y < m_y0) || (y > m_y1)))
    {
        return false;
    }

    rec.u = u;
    rec.v = v;
    rec.t = t;
    rec.p = p;
#endif

    rec.set_face_normal(r, Vec3(0, 0, 1));
    rec.set_mat_ptr(m_mat_ptr);

    return true;
}

bool XYRect::bounding_box(
    [[maybe_unused]] const rreal t0,
    [[maybe_unused]] const rreal t1,
    AABB &output_box
) const NOEXCEPT
{
    output_box = AABB(
        Vec3(m_x0, m_y0, m_k - ThinPadding),
        Vec3(m_x1, m_y1, m_k + ThinPadding)
    );
    return true;
}

rreal XYRect::pdf_value(RandomGenerator &rng, const Vec3 &origin, const Vec3 &v) const NOEXCEPT
{
    return _rect_pdf(this, rng, origin, v, m_x0, m_x1, m_y0, m_y1);
}

Vec3 XYRect::random(RandomGenerator &rng, const Vec3 &origin) const NOEXCEPT
{
    return _rect_random(rng, origin, m_x0, m_x1, m_y0, m_y1, m_k);
}





XZRect::XZRect(
    const rreal x0,
    const rreal x1,
    const rreal z0,
    const rreal z1,
    const rreal k,
    shared_ptr<IMaterial> mat
) NOEXCEPT :
    m_x0(x0),
    m_x1(x1),
    m_z0(z0),
    m_z1(z1),
    m_k(k),
    m_mat_ptr(mat)
{ }

shared_ptr<IHittable> XZRect::deep_copy() const NOEXCEPT
{
    auto r = make_shared<XZRect>(*this);
    r->m_mat_ptr = m_mat_ptr->deep_copy();

    return r;
}

bool XZRect::hit(
    [[maybe_unused]] RandomGenerator &rng,
    const Ray &r,
    const rreal t_min,
    const rreal t_max,
    HitRecord &rec
) const NOEXCEPT
{
#ifdef USE_BOOK_RECT_HIT
    const rreal t = (m_k - r.origin.y) / r.direction.y;
    if ((t < t_min) || (t > t_max))
    {
        return false;
    }

    const rreal x = r.origin.x + (t * r.direction.x);
    const rreal z = r.origin.z + (t * r.direction.z);
    if ((x < m_x0) || (x > m_x1) || (z < m_z0) || (z > m_z1))
    {
        return false;
    }

    rec.u = (x - m_x0) / (m_x1 - m_x0);
    rec.v = (z - m_z0) / (m_z1 - m_z0);
    rec.t = t;
    rec.p = r.at(t);
#else
    const rreal t = (m_k - r.origin.y) / r.direction.y;
    const rreal x = r.origin.x + (t * r.direction.x);
    const rreal z = r.origin.z + (t * r.direction.z);

    // TODO [performance] would it be faster to compute this result after the branch?
    const rreal u = (x - m_x0) / (m_x1 - m_x0);
    const rreal v = (z - m_z0) / (m_z1 - m_z0);
    const Vec3 p = r.at(t);

    if (((t < t_min) || (t > t_max)) || ((x < m_x0) || (x > m_x1) || (z < m_z0) || (z > m_z1)))
    {
        return false;
    }

    rec.u = u;
    rec.v = v;
    rec.t = t;
    rec.p = p;
#endif

    rec.set_face_normal(r, Vec3(0, 1, 0));
    rec.set_mat_ptr(m_mat_ptr);

    return true;
}

bool XZRect::bounding_box(
    [[maybe_unused]] const rreal t0,
    [[maybe_unused]] const rreal t1,
    AABB &output_box
) const NOEXCEPT
{
    output_box = AABB(
        Vec3(m_x0, m_k - ThinPadding, m_z0),
        Vec3(m_x1, m_k + ThinPadding, m_z1)
    );
    return true;
}

rreal XZRect::pdf_value(RandomGenerator &rng, const Vec3 &origin, const Vec3 &v) const NOEXCEPT
{
    return _rect_pdf(this, rng, origin, v, m_x0, m_x1, m_z0, m_z1);
}

Vec3 XZRect::random(RandomGenerator &rng, const Vec3 &origin) const NOEXCEPT
{
    return _rect_random(rng, origin, m_x0, m_x1, m_z0, m_z1, m_k);
}





YZRect::YZRect(
    const rreal y0,
    const rreal y1,
    const rreal z0,
    const rreal z1,
    const rreal k,
    shared_ptr<IMaterial> mat
) NOEXCEPT :
    m_y0(y0),
    m_y1(y1),
    m_z0(z0),
    m_z1(z1),
    m_k(k),
    m_mat_ptr(mat)
{ }

shared_ptr<IHittable> YZRect::deep_copy() const NOEXCEPT
{
    auto r = make_shared<YZRect>(*this);
    r->m_mat_ptr = m_mat_ptr->deep_copy();

    return r;
}

bool YZRect::hit(
    [[maybe_unused]] RandomGenerator &rng,
    const Ray &r,
    const rreal t_min,
    const rreal t_max,
    HitRecord &rec
) const NOEXCEPT
{
#ifdef USE_BOOK_RECT_HIT
    const rreal t = (m_k - r.origin.x) / r.direction.x;
    if ((t < t_min) || (t > t_max))
    {
        return false;
    }

    const rreal y = r.origin.y + (t * r.direction.y);
    const rreal z = r.origin.z + (t * r.direction.z);
    if ((y < m_y0) || (y > m_y1) || (z < m_z0) || (z > m_z1))
    {
        return false;
    }

    rec.u = (y - m_y0) / (m_y1 - m_y0);
    rec.v = (z - m_z0) / (m_z1 - m_z0);
    rec.t = t;
    rec.p = r.at(t);
#else
    const rreal t = (m_k - r.origin.x) / r.direction.x;
    const rreal y = r.origin.y + (t * r.direction.y);
    const rreal z = r.origin.z + (t * r.direction.z);

    // TODO [performance] would it be faster to compute this result after the branch?
    const rreal u = (y - m_y0) / (m_y1 - m_y0);
    const rreal v = (z - m_z0) / (m_z1 - m_z0);
    const Vec3 p = r.at(t);

    if (((t < t_min) || (t > t_max)) || ((y < m_y0) || (y > m_y1) || (z < m_z0) || (z > m_z1)))
    {
        return false;
    }

    rec.u = u;
    rec.v = v;
    rec.t = t;
    rec.p = p;
#endif

    rec.set_face_normal(r, Vec3(1, 0, 0));
    rec.set_mat_ptr(m_mat_ptr);

    return true;
}

bool YZRect::bounding_box(
    [[maybe_unused]] const rreal t0,
    [[maybe_unused]] const rreal t1,
    AABB &output_box
) const NOEXCEPT
{
    output_box = AABB(
        Vec3(m_k - ThinPadding, m_y0, m_z0),
        Vec3(m_k + ThinPadding, m_y1, m_z1)
    );
    return true;
}

rreal YZRect::pdf_value(RandomGenerator &rng, const Vec3 &origin, const Vec3 &v) const NOEXCEPT
{
    return _rect_pdf(this, rng, origin, v, m_y0, m_y1, m_z0, m_z1);
}

Vec3 YZRect::random(RandomGenerator &rng, const Vec3 &origin) const NOEXCEPT
{
    return _rect_random(rng, origin, m_y0, m_y1, m_z0, m_z1, m_k);
}
