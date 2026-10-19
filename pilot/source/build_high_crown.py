"""Create another editable canopy silhouette without changing source or base pivot."""
from pathlib import Path
import bpy,json
root=Path('C:/LocalStudio/GameEngine/anima-visual-pilot')
bpy.ops.wm.open_mainfile(filepath=str(root/'source/thaelun_canopy.blend'))
for obj in bpy.context.scene.objects:
    if obj.type!='MESH':continue
    for v in obj.data.vertices:
        t=max(0,min(1,(v.co.z-.2)/3.2))
        # Preserve the roots; a narrower, high-lifted crown breaks repeated outlines.
        v.co.x*=1-.26*t
        v.co.y*=1-.18*t
        v.co.x+=.18*t*t
        v.co.z+=.8*t*t
bpy.ops.wm.save_as_mainfile(filepath=str(root/'source/thaelun_high_crown.blend'))
bpy.ops.export_scene.gltf(filepath=str(root/'assets/adapted/thaelun_high_crown.glb'),export_format='GLB',export_image_format='AUTO',export_yup=True)
(root/'source/high-crown.json').write_text(json.dumps(dict(source='Our thaelun_canopy.blend / underlying Poly Haven CC0',changes=['narrower raised crown','asymmetric upper lean','base geometry and pivot preserved'],purpose='Silhouette variant of the existing tree, not a newly finished species',visual_acceptance=False),indent=2))
