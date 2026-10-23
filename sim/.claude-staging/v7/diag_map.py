import math, sys, collections
import run_mind_scene as r
from individual_control import DecisionPending
people=(1,2,3); days=float(sys.argv[1]) if len(sys.argv)>1 else 5
session, control = r.build(people, 3, 400., 3, 0.7, walking=True)
start={p:(session.motor_states[p].x_m, session.motor_states[p].z_m, session.motor_states[p].heading_radians) for p in people}
end = session.now_seconds + days*86400
while session.now_seconds < end:
    control.choose_all(); control.advance_to(end)
truth=[(x,z) for _,x,z,_,_ in session._things_in_world()]
for p in people:
    m=control.controllers[p]; wx0,wz0,wh0=start[p]; st=session.motor_states[p]
    def tw(x,z): return (wx0+math.cos(wh0)*x-math.sin(wh0)*z, wz0+math.sin(wh0)*x+math.cos(wh0)*z)
    px,pz=tw(*m.map_pose[:2]); 
    print(p,'pose err m', round(math.hypot(px-st.x_m,pz-st.z_m),2), 'heading err', round(((m.map_pose[2]+wh0-st.heading_radians+math.pi)%math.tau-math.pi),3),
          'abandons', sum(1 for e in m.log if 'abandoned' in e), 'heard', m.heard)
    for k,pl in m.places.items():
        x,z=tw(pl['x'],pl['z']); err=min(math.hypot(x-tx,z-tz) for tx,tz in truth)
        print('   ',k,pl['source'],pl['amount'],'err m',round(err,2))
    print('   refusals', dict(collections.Counter((e['refused'],e.get('reason')) for e in m.log if 'refused' in e)))
