% From drawing/160: runmat --offline render_views.m
% Both inputs are the native world-space glTF exports of the matching CAD assemblies.
render_glb('export/actuator_160.glb','export/actuator_160.png',1900);
render_glb('export/actuator_160_exploded.glb','export/actuator_160_exploded.png',1900);
if exist('export/actuator_160_color.glb','file')
    render_glb('export/actuator_160_color.glb','export/actuator_160_controller_side.png',1600,[0.95 1.10 0.39]);
end
