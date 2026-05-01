package pixel_dump_pkg;
  task automatic open_dump_file(input string path, output integer fd);
    fd = $fopen(path, "w");
    if (fd == 0) begin
      $fatal(1, "Failed to open dump file: %s", path);
    end
  endtask

  task automatic write_pgm_header(
    input integer fd,
    input int width,
    input int height
  );
    $fwrite(fd, "P2\n");
    $fwrite(fd, "%0d %0d\n", width, height);
    $fwrite(fd, "255\n");
  endtask

  task automatic dump_pixel_triplet(
    input integer fd,
    input int idx,
    input int row,
    input int col,
    input int pixel
  );
    $fwrite(fd, "%0d,%0d,%0d,%0d\n", idx, row, col, pixel);
  endtask

  task automatic dump_pgm_pixel(input integer fd, input int pixel);
    $fwrite(fd, "%0d\n", pixel);
  endtask
endpackage
