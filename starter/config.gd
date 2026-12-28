extends RefCounted
const ID=15040
const CAMP=ID==15039
const HARD=ID==15042
const TOWER=CAMP or ID==15041
const TITLE="灯塔盲区 · 双线巡航"
const COLORS=['155267', '23748a', 'ffb765']
const TARGETS=[[307, 211], [572, 368], [744, 196]]
static func initial(mode,n):
 return {"frame":0,"phase":"play","mode":mode,"stage":n,"paused":false,"note":"","score":0,"events":[],"wood":1,"temp":12,"shelter":0,"fires":[],"wind":1,"site":0,"night":false,"elapsed":0,"heat":0,"gather":0,"player":[128,274],"hp":3,"lit":[],"angle":0,"graze":0,"absorbed":0,"resolved":[],"wave":0,"flash":0,"beam":[],"shield":false,"inv":0,"bullets":[],"aim":0}

