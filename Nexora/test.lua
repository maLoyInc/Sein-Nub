local m=dofile("Nexora/Nexora.client.lua")
assert(m.duration(3661)=="01:01:01")
local s=m.series(3)
s.push(0);s.push(2);s.push(4);s.push(6);s.push(-1);s.push(0/0);s.push(math.huge)
local avg,lo,hi=s.summary()
assert(#s.values()==3 and avg==4 and lo==2 and hi==6)
s.reset();assert(s.summary()==nil)
local function signal()
    local listeners={}
    return {Connect=function(_,f) local c={active=true};function c:Disconnect() self.active=false end;listeners[#listeners+1]={f=f,c=c};return c end,
        fire=function(_,...) for _,l in ipairs(listeners) do if l.c.active then l.f(...) end end end}
end
local all={}
local function object(kind)
    local data={kind=kind,children={},Visible=true,AbsoluteSize={X=1920,Y=1080},Activated=signal(),Destroying=signal(),change=signal()}
    local o
    function data:GetPropertyChangedSignal() return self.change end
    function data:IsA(x) return self.kind==x end
    function data:GetChildren() local c={} for _,v in ipairs(self.children) do if v.Parent==self then c[#c+1]=v end end return c end
    function data:FindFirstChild(n) for _,v in ipairs(self:GetChildren()) do if v.Name==n then return v end end end
    function data:Destroy() self.Destroying:fire();for _,v in ipairs(self:GetChildren()) do v:Destroy() end;self.Parent=nil end
    o=setmetatable({}, {__index=data,__newindex=function(_,k,v) data[k]=v;if k=="Parent" and v then v.children[#v.children+1]=o end end})
    all[#all+1]=o;return o
end
local pg=object("PlayerGui")
local pl={DisplayName="Example",WaitForChild=function() return pg end,GetNetworkPing=function()return .025 end}
local players={LocalPlayer=pl,PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayers=function()return {pl}end}
local run={PreRender=signal()}
game={PlaceId=42,GetService=function(_,x) return x=="Players" and players or run end}
Instance={new=object}
local function v(...)return {...}end
Color3={fromRGB=v};UDim2={fromOffset=v,fromScale=v};UDim={new=v};Vector2={new=v}
Enum={Font={},TextXAlignment={},TextTruncate={}}
local pending
task={spawn=function(fn) pending=coroutine.create(fn);assert(coroutine.resume(pending)) end,wait=function()coroutine.yield()end}
dofile("Nexora/Nexora.client.lua")
assert(pg:FindFirstChild("NexoraLive"))
local function get(text,kind)
    for i=#all,1,-1 do local o=all[i];if o.Parent and o.Text==text and (not kind or o:IsA(kind)) then return o end end
end
local function click(name) local b=assert(get(name,"TextButton"),name);b.Activated:fire() end
for i=1,60 do run.PreRender:fire(1/60) end
assert(coroutine.resume(pending))
assert(get("60 FPS","TextLabel") and get("25 ms","TextLabel"))
click("Performa");assert(pg:FindFirstChild("NexoraLive"))
click("Log sesi");players.PlayerAdded:fire();assert(coroutine.resume(pending))
click("Bersihkan log")
click("Pengaturan");click("Nama profil: disamarkan");assert(get("Nama profil: ditampilkan","TextButton"))
click("Jeda pengukuran");assert(get("Lanjutkan pengukuran","TextButton"))
click("Reset histori pengukuran");click("Lanjutkan pengukuran")
click("Ringkasan");assert(get("Profil: Example","TextLabel"))
click("Kecilkan");click("Nexora  ↗");click("Tutup");assert(not pg:FindFirstChild("NexoraLive"))
assert(coroutine.resume(pending));assert(coroutine.status(pending)=="dead")
print("PASS: series, runtime smoke, real sample calculation, four pages, log/privacy/pause/reset/minimize/close and cleanup")
