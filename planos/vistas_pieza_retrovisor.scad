include <../interruptor_retrovisor.scad>
view = "sec";
// sec: corte por X=0 -> (Y, Z); front: desde el ciclista -> (X, Z); top: desde arriba -> (X, Y); side: silueta lateral -> (Y,Z)
if (view == "sec")   projection(cut = true)  multmatrix([[0,1,0,0],[0,0,1,0],[1,0,0,0],[0,0,0,1]]) soporte();
if (view == "capsec") projection(cut = true) multmatrix([[0,1,0,0],[0,0,1,0],[1,0,0,0],[0,0,0,1]]) tapon_montado();
if (view == "side")  projection(cut = false) multmatrix([[0,1,0,0],[0,0,1,0],[1,0,0,0],[0,0,0,1]]) { soporte(); tapon_montado(); }
if (view == "front") projection(cut = false) multmatrix([[-1,0,0,0],[0,0,1,0],[0,-1,0,0],[0,0,0,1]]) { soporte(); tapon_montado(); }
if (view == "top")   projection(cut = false) { soporte(); tapon_montado(); }
echo(D = [pan_y, pan_z, L, pod_w, pod_h, face_y, cl_bot, cover_top, scr_sp, head_sink, plate_y, tilt, panel_t, cav_len, plug_len, cav_x, cav_y, bush_d, scr_d, head_d, leg_d]);
