-- Nexora | simulasi lokal. Pasang sebagai LocalScript di StarterPlayerScripts.
-- Tidak mengirim input, membaca inventaris game, atau menghubungi server.
local names = {"Kemangi", "Pandan", "Serai"}
local capacity = 24
local function fresh()
    local s = {world=1, stock=40, placed=false, total=0, rotate=true,
        running=false, speed=1, progress={0,0,0}, note="Siap simulasi"}
    return s
end

local function nextWorld(s)
    if s.placed then
        s.note = "Pecahkan blok aktif dulu"
        return false
    end
    for delta=1,#names-1 do
        local w = (s.world + delta - 1) % #names + 1
        if s.progress[w] < capacity then
            s.world = w
            s.note = "Pindah ke " .. names[w]
            return true
        end
    end
    s.note = "Tidak ada petak lain yang tersedia"
    return false
end

local function tickOnce(s)
    if s.placed then
        s.placed = false
        s.progress[s.world] = s.progress[s.world] + 1
        s.total = s.total + 1
        s.note = "Pecah blok #" .. s.progress[s.world]
    elseif s.stock > 0 and s.progress[s.world] < capacity then
        s.stock = s.stock - 1
        s.placed = true
        s.note = "Pasang blok #" .. (s.progress[s.world]+1)
        return
    end
    if s.total == capacity * #names then
        s.running, s.note = false, "Semua world selesai"
    elseif s.stock == 0 then
        s.running, s.note = false, "Stok habis · tambah stok lalu lanjut"
    elseif s.progress[s.world] == capacity then
        if s.rotate then nextWorld(s)
        else s.running, s.note = false, "World penuh · pindah manual" end
    end
end

-- Mode pengujian mesin simulasi tanpa Roblox.
if not game then
    return {fresh=fresh, tickOnce=tickOnce, nextWorld=nextWorld}
end

local player = game:GetService("Players").LocalPlayer
local root = player:WaitForChild("PlayerGui")
local legacy = root:FindFirstChild("KebunLab")
if legacy then legacy:Destroy() end
local old = root:FindFirstChild("Nexora")
if old then old:Destroy() end
local function make(kind,parent,props)
    local o=Instance.new(kind)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=parent
    return o
end
local rgb=Color3.fromRGB
local ink, muted, mint, dark, panel = rgb(237,245,233),rgb(175,193,190),rgb(171,235,139),rgb(18,31,32),rgb(37,56,56)
local function box(parent,x,y,w,h,color,kind)
    local o=make(kind or "Frame",parent,{Position=UDim2.fromOffset(x,y),
        Size=UDim2.fromOffset(w,h),BorderSizePixel=0,BackgroundColor3=color})
    make("UICorner",o,{CornerRadius=UDim.new(0,8)})
    return o
end
local gui=make("ScreenGui",root,{Name="Nexora",ResetOnSpawn=false})
gui.DisplayOrder=80
gui.IgnoreGuiInset=true
local base=box(gui,0,0,1100,704,rgb(23,29,28))
base.AnchorPoint=Vector2.new(.5,.5)
base.Position=UDim2.fromScale(.5,.5)
local scale=make("UIScale",base,{Scale=1})
local function fit()
    local v=gui.AbsoluteSize
    scale.Scale=math.min(1.35,v.X*.93/1100,v.Y*.88/704)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()
local function txt(p,x,y,w,h,t,size,c,b)
    return make("TextLabel",p,{BackgroundTransparency=1,Position=UDim2.fromOffset(x,y),
        Size=UDim2.fromOffset(w,h),Text=t,TextColor3=c or ink,TextSize=size,
        Font=b and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function btn(p,x,y,w,h,t,cb,on)
    local b=box(p,x,y,w,h,on and mint or panel,"TextButton")
    b.Text=t
    b.TextColor3=on and dark or ink
    b.Font=Enum.Font.GothamBold
    b.TextSize=15
    b.Activated:Connect(cb)
    return b
end
local menu={
 {"▦","Dasbor","Dashboard"},
 {"↻","Rotasi Otomatis","Auto Rotation"},
 {"▤","Bangun Pertanian Tanah","Build Dirt Farm"},
 {"⚒","PnB Otomatis","Auto PnB"},
 {"🌱","Penanaman/Pemanenan Otomatis","Auto Plant / Harvest"},
 {"◇","Hapus Dunia","Clear World"},
 {"▣","Kerja Otomatis","Auto Work"},
 {"⌕","Growscan","Growscan"},
 {"▥","Paket Pembelian Otomatis","Auto Buy Packs"},
 {"⇄","Pindah Otomatis","Auto Transfer"},
 {"🎣","Auto Fishing","Auto Fishing"},
 {"+","Operasi Otomatis","Auto Surgery"},
 {"◌","Spam Otomatis","Auto Spam"},
 {"☷","Misc","Misc"},
 {"?","Panduan","Guide"}
}
local groups={[2]={"Farming","Farming"},[6]={"Dunia","World"},[9]={"Utilitas","Utilities"}}
local page,lang,advanced,mask=1,1,false,true
local s=fresh()
local function tr(a,b) return lang==1 and a or b end
local function title(i) return menu[i][lang+1] end
local started=os.clock()
local refresh,show
local reopen=btn(gui,16,80,128,42,"Nexora  ↗",function() base.Visible=true end,true)
reopen.Visible=false
reopen.Activated:Connect(function() reopen.Visible=false end)
local function nav(p,i,x,y,w,h)
    local b=btn(p,x,y,w,h,"",function() show(i) end)
    b.BackgroundColor3=page==i and rgb(47,77,54) or dark
    txt(b,11,0,28,h,menu[i][1],18,page==i and mint or muted,true)
    local t=txt(b,42,0,w-46,h,title(i),15,page==i and mint or ink,page==i)
    t.TextWrapped=true
    t.TextTruncate=Enum.TextTruncate.None
end
local function banner(p)
    local sky=box(p,0,0,800,146,rgb(103,175,173))
    sky.ClipsDescendants=true
    make("UIGradient",sky,{Color=ColorSequence.new(rgb(34,72,67),rgb(255,245,203))})
    local function tile(x,y,w,h,c)
        return make("Frame",sky,{BackgroundColor3=c,BorderSizePixel=0,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h)})
    end
    local sun=tile(634,14,60,60,rgb(255,222,143))
    make("UICorner",sun,{CornerRadius=UDim.new(1,0)})
    for j=1,2 do
        for i=0,49 do
            local h=math.floor((18+8*j+math.abs(math.sin(i*.19+j))*44)*math.min(1,i/25)/6)*6
            tile(16*i,146-h,16,h,j==1 and rgb(61,120,112) or rgb(35,88,75))
        end
    end
    for _,x in ipairs({410,467,722,764}) do
        local y=55+x%31
        tile(x,y,10,140-y,rgb(91,63,41))
        for j=0,2 do tile(x-15-j*6,y-25+j*13,40+j*12,17,rgb(105-j*25,173-j*23,88-j*10)) end
        tile(x-8,y-8,7,7,rgb(255,163,79))
    end
    tile(545,87,73,48,rgb(244,196,127))
    for j=0,6 do tile(536+j*6,83-j*5,91-j*12,6,rgb(181,82,52)) end
    tile(572,103,18,32,dark)
    tile(0,132,800,14,rgb(75,128,65))
    tile(0,130,800,4,mint)
    local avatar=box(sky,22,26,78,78,mint,"ImageLabel")
    avatar.Image="rbxthumb://type=AvatarHeadShot&id="..player.UserId.."&w=150&h=150"
    txt(sky,118,32,290,35,tr("Halo, ","Hi, ")..(mask and "******" or player.DisplayName),25,ink,true)
    txt(sky,118,72,275,24,tr("Sesi lokal","Local session").."   /   "..names[s.world],16,ink)
end
local function stats(p)
    local bar=box(p,0,506,800,78,dark)
    local fields={}
    for i,t in ipairs({tr("Lama sesi","Session"),tr("Blok selesai","Blocks done"),"Ping",tr("Pemain di server","Players online")}) do
        local x=(i-1)*200+18
        txt(bar,x,10,180,23,t,15,muted)
        fields[i]=txt(bar,x,34,180,31,"",20,i==2 and mint or ink,true)
    end
    return function()
        local n=math.floor(os.clock()-started)
        fields[1].Text=string.format("%02d:%02d:%02d",math.floor(n/3600),math.floor(n/60)%60,n%60)
        fields[2].Text=tostring(s.total)
        local ok,delay=pcall(function() return player:GetNetworkPing() end)
        fields[3].Text=ok and string.format("%.0f ms",delay*1000) or "—"
        fields[4].Text=tostring(#game:GetService("Players"):GetPlayers())
    end
end
local function home(p)
    banner(p)
    txt(p,0,153,550,38,tr("Simulasi lokal  ·  Tanpa lisensi","Local simulation  ·  No license required"),15,mint,true)
    local card=box(p,0,196,800,141,panel)
    txt(card,20,12,420,34,"↻   "..title(2),21,ink,true)
    local status=txt(card,20,49,530,26,"",16,muted)
    btn(card,598,20,182,46,tr("Buka fitur  →","Open  →"),function() show(2) end,true)
    local count=txt(card,20,81,760,29,"",15)
    local track=box(card,20,115,760,8,dark)
    local fill=box(track,0,0,0,8,mint)
    txt(p,0,351,400,35,tr("Akses cepat","Quick access"),18,ink,true)
    btn(p,590,350,210,35,title(15).."  ↗",function() show(15) end)
    for k,i in ipairs({2,4,5,9}) do
        local b=btn(p,(k-1)*203,397,191,93,"",function() show(i) end)
        txt(b,14,8,165,30,({"🌾","⛏","🌱","📦"})[k].."                 ↗",20,mint)
        local t=txt(b,14,40,165,46,title(i),15,ink,true)
        t.TextWrapped=true
        t.TextTruncate=Enum.TextTruncate.None
    end
    local update=stats(p)
    refresh=function()
        update()
        status.Text=names[s.world].."   /   "..(s.running and tr("Berjalan","Running") or tr("Jeda","Paused"))
        count.Text=string.format("%d / 72   ·   %.1f%%",s.total,s.total*100/72)
        fill.Size=UDim2.fromOffset(760*s.total/72,8)
    end
end
local function simulation(p)
    local info=txt(p,0,0,795,40,"",21,mint,true)
    local cells={}
    for i=1,24 do cells[i]=box(p,(i-1)%8*101,60+math.floor((i-1)/8)*64,92,56,panel) end
    local note=txt(p,0,262,795,32,"",17)
    local run=btn(p,0,320,250,48,"",function() s.running=not s.running end,true)
    btn(p,266,320,250,48,tr("Satu langkah","Step"),function() s.running=false tickOnce(s) end)
    btn(p,532,320,268,48,tr("World berikutnya","Next world"),function() s.running=false nextWorld(s) end)
    local rot=btn(p,0,382,250,48,"",function() s.rotate=not s.rotate end)
    btn(p,266,382,250,48,tr("Tambah 20 blok","Add 20 blocks"),function() s.stock=s.stock+20 end)
    local speed=btn(p,532,382,268,48,"",function() s.speed=s.speed%3+1 end)
    if advanced then btn(p,0,445,250,42,tr("Reset simulasi","Reset simulation"),function() s=fresh() end) end
    local update=stats(p)
    refresh=function()
        update()
        info.Text=names[s.world].."   "..s.progress[s.world].."/24     ·     "..tr("Stok ","Stock ")..s.stock
        note.Text=lang==1 and s.note or ("Local simulation  ·  "..s.total.."/72")
        run.Text=s.running and tr("Jeda","Pause") or tr("Mulai simulasi","Start simulation")
        rot.Text=tr("Rotasi","Rotation").."   "..(s.rotate and "ON" or "OFF")
        speed.Text=tr("Kecepatan","Speed").."   "..2^(s.speed-1).."×"
        for i,c in ipairs(cells) do
            c.BackgroundColor3=i<=s.progress[s.world] and mint or
                (s.placed and i==s.progress[s.world]+1 and rgb(249,192,93) or panel)
        end
    end
end
local function detail(p)
    txt(p,0,12,790,48,menu[page][1].."   "..title(page),24,mint,true)
    local copy
    if page==15 then
        copy=tr("Buka Rotasi atau PnB untuk simulasi pasang dan pecah blok. Kuning berarti terpasang, hijau berarti selesai. Mode Lanjutan membuka reset. Data hanya bertahan selama sesi ini.","Use Rotation or PnB to simulate placing and breaking blocks. Yellow means placed, green means complete. Advanced mode unlocks reset. Data lasts for this session only.")
    elseif page==14 then
        copy=tr("Atur tampilan nama di dasbor. Progres hanya tersimpan selama panel terbuka.","Choose whether to show your display name. Progress lasts while this panel is open.")
        btn(p,0,230,320,46,mask and tr("Tampilkan nama","Show name") or tr("Samarkan nama","Hide name"),function() mask=not mask show(14) end,true)
        btn(p,340,230,250,46,tr("Reset simulasi","Reset simulation"),function() s=fresh() show(1) end)
    elseif page==8 then
        local rows={}
        for i,n in ipairs(names) do rows[i]=txt(p,0,220+i*42,710,35,"",18) end
        copy=tr("Ringkasan tiga world simulasi lokal.","Local simulation overview.")
        refresh=function() for i,t in ipairs(rows) do t.Text=names[i].."   ·   "..s.progress[i].."/24" end end
    else
        copy=tr("Menu ini belum terhubung ke Growblox. Tidak ada tindakan yang dijalankan di game.","This menu is not connected to Growblox. No in-game actions are performed.")
    end
    local t=txt(p,0,75,760,125,copy,18,muted)
    t.TextWrapped=true
    t.TextTruncate=Enum.TextTruncate.None
    btn(p,0,465,200,45,"←   "..title(1),function() show(1) end)
end
local screen
show=function(i)
    page=i
    refresh=function() end
    if screen then screen:Destroy() end
    screen=box(base,0,0,1100,704,base.BackgroundColor3)
    local side=box(screen,0,0,252,704,dark)
    txt(side,18,12,220,50,"🌿  Nexora",23,mint,true)
    local y=72
    for n=1,14 do
        if groups[n] then
            txt(side,21,y,205,24,groups[n][lang],14,muted,true)
            y=y+24
        end
        nav(side,n,8,y,236,38)
        y=y+39
    end
    txt(screen,276,12,395,54,title(i),20,ink,true).TextWrapped=true
    btn(screen,675,18,112,40,advanced and tr("Lanjutan","Advanced") or tr("Pemula","Beginner"),function() advanced=not advanced show(page) end,true)
    btn(screen,797,18,65,40,lang==1 and "ID" or "EN",function() lang=3-lang show(page) end)
    btn(screen,872,18,60,40,"?",function() show(15) end)
    btn(screen,942,18,60,40,"−",function() base.Visible=false reopen.Visible=true end)
    btn(screen,1012,18,60,40,"×",function() gui:Destroy() end)
    local p=box(screen,276,86,800,588,screen.BackgroundColor3)
    if i==1 then home(p) elseif i==2 or i==4 then simulation(p) else detail(p) end
    refresh()
end
show(1)
task.spawn(function()
    while gui.Parent do
        task.wait(.55/2^(s.speed-1))
        if not gui.Parent then break end
        if s.running then tickOnce(s) end
        if base.Visible then refresh() end
    end
end)
