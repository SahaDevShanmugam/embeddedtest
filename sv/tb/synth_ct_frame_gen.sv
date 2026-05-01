module synth_ct_frame_gen;
  import synth_profile_pkg::*;

  function automatic int iabs(input int v);
    if (v < 0) begin
      iabs = -v;
    end else begin
      iabs = v;
    end
  endfunction

  function automatic int clamp_u8(input int v);
    if (v < 0) begin
      clamp_u8 = 0;
    end else if (v > 255) begin
      clamp_u8 = 255;
    end else begin
      clamp_u8 = v;
    end
  endfunction

  function automatic int pseudo_noise(input int x, input int y, input int amp);
    int hash;
    hash = ((x * 1103515245) ^ (y * 12345) ^ (x << 7) ^ (y << 13));
    pseudo_noise = (hash % (2 * amp + 1)) - amp;
  endfunction

  function automatic [7:0] pixel_at(
    input int x,
    input int y,
    input synth_profile_t profile
  );
    int dx;
    int dy;
    int r2;
    int ring_outer2;
    int ring_inner2;
    int vent_l_dx;
    int vent_r_dx;
    int vent_dy;
    int vent_r2;
    int val;

    dx = x - profile.ring_center_x;
    dy = y - profile.ring_center_y;
    r2 = dx * dx + dy * dy;
    ring_outer2 = profile.ring_r_outer * profile.ring_r_outer;
    ring_inner2 = profile.ring_r_inner * profile.ring_r_inner;
    vent_r2     = profile.ventricle_r * profile.ventricle_r;

    val = profile.bg_base
        + ((x * profile.bg_x_grad) / 512)
        + ((y * profile.bg_y_grad) / 512);

    if (r2 <= ring_outer2) begin
      val = profile.tissue_level + ((x + y) % 6);
    end
    if (r2 <= ring_outer2 && r2 >= ring_inner2) begin
      val = profile.ring_level + ((x + y) % 4);
    end

    vent_l_dx = x - (profile.ring_center_x - profile.ventricle_r);
    vent_r_dx = x - (profile.ring_center_x + profile.ventricle_r);
    vent_dy   = y - profile.ring_center_y;

    if ((vent_l_dx * vent_l_dx + vent_dy * vent_dy) <= vent_r2) begin
      val = profile.ventricle_level;
    end
    if ((vent_r_dx * vent_r_dx + vent_dy * vent_dy) <= vent_r2) begin
      val = profile.ventricle_level;
    end

    val = val + pseudo_noise(x, y, profile.noise_amp);
    pixel_at = clamp_u8(val)[7:0];
  endfunction
endmodule
