-- KebunLab | simulasi lokal. Pasang sebagai LocalScript di StarterPlayerScripts.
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
local old = root:FindFirstChild("KebunLab")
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
local gui=make("ScreenGui",root,{Name="KebunLab",ResetOnSpawn=false})
local base=box(gui,0,0,496,492,dark)
base.AnchorPoint=Vector2.new(0.5,0.5)
base.Position=UDim2.fromScale(0.5,0.5)
local scale=make("UIScale",base,{Scale=1})
local function fit()
    local size=gui.AbsoluteSize
    scale.Scale=math.min(1,math.max(0.1,(size.X-20)/496),math.max(0.1,(size.Y-20)/492))
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()
local function label(x,y,w,h,t,size,col)
    return make("TextLabel",base,{Text=t,TextSize=size,TextColor3=col or ink,
        BackgroundTransparency=1,Font=Enum.Font.GothamMedium,
        TextXAlignment=Enum.TextXAlignment.Left,Position=UDim2.fromOffset(x,y),
        Size=UDim2.fromOffset(w,h)})
end
local state=fresh()
local render
local function button(x,y,w,t,action)
    local b=box(base,x,y,w,38,panel,"TextButton")
    b.Font=Enum.Font.GothamMedium
    b.TextSize=14
    b.TextColor3=ink
    b.Text=t
    b.Activated:Connect(function()
        action()
        if gui.Parent then render() end
    end)
    return b
end
label(22,15,230,32,"KebunLab",25,mint)
label(22,49,435,20,"Simulasi lokal  /  Pasang & pecah",14,muted)
button(430,17,44,"×",function() gui:Destroy() end)
local worldLabel=label(22,80,250,25,"",17)
local stats=label(280,80,200,25,"",14,muted)
local cells={}
for i=1,capacity do
    cells[i]=box(base,22+(i-1)%8*57,116+math.floor((i-1)/8)*39,51,33,panel)
end
local note=label(22,234,455,26,"",15)
local summary=label(22,263,458,24,"",13,muted)
local run=button(22,304,148,"Mulai",function()
    state.running=not state.running
    state.note=state.running and "Berjalan" or "Jeda"
end)
button(178,304,140,"Satu langkah",function() state.running=false tickOnce(state) end)
local speed=button(326,304,148,"",function() state.speed=state.speed%3+1 end)
local rotation=button(22,351,220,"",function() state.rotate=not state.rotate end)
button(250,351,224,"World berikutnya",function() state.running=false nextWorld(state) end)
button(22,398,220,"Tambah 20 blok",function() state.stock=state.stock+20 state.note="Stok ditambah" end)
button(250,398,224,"Reset simulasi",function() state=fresh() end)
label(22,447,460,28,"Kuning = terpasang   ·   Hijau = selesai   ·   Progres sesi ini",13,muted)
local speeds={1,2,4}
render=function()
    worldLabel.Text=names[state.world].."   "..state.progress[state.world].."/24"
    stats.Text="Stok "..state.stock.."    Selesai "..state.total.."/72"
    for i,c in ipairs(cells) do
        c.BackgroundColor3=i<=state.progress[state.world] and mint or
            (state.placed and i==state.progress[state.world]+1 and rgb(249,192,93) or panel)
    end
    note.Text=state.note
    summary.Text=string.format("Kemangi %d/24     Pandan %d/24     Serai %d/24",table.unpack(state.progress))
    run.Text=state.running and "Jeda" or "Mulai / lanjut"
    run.BackgroundColor3=mint
    run.TextColor3=dark
    rotation.Text=state.rotate and "Rotasi otomatis aktif" or "Rotasi otomatis mati"
    speed.Text="Kecepatan "..speeds[state.speed].."×"
end
render()
task.spawn(function()
    while gui.Parent do
        task.wait(0.55/speeds[state.speed])
        if gui.Parent and state.running then tickOnce(state) render() end
    end
end)
