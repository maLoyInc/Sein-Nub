-- Nexora | Standalone local observation dashboard.
-- For an authorized Roblox experience: StarterPlayerScripts / LocalScript.
-- No license, remote game actions, simulated gameplay, or external requests.
local function duration(t)
    t=math.max(0,math.floor(t))
    return string.format("%02d:%02d:%02d",math.floor(t/3600),math.floor(t/60)%60,t%60)
end
local function series(capacity)
    local a={}
    return {
        push=function(v) if type(v)=="number" and v==v and v>=0 and v<math.huge then
            a[#a+1]=v
            if #a>capacity then table.remove(a,1) end
        end end,
        values=function() return a end,
        summary=function()
            if #a==0 then return nil,nil,nil end
            local total,lo,hi=0,a[1],a[1]
            for _,v in ipairs(a) do total=total+v;lo=math.min(lo,v);hi=math.max(hi,v) end
            return total/#a,lo,hi
        end,
        reset=function() a={} end
    }
end
if not game then return {duration=duration,series=series} end
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
assert(player,"Run Nexora as a client LocalScript")
local parent=player:WaitForChild("PlayerGui")
local prior=parent:FindFirstChild("NexoraLive")
if prior then prior:Destroy() end
local function create(class,par,props)
    local o=Instance.new(class)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=par
    return o
end
local C=Color3.fromRGB
local bg,side,panel,stroke,accent,ink,muted=C(15,22,33),C(21,31,45),C(28,41,58),C(46,65,83),C(82,225,207),C(235,244,251),C(162,181,199)
local function rect(p,x,y,w,h,col,class)
    local o=create(class or "Frame",p,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=col,BorderSizePixel=0})
    create("UICorner",o,{CornerRadius=UDim.new(0,10)})
    return o
end
local function label(p,x,y,w,h,content,size,color,strong)
    return create("TextLabel",p,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,Text=content,TextSize=size,TextColor3=color or ink,Font=strong and Enum.Font.GothamBold or Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function button(p,x,y,w,h,title,fn,active)
    local b=rect(p,x,y,w,h,active and accent or panel,"TextButton")
    b.Text=title;b.TextSize=14;b.TextColor3=active and bg or ink;b.Font=Enum.Font.GothamMedium;b.AutoButtonColor=true
    b.Activated:Connect(fn)
    return b
end
local gui=create("ScreenGui",parent,{Name="NexoraLive",DisplayOrder=80,ResetOnSpawn=false})
local frame=rect(gui,0,0,1000,608,bg)
frame.AnchorPoint=Vector2.new(.5,.5);frame.Position=UDim2.fromScale(.5,.5)
local sc=create("UIScale",frame,{Scale=1})
local function fit()
    local v=gui.AbsoluteSize
    if v.X>0 and v.Y>0 then sc.Scale=math.min(1.25,v.X*.94/1000,v.Y*.86/608) end
end
local connections={}
local function connect(signal,fn)
    local c=signal:Connect(fn)
    connections[#connections+1]=c
    return c
end
connect(gui:GetPropertyChangedSignal("AbsoluteSize"),fit);fit()
local start=os.clock()
local fpsHistory,pingHistory=series(45),series(45)
local last={fps=nil,ping=nil,online=#Players:GetPlayers()}
local log={}
local mutedNames=true
local paused=false
local active=true
local page=1
local draw,refresh
local function event(msg)
    log[#log+1]={t=duration(os.clock()-start),msg=msg}
    if #log>60 then table.remove(log,1) end
end
event("Panel dibuka")
connect(Players.PlayerAdded,function() event("Pemain bergabung");last.online=#Players:GetPlayers() end)
connect(Players.PlayerRemoving,function() event("Pemain keluar");last.online=math.max(0,#Players:GetPlayers()-1) end)
local launcher=button(gui,16,60,126,40,"Nexora  ↗",function() frame.Visible=true end,true)
launcher.Visible=false
launcher.Activated:Connect(function() launcher.Visible=false end)
local header=label(frame,24,10,390,48,"NEXORA  /  LIVE",23,accent,true)
label(frame,24,53,620,24,"Pemantauan client  •  Data sesi aktual",14,muted)
button(frame,812,17,72,38,"Kecilkan",function() frame.Visible=false;launcher.Visible=true end)
button(frame,898,17,78,38,"Tutup",function() gui:Destroy() end)
local nav=rect(frame,18,91,192,497,side)
local content=rect(frame,224,91,758,497,side)
local names={"Ringkasan","Performa","Log sesi","Pengaturan"}
local function metricsCard(p,x,y,title)
    local card=rect(p,x,y,225,88,panel)
    label(card,14,8,197,25,title,14,muted)
    return label(card,14,34,197,41,"—",27,accent,true)
end
local function clear(p)
    for _,o in ipairs(p:GetChildren()) do if not o:IsA("UICorner") then o:Destroy() end end
end
local function value(v,suffix)
    return v and string.format("%.0f%s",v,suffix or "") or "—"
end
local function graph(p,x,y,w,h,src,title)
    local card=rect(p,x,y,w,h,panel)
    label(card,12,4,w-24,28,title,14,muted,true)
    local bars={}
    local count=45
    local step=(w-24)/count
    for i=1,count do
        bars[i]=create("Frame",card,{BorderSizePixel=0,BackgroundColor3=accent,Position=UDim2.fromOffset(12+(i-1)*step,h-14),Size=UDim2.fromOffset(math.max(1,step-2),0),AnchorPoint=Vector2.new(0,1),Visible=false})
    end
    return function()
        local a=src.values()
        local _,_,hi=src.summary()
        local max=math.max(1,hi or 1)
        for i=1,count do local d=a[i]
            bars[i].Visible=d~=nil
            bars[i].Size=UDim2.fromOffset(math.max(1,step-2),d and math.max(1,(h-54)*d/max) or 0)
        end
    end
end
draw=function(i)
    page=i
    clear(nav);clear(content)
    for j,name in ipairs(names) do button(nav,10,12+(j-1)*52,172,42,name,function() draw(j) end,i==j) end
    label(nav,12,434,170,18,"Observasi saja",12,muted)
    label(content,18,12,720,34,names[i],24,ink,true)
    if i==1 then
        local who=label(content,18,52,720,27,"",17,ink)
        label(content,18,81,720,26,"Place ID: "..tostring(game.PlaceId),13,muted)
        local f=metricsCard(content,18,118,"Frame rate")
        local p=metricsCard(content,267,118,"Network ping")
        local n=metricsCard(content,516,118,"Pemain online")
        local timer=label(content,18,223,708,40,"",22,ink,true)
        local updateGraph=graph(content,18,278,722,194,fpsHistory,"FPS • 45 sampel terakhir")
        refresh=function()
            who.Text="Profil: "..(mutedNames and "Disamarkan" or player.DisplayName)
            f.Text=value(last.fps," FPS");p.Text=value(last.ping," ms");n.Text=tostring(last.online)
            timer.Text="Durasi sesi  "..duration(os.clock()-start).."   ·   "..(paused and "Jeda" or "Aktif")
            updateGraph()
        end
    elseif i==2 then
        local a=graph(content,18,58,722,174,fpsHistory,"FPS")
        local b=graph(content,18,244,722,174,pingHistory,"Ping (ms)")
        local summary=label(content,18,433,722,40,"",15,muted)
        refresh=function()
            a();b()
            local f,lo,hi=fpsHistory.summary()
            local p=pingHistory.summary()
            summary.Text="FPS rata-rata "..value(f).."   min "..value(lo).."   max "..value(hi).."   •   Ping rata-rata "..value(p," ms")
        end
    elseif i==3 then
        button(content,588,10,150,38,"Bersihkan log",function() log={};event("Log dibersihkan");draw(3) end)
        local lines={}
        for k=1,11 do lines[k]=label(content,20,57+(k-1)*37,708,32,"",15,ink) end
        refresh=function()
            for k=1,#lines do
                local e=log[#log-k+1]
                lines[k].Text=e and (e.t.."    "..e.msg) or ""
            end
        end
    else
        local nameButton=button(content,18,61,285,42,"",function() mutedNames=not mutedNames;event("Privasi profil diubah");draw(4) end,true)
        local pauseButton=button(content,18,117,285,42,"",function() paused=not paused;event(paused and "Pengukuran dijeda" or "Pengukuran dilanjutkan");draw(4) end)
        button(content,18,173,285,42,"Reset histori pengukuran",function() fpsHistory.reset();pingHistory.reset();last.fps=nil;last.ping=nil;event("Histori direset");draw(4) end)
        local t=label(content,18,248,700,100,"Preferensi dan histori hanya tersimpan selama panel terbuka. Panel tidak mengirim permintaan game, mengubah inventaris, mengotomasi permainan, atau mengirim data ke luar.",16,muted)
        t.TextWrapped=true;t.TextTruncate=Enum.TextTruncate.None
        refresh=function()
            nameButton.Text=mutedNames and "Nama profil: disamarkan" or "Nama profil: ditampilkan"
            pauseButton.Text=paused and "Lanjutkan pengukuran" or "Jeda pengukuran"
        end
    end
    refresh()
end
draw(1)
local frames,elapsed=0,0
connect(RunService.PreRender,function(dt)
    if paused or not active then frames=0;elapsed=0;return end
    if dt>0 then frames=frames+1;elapsed=elapsed+dt end
end)
connect(gui.Destroying,function()
    active=false
    for _,c in ipairs(connections) do c:Disconnect() end
end)
task.spawn(function()
    while active and gui.Parent do
        task.wait(1)
        if not active or not gui.Parent then break end
        last.online=#Players:GetPlayers()
        if not paused then
            if elapsed>0 then last.fps=frames/elapsed;fpsHistory.push(last.fps) end
            frames,elapsed=0,0
            local ok,ping=pcall(function() return player:GetNetworkPing() end)
            last.ping=ok and type(ping)=="number" and ping>=0 and ping*1000 or nil
            if last.ping then pingHistory.push(last.ping) end
        end
        if frame.Visible then refresh() end
    end
end)
