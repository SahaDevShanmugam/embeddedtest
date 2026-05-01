package synth_profile_pkg;
  typedef struct packed {
    int bg_base;
    int bg_x_grad;
    int bg_y_grad;
    int ring_center_x;
    int ring_center_y;
    int ring_r_outer;
    int ring_r_inner;
    int ring_level;
    int tissue_level;
    int ventricle_level;
    int ventricle_r;
    int noise_amp;
  } synth_profile_t;

  localparam synth_profile_t PROFILE_CLOSE_TO_SAMPLE = '{
    bg_base:         22,
    bg_x_grad:       30,
    bg_y_grad:       22,
    ring_center_x:   256,
    ring_center_y:   256,
    ring_r_outer:    190,
    ring_r_inner:    165,
    ring_level:      210,
    tissue_level:    118,
    ventricle_level: 52,
    ventricle_r:     34,
    noise_amp:       6
  };

  localparam synth_profile_t PROFILE_STRESS_TEST = '{
    bg_base:         10,
    bg_x_grad:       48,
    bg_y_grad:       45,
    ring_center_x:   256,
    ring_center_y:   256,
    ring_r_outer:    210,
    ring_r_inner:    150,
    ring_level:      240,
    tissue_level:    140,
    ventricle_level: 35,
    ventricle_r:     42,
    noise_amp:       10
  };
endpackage
