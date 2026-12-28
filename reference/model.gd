extends RefCounted
const C=preload("res://config.gd")
var s={}
var cleared=0
var best=[0,0,0]
var total=0
func _init():reset("ranked",0)
func reset(mode,n):
 s=C.initial(mode,n)
func event(t):
 s.events.append([s.frame,t])
 s.note=t
func finish(won,t):
 s.phase="won" if won else "lost"
 event(t)
 if won and s.mode=="ranked":
  s.score=100+(s.temp if C.CAMP else s.hp*10+s.graze)
  best[s.stage]=maxi(best[s.stage],s.score)
  if C.TOWER:cleared=maxi(cleared,s.stage+1)
  total+=s.score
func universal(k):
 if k=="ranked" or k=="risk":
  total=0
  reset("ranked",1 if k=="risk" and not C.TOWER else 0)
  return true
 if k=="retry":
  if s.phase=="won":total-=s.score
  reset(s.mode,s.stage)
  return true
 if k=="next":
  if C.TOWER and s.mode=="ranked" and s.phase=="won" and s.stage<2:reset("ranked",s.stage+1)
  return true
 if k.begins_with("train"):
  var n=int(k.right(1))
  if n<cleared:reset("train",n)
  return true
 if s.phase!="play":return true
 if k=="pause":s.paused=not s.paused;return true
 return s.paused

func contact(d):return d*d<=25
func point():return Vector2(s.player[0],s.player[1])
func collision(id):
 if id in s.resolved:return
 s.resolved.append(id)
 if s.shield:
  s.shield=false
  s.absorbed+=1
  event("吸收来弹")
 elif not s.inv:
  s.hp-=1
  s.inv=45
  event("耐久 -1")
  if not s.hp:finish(false,"船体受损")
func shoot(to):
 var p=point()
 var end=p+p.direction_to(to)*1050
 var first=2000.0
 var idx=-1
 for j in 3:
  var t=Vector2(C.TARGETS[j][0],C.TARGETS[j][1])
  var foot=Geometry2D.get_closest_point_to_segment(t,p,end)
  if foot.distance_to(t)<=22 and foot.distance_to(p)<first:
   first=foot.distance_to(p)
   idx=j
 s.beam=[end.x,end.y]
 s.flash=6
 if idx<0:s.note="偏离信标";return
 s.beam=C.TARGETS[idx]
 if idx in s.lit:s.note="信标已亮";return
 if C.HARD and idx!=s.lit.size():s.note="请按 1 → 2 → 3 点亮";return
 s.lit.append(idx)
 event("点亮信标 %d"%(idx+1))
func command(k):
 if universal(k):return
 if k=="pulse" and C.HARD and s.absorbed==0:s.shield=true
 if k=="aim":s.aim=(s.aim+1)%3
 if k=="fire":shoot(Vector2(C.TARGETS[s.aim][0],C.TARGETS[s.aim][1]))
 if k.begins_with("at:"):
  var p=k.split(":")
  shoot(Vector2(float(p[1]),float(p[2])))
 var dir={"right":[1,0],"left":[-1,0],"up":[0,-1],"down":[0,1]}.get(k)
 if dir:
  s.player[0]=clampi(s.player[0]+dir[0]*5,64,893)
  s.player[1]=clampi(s.player[1]+dir[1]*5,158,406)
  if s.player[0]>=852:
   if s.lit.size()<3:s.note="出口关闭，需点亮三座信标"
   elif point().y>210:s.note="出口在右上角"
   elif C.HARD and s.wave==0:
    s.wave=1
    s.player=[128,174]
    s.lit=[]
    event("第二轮 · 顺序重启")
   elif not C.TOWER and s.stage==1 and s.hp<3:finish(false,"险线必须无伤")
   else:finish(true,"已撤离")
func tick():
 if s.paused or s.phase!="play":return
 s.frame+=1
 s.inv=maxi(0,s.inv-1)
 s.flash=maxi(0,s.flash-1)
 s.angle=fmod(float(s.frame)*(0.018+0.004*s.stage),TAU)
 if s.frame==30 and abs(s.player[1]-274)<28:collision(-1)
 if s.frame%(28 if C.HARD else 36-4*s.stage)==0:
  for j in (10 if C.HARD else 7+s.stage):
   var a=(-s.angle if C.ID==15041 and s.stage%2==1 else s.angle)+j*TAU/(10 if C.HARD else 7+s.stage)
   s.bullets.append([s.frame*100+j,480.0,292.0,cos(a)*3.4,sin(a)*3.4,false])
 var p=point()
 for b in s.bullets.duplicate():
  var prev=Vector2(b[1],b[2])
  b[1]+=b[3]
  b[2]+=b[4]
  var dst=Vector2(b[1],b[2])
  var dist=p.distance_to(Geometry2D.get_closest_point_to_segment(p,prev,dst))
  if contact(dist):
   collision(b[0])
   s.bullets.erase(b)
   if s.phase!="play":return
  elif dist<=17 and not b[5]:
   b[5]=true
   s.graze+=1
  elif dst.x<44 or dst.x>916 or dst.y<132 or dst.y>430:s.bullets.erase(b)
 if s.frame%180==0 and abs(s.player[1]-274)<28:collision(-s.frame)
 if s.frame>=((720 if s.stage else 1080) if C.HARD else (600 if s.stage else 900)):finish(false,"航道封锁")

