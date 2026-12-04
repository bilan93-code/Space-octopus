% From drawing/160-planetary, run this script after the native glTF exports.
% For a detail view use the actual five stage-3 meshes in the exploded scene.
render_glb('export/actuator_planetary.glb','export/actuator_planetary.png',1850,[-0.91,0.64,-0.65]);
render_glb('export/actuator_planetary_exploded.glb','export/actuator_planetary_exploded.png',1950,[-0.91,0.59,-0.63]);
render_glb('export/rear_bay_view.glb','export/actuator_planetary_rear_pcb.png',1450,[0,0,-1]);
render_glb('export/actuator_planetary_exploded.glb','export/planetary_stage3.png',1450,[-0.22,0.28,1],'^planetary/s3_gearset/','');
