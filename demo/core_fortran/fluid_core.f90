module fluid_core
    use iso_c_binding
    implicit none

    ! Vertical 9:16 (144x256)
    integer, parameter :: NX = 144
    integer, parameter :: NY = 256
    integer, parameter :: SIZE = (NX + 2) * (NY + 2)
    integer, parameter :: MAX_PARTICLES = 200000

    ! Fluid fields
    real(c_float), save :: u(SIZE), v(SIZE), u_prev(SIZE), v_prev(SIZE)
    real(c_float), save, target :: dens(SIZE)
    real(c_float), save :: dens_prev(SIZE)
    
    ! Particle fields
    real(c_float), save, target :: p_x(MAX_PARTICLES)
    real(c_float), save, target :: p_y(MAX_PARTICLES)
    real(c_float), save :: p_age(MAX_PARTICLES)
    
    real(c_float), save :: visc = 0.0001
    real(c_float), save :: diff = 0.0001

contains

    subroutine add_source(x, s, dt)
        real(c_float), intent(inout) :: x(SIZE)
        real(c_float), intent(in) :: s(SIZE), dt
        x = x + dt * s
    end subroutine add_source

    subroutine set_bnd(b, x)
        integer, intent(in) :: b
        real(c_float), intent(inout) :: x(SIZE)
        integer :: i
        ! Boundaries for non-square grid
        do i = 1, NY
            x(idx(0, i)) = merge(-x(idx(1, i)), x(idx(1, i)), b == 1)
            x(idx(NX + 1, i)) = merge(-x(idx(NX, i)), x(idx(NX, i)), b == 1)
        end do
        do i = 1, NX
            x(idx(i, 0)) = merge(-x(idx(i, 1)), x(idx(i, 1)), b == 2)
            x(idx(i, NY + 1)) = merge(-x(idx(i, NY)), x(idx(i, NY)), b == 2)
        end do
        x(idx(0, 0)) = 0.5 * (x(idx(1, 0)) + x(idx(0, 1)))
        x(idx(0, NY + 1)) = 0.5 * (x(idx(1, NY + 1)) + x(idx(0, NY)))
        x(idx(NX + 1, 0)) = 0.5 * (x(idx(NX, 0)) + x(idx(NX + 1, 1)))
        x(idx(NX + 1, NY + 1)) = 0.5 * (x(idx(NX, NY + 1)) + x(idx(NX + 1, NY)))
    end subroutine set_bnd

    subroutine lin_solve(b, x, x0, a, c)
        integer, intent(in) :: b
        real(c_float), intent(inout) :: x(SIZE)
        real(c_float), intent(in) :: x0(SIZE), a, c
        integer :: i, j, k
        do k = 1, 20
            do i = 1, NX
                do j = 1, NY
                    x(idx(i, j)) = (x0(idx(i, j)) + a * (x(idx(i - 1, j)) + x(idx(i + 1, j)) + &
                                   x(idx(i, j - 1)) + x(idx(i, j + 1)))) / c
                end do
            end do
            call set_bnd(b, x)
        end do
    end subroutine lin_solve

    subroutine diffuse(b, x, x0, diff_rate, dt)
        integer, intent(in) :: b
        real(c_float), intent(inout) :: x(SIZE)
        real(c_float), intent(in) :: x0(SIZE), diff_rate, dt
        real(c_float) :: a
        a = dt * diff_rate * NX * NY
        call lin_solve(b, x, x0, a, 1.0 + 4.0 * a)
    end subroutine diffuse

    subroutine advect(b, d, d0, u_field, v_field, dt)
        integer, intent(in) :: b
        real(c_float), intent(inout) :: d(SIZE)
        real(c_float), intent(in) :: d0(SIZE), u_field(SIZE), v_field(SIZE), dt
        integer :: i, j, i0, j0, i1, j1
        real(c_float) :: x, y, s0, t0, s1, t1, dtx, dty
        dtx = dt * NX
        dty = dt * NY
        do i = 1, NX
            do j = 1, NY
                x = real(i) - dtx * u_field(idx(i, j))
                y = real(j) - dty * v_field(idx(i, j))
                x = max(0.5, min(real(NX) + 0.5, x))
                y = max(0.5, min(real(NY) + 0.5, y))
                i0 = int(x); i1 = i0 + 1
                j0 = int(y); j1 = j0 + 1
                s1 = x - real(i0); s0 = 1.0 - s1
                t1 = y - real(j0); t0 = 1.0 - t1
                d(idx(i, j)) = s0 * (t0 * d0(idx(i0, j0)) + t1 * d0(idx(i0, j1))) + &
                               s1 * (t0 * d0(idx(i1, j0)) + t1 * d0(idx(i1, j1)))
            end do
        end do
        call set_bnd(b, d)
    end subroutine advect

    subroutine project(u_field, v_field, p, div)
        real(c_float), intent(inout) :: u_field(SIZE), v_field(SIZE), p(SIZE), div(SIZE)
        integer :: i, j
        do i = 1, NX
            do j = 1, NY
                div(idx(i, j)) = -0.5 * (u_field(idx(i + 1, j)) - u_field(idx(i - 1, j)) + &
                                         v_field(idx(i, j + 1)) - v_field(idx(i, j - 1))) / max(NX, NY)
                p(idx(i, j)) = 0.0
            end do
        end do
        call set_bnd(0, div)
        call set_bnd(0, p)
        call lin_solve(0, p, div, 1.0, 4.0)
        do i = 1, NX
            do j = 1, NY
                u_field(idx(i, j)) = u_field(idx(i, j)) - 0.5 * NX * (p(idx(i + 1, j)) - p(idx(i - 1, j)))
                v_field(idx(i, j)) = v_field(idx(i, j)) - 0.5 * NY * (p(idx(i, j + 1)) - p(idx(i, j - 1)))
            end do
        end do
        call set_bnd(1, u_field); call set_bnd(2, v_field)
    end subroutine project

    integer function idx(i, j)
        integer, intent(in) :: i, j
        idx = i + (NX + 2) * j + 1
    end function idx

    ! Public API
    subroutine fluid_init() bind(c, name="fluid_init")
        integer :: i
        u = 0.0; v = 0.0; dens = 0.0
        u_prev = 0.0; v_prev = 0.0; dens_prev = 0.0
        do i = 1, MAX_PARTICLES
            p_x(i) = -1.0; p_y(i) = -1.0; p_age(i) = 0.0
        end do
    end subroutine fluid_init

    subroutine fluid_step(dt) bind(c, name="fluid_step")
        real(c_float), value :: dt
        integer :: i
        real(c_float) :: px, py, vx, vy
        integer :: ix, iy
        
        call add_source(u, u_prev, dt)
        call add_source(v, v_prev, dt)
        call diffuse(1, u_prev, u, visc, dt)
        call diffuse(2, v_prev, v, visc, dt)
        call project(u_prev, v_prev, u, v)
        call advect(1, u, u_prev, u_prev, v_prev, dt)
        call advect(2, v, v_prev, u_prev, v_prev, dt)
        call project(u, v, u_prev, v_prev)
        call add_source(dens, dens_prev, dt)
        call diffuse(0, dens_prev, dens, diff, dt)
        call advect(0, dens, dens_prev, u, v, dt)
        
        ! Advect particles
        do i = 1, MAX_PARTICLES
            if (p_x(i) >= 0.0) then
                px = p_x(i) * NX; py = p_y(i) * NY
                ix = max(1, min(NX, int(px))); iy = max(1, min(NY, int(py)))
                vx = u(idx(ix, iy)); vy = v(idx(ix, iy))
                p_x(i) = p_x(i) + vx * dt
                p_y(i) = p_y(i) + vy * dt
                p_age(i) = p_age(i) + dt
                ! Boundary wrap
                if (p_x(i) < 0.0) p_x(i) = 1.0
                if (p_x(i) > 1.0) p_x(i) = 0.0
                if (p_y(i) < 0.0) p_y(i) = 1.0
                if (p_y(i) > 1.0) p_y(i) = 0.0
            end if
        end do
        
        u_prev = 0.0; v_prev = 0.0; dens_prev = 0.0
    end subroutine fluid_step

    ! Rasterization Primitives
    subroutine fortran_draw_rect(x, y, w, h, val) bind(c, name="fortran_draw_rect")
        real(c_float), value :: x, y, w, h, val
        integer :: i, j, start_x, end_x, start_y, end_y
        start_x = max(1, int(x * NX))
        end_x = min(NX, int((x + w) * NX))
        start_y = max(1, int(y * NY))
        end_y = min(NY, int((y + h) * NY))
        do i = start_x, end_x
            do j = start_y, end_y
                dens(idx(i, j)) = val
            end do
        end do
    end subroutine fortran_draw_rect

    subroutine fortran_draw_circle(cx, cy, r, val) bind(c, name="fortran_draw_circle")
        real(c_float), value :: cx, cy, r, val
        integer :: i, j, start_x, end_x, start_y, end_y
        real(c_float) :: dx, dy, dist_sq, r_sq
        start_x = max(1, int((cx - r) * NX))
        end_x = min(NX, int((cx + r) * NX))
        start_y = max(1, int((cy - r) * NY))
        end_y = min(NY, int((cy + r) * NY))
        r_sq = r * r
        do i = start_x, end_x
            do j = start_y, end_y
                dx = (real(i) / NX) - cx
                dy = (real(j) / NY) - cy
                dist_sq = dx * dx + dy * dy
                if (dist_sq <= r_sq) then
                    dens(idx(i, j)) = val
                end if
            end do
        end do
    end subroutine fortran_draw_circle

    subroutine fluid_add_particle(x, y) bind(c, name="fluid_add_particle")
        real(c_float), value :: x, y
        integer, save :: next_p = 1
        p_x(next_p) = x
        p_y(next_p) = y
        p_age(next_p) = 0.0
        next_p = next_p + 1
        if (next_p > MAX_PARTICLES) next_p = 1
    end subroutine fluid_add_particle

    subroutine fluid_add_density(x, y, amount) bind(c, name="fluid_add_density")
        integer(c_int), value :: x, y
        real(c_float), value :: amount
        if (x > 0 .and. x <= NX .and. y > 0 .and. y <= NY) then
            dens_prev(idx(x, y)) = dens_prev(idx(x, y)) + amount
        end if
    end subroutine fluid_add_density

    subroutine fluid_add_velocity(x, y, vx, vy) bind(c, name="fluid_add_velocity")
        integer(c_int), value :: x, y
        real(c_float), value :: vx, vy
        if (x > 0 .and. x <= NX .and. y > 0 .and. y <= NY) then
            u_prev(idx(x, y)) = u_prev(idx(x, y)) + vx
            v_prev(idx(x, y)) = v_prev(idx(x, y)) + vy
        end if
    end subroutine fluid_add_velocity

    type(c_ptr) function get_density_ptr() bind(c, name="get_density_ptr")
        get_density_ptr = c_loc(dens)
    end function get_density_ptr

    type(c_ptr) function get_particles_x_ptr() bind(c, name="get_particles_x_ptr")
        get_particles_x_ptr = c_loc(p_x)
    end function get_particles_x_ptr

    type(c_ptr) function get_particles_y_ptr() bind(c, name="get_particles_y_ptr")
        get_particles_y_ptr = c_loc(p_y)
    end function get_particles_y_ptr

    subroutine export_to_ppm(filename) bind(c, name="export_to_ppm")
        character(kind=c_char), intent(in) :: filename(*)
        integer :: unit, i, j, c
        character(len=256) :: f_name
        
        i = 1
        do while (filename(i) /= c_null_char)
            f_name(i:i) = filename(i)
            i = i + 1
        end do
        f_name(i:256) = ' '

        open(newunit=unit, file=trim(f_name), status='replace', action='write')
        write(unit, '(A)') 'P3'
        write(unit, '(I0, 1X, I0)') NX, NY
        write(unit, '(I0)') 255
        do j = NY, 1, -1
            do i = 1, NX
                c = int(min(1.0, max(0.0, dens(idx(i, j)))) * 255)
                write(unit, '(I0, 1X, I0, 1X, I0, 1X)', advance='no') c, c, c
            end do
            write(unit, *)
        end do
        close(unit)
    end subroutine export_to_ppm

end module fluid_core
