#ifndef BRIDGING_HEADER_H
#define BRIDGING_HEADER_H

// Fortran API
void fluid_init();
void fluid_step(float dt);
void fluid_add_density(int x, int y, float amount);
void fluid_add_velocity(int x, int y, float vx, float vy);
void fluid_add_particle(float x, float y);
float* get_density_ptr();
float* get_particles_x_ptr();
float* get_particles_y_ptr();

// Ada API
void adainit();
void adafinal();
void assured_step(float dt, float* stability);
void next_gallery();
void prev_gallery();
void resolve_snap(float raw_x, float raw_y, float* snapped_x, float* snapped_y);
void add_shape(int kind, float x, float y);
void update_shape(int id, float x, float y);
void export_to_ppm(const char* filename);
int get_gallery_index();
float get_ui_color_r();
float get_ui_color_g();
float get_ui_color_b();

#endif
