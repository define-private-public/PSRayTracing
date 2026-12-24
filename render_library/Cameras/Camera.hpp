#pragma once

#include "Interfaces/ICamera.hpp"
#include "Vec3.hpp"


// A standard postionable camera with focus (and blur)
class Camera : public ICamera {
protected:
    // Data
    Vec3 m_origin;
    Vec3 m_lower_left_corner;
    Vec3 m_horizontal;
    Vec3 m_vertical;
    Vec3 m_u, m_v, m_w;      // Used for camera's local coordinates and determine the focal planes
    rreal m_lens_radius;

public:
    explicit Camera(
        const Vec3 &look_from,
        const Vec3 &look_at,
        const Vec3 &v_up,
        const rreal vfov,            // Vertical field of view
        const rreal aspect_ratio,
        const rreal aperature,
        const rreal focus_dist
    ) NOEXCEPT;

    virtual std::shared_ptr<ICamera> deep_copy() const NOEXCEPT override;

    virtual Ray get_ray(RandomGenerator &rng, const rreal s, const rreal t) const NOEXCEPT override;
};
