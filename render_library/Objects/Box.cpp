#include "Objects/Box.hpp"
#include "Objects/Rectangles.hpp"
#include "RandomGenerator.hpp"

using namespace std;

// These are indicies that are used in my method for Box::hit()
constexpr size_t Back = 0;
constexpr size_t Front = 1;
constexpr size_t Top = 2;
constexpr size_t Bottom = 3;
constexpr size_t Left = 4;
constexpr size_t Right = 5;


Box::Box(const Vec3 &point_min, const Vec3 &point_max, const shared_ptr<IMaterial> &mat) NOEXCEPT :
    m_box_min(point_min),
    m_box_max(point_max)
{
#ifdef USE_BOOK_BOX
    // Using the book's Box, we need to add all of the sides as children
    m_sides.add(make_shared<XYRect>(point_min.x, point_max.x, point_min.y, point_max.y, point_max.z, mat));
    m_sides.add(make_shared<XYRect>(point_min.x, point_max.x, point_min.y, point_max.y, point_min.z, mat));

    m_sides.add(make_shared<XZRect>(point_min.x, point_max.x, point_min.z, point_max.z, point_max.y, mat));
    m_sides.add(make_shared<XZRect>(point_min.x, point_max.x, point_min.z, point_max.z, point_min.y, mat));

    m_sides.add(make_shared<YZRect>(point_min.y, point_max.y, point_min.z, point_max.z, point_max.x, mat));
    m_sides.add(make_shared<YZRect>(point_min.y, point_max.y, point_min.z, point_max.z, point_min.x, mat));
#else
    // This should really be in the initializer list, but I don't want to add extra #ifdefs...
    m_mat = mat;
    bounding_box(0, 1, m_aabb);
#endif  // USE_BOOK_BOX
}

shared_ptr<IHittable> Box::deep_copy() const NOEXCEPT
{
    auto box = make_shared<Box>(*this);

#ifdef USE_BOOK_BOX
    // This nasty line creates a deep copy of all the sides (doing a deep copy of all the elements in the list)
    // then we have to cast it up to `HittableList`, and then finally do a copy-assignment into the deep copied Box
    box->m_sides = *(dynamic_pointer_cast<HittableList>(m_sides.deep_copy()));
#else
    box->m_mat = m_mat->deep_copy();
#endif

    return box;
}

bool Box::hit(
    [[maybe_unused]] RandomGenerator &rng,
    const Ray &r,
    const rreal t_min,
    const rreal t_max,
    HitRecord &rec
) const NOEXCEPT
{
#ifdef USE_BOOK_BOX
    // Book code uses the `HittableList` for hit detection (slower)
    return m_sides.hit(rng, r, t_min, t_max, rec);
#else
    // This is faster than the book's code because:
    // - We're using stack memory (instead of dynamic)
    //   - And less memory
    // - Less (possible) pointer chasing
    // - More cache friendly
    // - SIMD/Vectorized instructions
    if (!m_aabb.hit(r, t_min, t_max))
    {
        return false;
    }

    // The `k` values that are used for `Rect` construction
    const rreal k[6] {
        m_box_max.z,         // Back
        m_box_min.z,         // Front
        m_box_max.y,         // Top
        m_box_min.y,         // Bottom
        m_box_max.x,         // Left
        m_box_min.x          // Right
    };

    const rreal t[6] {
        (k[Back]   - r.origin.z) / r.direction.z,
        (k[Front]  - r.origin.z) / r.direction.z,
        (k[Top]    - r.origin.y) / r.direction.y,
        (k[Bottom] - r.origin.y) / r.direction.y,
        (k[Left]   - r.origin.x) / r.direction.x,
        (k[Right]  - r.origin.x) / r.direction.x
    };

    const rreal x[6] {
        r.origin.x + (t[Back]   * r.direction.x),
        r.origin.x + (t[Front]  * r.direction.x),
        r.origin.x + (t[Top]    * r.direction.x),
        r.origin.x + (t[Bottom] * r.direction.x),
        0,
        0
    };

    const rreal y[6] {
        r.origin.y + (t[Back]  * r.direction.y),
        r.origin.y + (t[Front] * r.direction.y),
        0,
        0,
        r.origin.y + (t[Left]  * r.direction.y),
        r.origin.y + (t[Right] * r.direction.y)
    };

    const rreal z[6] {
        0,
        0,
        r.origin.z + (t[Top]    * r.direction.z),
        r.origin.z + (t[Bottom] * r.direction.z),
        r.origin.z + (t[Left]   * r.direction.z),
        r.origin.z + (t[Right]  * r.direction.z)
    };

    const bool did_hit[6] {
        (t[Back]   > t_min) && (t[Back]   < t_max) && (x[Back]   > m_box_min.x) && (x[Back]   < m_box_max.x) && (y[Back]   > m_box_min.y) && (y[Back]   < m_box_max.y),
        (t[Front]  > t_min) && (t[Front]  < t_max) && (x[Front]  > m_box_min.x) && (x[Front]  < m_box_max.x) && (y[Front]  > m_box_min.y) && (y[Front]  < m_box_max.y),
        (t[Top]    > t_min) && (t[Top]    < t_max) && (x[Top]    > m_box_min.x) && (x[Top]    < m_box_max.x) && (z[Top]    > m_box_min.z) && (z[Top]    < m_box_max.z),
        (t[Bottom] > t_min) && (t[Bottom] < t_max) && (x[Bottom] > m_box_min.x) && (x[Bottom] < m_box_max.x) && (z[Bottom] > m_box_min.z) && (z[Bottom] < m_box_max.z),
        (t[Left]   > t_min) && (t[Left]   < t_max) && (y[Left]   > m_box_min.y) && (y[Left]   < m_box_max.y) && (z[Left]   > m_box_min.z) && (z[Left]   < m_box_max.z),
        (t[Right]  > t_min) && (t[Right]  < t_max) && (y[Right]  > m_box_min.y) && (y[Right]  < m_box_max.y) && (z[Right]  > m_box_min.z) && (z[Right]  < m_box_max.z),
    };

    // First see if any of them hit
    const bool any_hit = did_hit[Back] || did_hit[Front] || did_hit[Top] || did_hit[Bottom] || did_hit[Left] || did_hit[Right];
    if (!any_hit)
    {
        return false;
    }

    // Create an array,  If that side was hit, use it's `t` if not, set that to Infinity.
    //   then we use `std::min()` to find the miniumum `t` (i.e. closest) value.
    using IndexedHit = pair<rreal, size_t>;
    const IndexedHit nearest = std::min({
            make_pair((did_hit[Back]   ? t[Back]   : Infinity), Back),
            make_pair((did_hit[Front]  ? t[Front]  : Infinity), Front),
            make_pair((did_hit[Top]    ? t[Top]    : Infinity), Top),
            make_pair((did_hit[Bottom] ? t[Bottom] : Infinity), Bottom),
            make_pair((did_hit[Left]   ? t[Left]   : Infinity), Left),
            make_pair((did_hit[Right]  ? t[Right]  : Infinity), Right)
        },
        [] (const IndexedHit &a, const IndexedHit &b)
        {
            return a.first < b.first;
        }
    );

    const rreal nearest_t = nearest.first;
    const size_t nearest_i = nearest.second;

    // Texturing coordinates
    const rreal u[6] {
        (x[Back]   - m_box_min.x) / (m_box_max.x - m_box_min.x),
        (x[Front]  - m_box_min.x) / (m_box_max.x - m_box_min.x),
        (x[Top]    - m_box_min.x) / (m_box_max.x - m_box_min.x),
        (x[Bottom] - m_box_min.x) / (m_box_max.x - m_box_min.x),
        (y[Left]   - m_box_min.y) / (m_box_max.y - m_box_min.y),
        (y[Right]  - m_box_min.y) / (m_box_max.y - m_box_min.y)
    };

    const rreal v[6] {
        (z[Back]   - m_box_min.y) / (m_box_max.y - m_box_min.y),
        (z[Front]  - m_box_min.y) / (m_box_max.y - m_box_min.y),
        (z[Top]    - m_box_min.z) / (m_box_max.z - m_box_min.z),
        (z[Bottom] - m_box_min.z) / (m_box_max.z - m_box_min.z),
        (z[Left]   - m_box_min.z) / (m_box_max.z - m_box_min.z),
        (z[Right]  - m_box_min.z) / (m_box_max.z - m_box_min.z)
    };

    constexpr Vec3 face_normals[6] {
        Vec3(0, 0, 1), Vec3(0, 0, 1),           // Back & Front
        Vec3(0, 1, 0), Vec3(0, 1, 0),           // Top & Bottom
        Vec3(1, 0, 0), Vec3(1, 0, 0),           // Left & Right
    };

    // Setup the rest of the hit record
    rec.u = u[nearest_i];
    rec.v = v[nearest_i];
    rec.t = nearest_t;
    rec.p = r.at(nearest_t);
    rec.set_face_normal(r, face_normals[nearest_i]);
    rec.set_mat_ptr(m_mat);

    return true;
#endif // USE_BOOK_BOX (else clause)
}

bool Box::bounding_box(
    [[maybe_unused]] const rreal t0,
    [[maybe_unused]] const rreal t1,
    AABB &output_box
) const NOEXCEPT
{
    output_box = AABB(m_box_min, m_box_max);
    return true;
}
