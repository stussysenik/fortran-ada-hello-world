module math_core
    use iso_c_binding
    implicit none
contains
    function calculate_gradient_component(time, x, y, offset) bind(c, name="calculate_gradient_component")
        real(c_float), value :: time, x, y, offset
        real(c_float) :: calculate_gradient_component
        ! A complex undulating wave for the Quantel Paintbox style gradient
        calculate_gradient_component = (sin(x * 3.14159 * 2.0 + time * 0.5 + offset) + &
                                        cos(y * 3.14159 * 1.5 - time * 0.7 + offset * 0.5) + &
                                        sin((x + y) * 1.0 + time * 0.3)) / 3.0 + 0.5
        ! Clamp 0-1
        if (calculate_gradient_component < 0.0) calculate_gradient_component = 0.0
        if (calculate_gradient_component > 1.0) calculate_gradient_component = 1.0
    end function calculate_gradient_component
end module math_core
