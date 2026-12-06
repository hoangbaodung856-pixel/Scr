--[[
    PRISM UI (V10)
    Ngôn ngữ thiết kế riêng: "Dock + Aurora".
      • Dock icon bên trái (không phải danh sách tab xám), viền gradient chuyển động, ánh sáng nền (aurora) trôi nhẹ
      • Card nổi có ánh kim, vạch accent, switch gradient bật nảy, slider phát sáng, keycap 3D, popup chọn màu có preset
      • 8 theme độc quyền: Aurora, Ember, Nebula, Matcha, Obsidian, Void, Sakura (sáng), Glacier (sáng)
    Không còn nút bóng nổi. Thu nhỏ = gập còn thanh tiêu đề. Phím tắt ẩn/hiện: MinimizeKey (mặc định RightShift).

    API (giữ dạng Options/Flags):
      local Prism = loadstring(readfile("PrismUI.lua"))()
      local Win = Prism:CreateWindow({ Title = "Prism", SubTitle = "v10", Theme = "Aurora" })
      local Tab = Win:AddTab({ Title = "Main", Icon = "home" })
      Tab:AddToggle("T1", { Title = "Bật", Default = false, Callback = print })
      Prism.InterfaceManager:BuildInterfaceSection(Tab) ; Prism.SaveManager:BuildConfigSection(Tab)
--]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

local genv = (typeof(getgenv) == "function" and getgenv()) or _G
if genv.PrismUI and type(genv.PrismUI.Destroy) == "function" then
    pcall(function() genv.PrismUI:Destroy() end)
end

local Library = {
    Version = "10.0",
    Options = {},
    Unloaded = false,
    Window = nil,
    Theme = "Aurora",
    Alpha = 0.08,
    Blur = false,
    Ambient = true,
    Compact = false,
    MinimizeKey = Enum.KeyCode.RightShift,
    DialogOpen = false,
    Strings = {
        Close = "Đóng giao diện", CloseConfirm = "Bạn có chắc muốn đóng giao diện không?",
        Yes = "Đóng", No = "Ở lại", Done = "Xong", Cancel = "Hủy", Search = "Tìm...", SearchAll = "Tìm chức năng...",
    },
}

-- ==========================================
-- ICONS (Lucide)
-- ==========================================
local Icons = {
    ["accessibility"]=10709751939, ["activity"]=10709752035, ["air-vent"]=10709752131,
    ["airplay"]=10709752254, ["alarm-check"]=10709752405, ["alarm-clock"]=10709752630,
    ["alarm-clock-off"]=10709752508, ["alarm-minus"]=10709752732, ["alarm-plus"]=10709752825,
    ["album"]=10709752906, ["alert-circle"]=10709752996, ["alert-octagon"]=10709753064,
    ["alert-triangle"]=10709753149, ["align-center"]=10709753570, ["align-center-horizontal"]=10709753272,
    ["align-center-vertical"]=10709753421, ["align-end-horizontal"]=10709753692,
    ["align-end-vertical"]=10709753808, ["align-horizontal-distribute-center"]=10747779791,
    ["align-horizontal-distribute-end"]=10747784534, ["align-horizontal-distribute-start"]=10709754118,
    ["align-horizontal-justify-center"]=10709754204, ["align-horizontal-justify-end"]=10709754317,
    ["align-horizontal-justify-start"]=10709754436, ["align-horizontal-space-around"]=10709754590,
    ["align-horizontal-space-between"]=10709754749, ["align-justify"]=10709759610,
    ["align-left"]=10709759764, ["align-right"]=10709759895, ["align-start-horizontal"]=10709760051,
    ["align-start-vertical"]=10709760244, ["align-vertical-distribute-center"]=10709760351,
    ["align-vertical-distribute-end"]=10709760434, ["align-vertical-distribute-start"]=10709760612,
    ["align-vertical-justify-center"]=10709760814, ["align-vertical-justify-end"]=10709761003,
    ["align-vertical-justify-start"]=10709761176, ["align-vertical-space-around"]=10709761324,
    ["align-vertical-space-between"]=10709761434, ["anchor"]=10709761530, ["angry"]=10709761629,
    ["annoyed"]=10709761722, ["aperture"]=10709761813, ["apple"]=10709761889, ["archive"]=10709762233,
    ["archive-restore"]=10709762058, ["armchair"]=10709762327, ["arrow-big-down"]=10747796644,
    ["arrow-big-left"]=10709762574, ["arrow-big-right"]=10709762727, ["arrow-big-up"]=10709762879,
    ["arrow-down"]=10709767827, ["arrow-down-circle"]=10709763034, ["arrow-down-left"]=10709767656,
    ["arrow-down-right"]=10709767750, ["arrow-left"]=10709768114, ["arrow-left-circle"]=10709767936,
    ["arrow-left-right"]=10709768019, ["arrow-right"]=10709768347, ["arrow-right-circle"]=10709768226,
    ["arrow-up"]=10709768939, ["arrow-up-circle"]=10709768432, ["arrow-up-down"]=10709768538,
    ["arrow-up-left"]=10709768661, ["arrow-up-right"]=10709768787, ["asterisk"]=10709769095,
    ["at-sign"]=10709769286, ["award"]=10709769406, ["axe"]=10709769508, ["axis-3d"]=10709769598,
    ["baby"]=10709769732, ["backpack"]=10709769841, ["baggage-claim"]=10709769935, ["banana"]=10709770005,
    ["banknote"]=10709770178, ["bar-chart"]=10709773755, ["bar-chart-2"]=10709770317,
    ["bar-chart-3"]=10709770431, ["bar-chart-4"]=10709770560, ["bar-chart-horizontal"]=10709773669,
    ["barcode"]=10747360675, ["baseline"]=10709773863, ["bath"]=10709773963, ["battery"]=10709774640,
    ["battery-charging"]=10709774068, ["battery-full"]=10709774206, ["battery-low"]=10709774370,
    ["battery-medium"]=10709774513, ["beaker"]=10709774756, ["bed"]=10709775036, ["bed-double"]=10709774864,
    ["bed-single"]=10709774968, ["beer"]=10709775167, ["bell"]=10709775704, ["bell-minus"]=10709775241,
    ["bell-off"]=10709775320, ["bell-plus"]=10709775448, ["bell-ring"]=10709775560, ["bike"]=10709775894,
    ["binary"]=10709776050, ["bitcoin"]=10709776126, ["bluetooth"]=10709776655,
    ["bluetooth-connected"]=10709776240, ["bluetooth-off"]=10709776344, ["bluetooth-searching"]=10709776501,
    ["bold"]=10747813908, ["bomb"]=10709781460, ["bone"]=10709781605, ["book"]=10709781824,
    ["book-open"]=10709781717, ["bookmark"]=10709782154, ["bookmark-minus"]=10709781919,
    ["bookmark-plus"]=10709782044, ["bot"]=10709782230, ["box"]=10709782497, ["box-select"]=10709782342,
    ["boxes"]=10709782582, ["briefcase"]=10709782662, ["brush"]=10709782758, ["bug"]=10709782845,
    ["building"]=10709783051, ["building-2"]=10709782939, ["bus"]=10709783137, ["cake"]=10709783217,
    ["calculator"]=10709783311, ["calendar"]=10709789505, ["calendar-check"]=10709783474,
    ["calendar-check-2"]=10709783392, ["calendar-clock"]=10709783577, ["calendar-days"]=10709783673,
    ["calendar-heart"]=10709783835, ["calendar-minus"]=10709783959, ["calendar-off"]=10709788784,
    ["calendar-plus"]=10709788937, ["calendar-range"]=10709789053, ["calendar-search"]=10709789200,
    ["calendar-x"]=10709789407, ["calendar-x-2"]=10709789329, ["camera"]=10709789686,
    ["camera-off"]=10747822677, ["car"]=10709789810, ["carrot"]=10709789960, ["cast"]=10709790097,
    ["charge"]=10709790202, ["check"]=10709790644, ["check-circle"]=10709790387,
    ["check-circle-2"]=10709790298, ["check-square"]=10709790537, ["chef-hat"]=10709790757,
    ["cherry"]=10709790875, ["chevron-down"]=10709790948, ["chevron-first"]=10709791015,
    ["chevron-last"]=10709791130, ["chevron-left"]=10709791281, ["chevron-right"]=10709791437,
    ["chevron-up"]=10709791523, ["chevrons-down"]=10709796864, ["chevrons-down-up"]=10709791632,
    ["chevrons-left"]=10709797151, ["chevrons-left-right"]=10709797006, ["chevrons-right"]=10709797382,
    ["chevrons-right-left"]=10709797274, ["chevrons-up"]=10709797622, ["chevrons-up-down"]=10709797508,
    ["chrome"]=10709797725, ["circle"]=10709798174, ["circle-dot"]=10709797837,
    ["circle-ellipsis"]=10709797985, ["circle-slashed"]=10709798100, ["citrus"]=10709798276,
    ["clapperboard"]=10709798350, ["clipboard"]=10709799288, ["clipboard-check"]=10709798443,
    ["clipboard-copy"]=10709798574, ["clipboard-edit"]=10709798682, ["clipboard-list"]=10709798792,
    ["clipboard-signature"]=10709798890, ["clipboard-type"]=10709798999, ["clipboard-x"]=10709799124,
    ["clock"]=10709805144, ["clock-1"]=10709799535, ["clock-10"]=10709799718, ["clock-11"]=10709799818,
    ["clock-12"]=10709799962, ["clock-2"]=10709803876, ["clock-3"]=10709803989, ["clock-4"]=10709804164,
    ["clock-5"]=10709804291, ["clock-6"]=10709804435, ["clock-7"]=10709804599, ["clock-8"]=10709804784,
    ["clock-9"]=10709804996, ["cloud"]=10709806740, ["cloud-cog"]=10709805262, ["cloud-drizzle"]=10709805371,
    ["cloud-fog"]=10709805477, ["cloud-hail"]=10709805596, ["cloud-lightning"]=10709805727,
    ["cloud-moon"]=10709805942, ["cloud-moon-rain"]=10709805838, ["cloud-off"]=10709806060,
    ["cloud-rain"]=10709806277, ["cloud-rain-wind"]=10709806166, ["cloud-snow"]=10709806374,
    ["cloud-sun"]=10709806631, ["cloud-sun-rain"]=10709806475, ["cloudy"]=10709806859,
    ["clover"]=10709806995, ["code"]=10709810463, ["code-2"]=10709807111, ["codepen"]=10709810534,
    ["codesandbox"]=10709810676, ["coffee"]=10709810814, ["cog"]=10709810948, ["coins"]=10709811110,
    ["columns"]=10709811261, ["command"]=10709811365, ["compass"]=10709811445, ["component"]=10709811595,
    ["concierge-bell"]=10709811706, ["connection"]=10747361219, ["contact"]=10709811834,
    ["contrast"]=10709811939, ["cookie"]=10709812067, ["copy"]=10709812159, ["copyleft"]=10709812251,
    ["copyright"]=10709812311, ["corner-down-left"]=10709812396, ["corner-down-right"]=10709812485,
    ["corner-left-down"]=10709812632, ["corner-left-up"]=10709812784, ["corner-right-down"]=10709812939,
    ["corner-right-up"]=10709813094, ["corner-up-left"]=10709813185, ["corner-up-right"]=10709813281,
    ["cpu"]=10709813383, ["croissant"]=10709818125, ["crop"]=10709818245, ["cross"]=10709818399,
    ["crosshair"]=10709818534, ["crown"]=10709818626, ["cup-soda"]=10709818763, ["curly-braces"]=10709818847,
    ["currency"]=10709818931, ["database"]=10709818996, ["delete"]=10709819059, ["diamond"]=10709819149,
    ["dice-1"]=10709819266, ["dice-2"]=10709819361, ["dice-3"]=10709819508, ["dice-4"]=10709819670,
    ["dice-5"]=10709819801, ["dice-6"]=10709819896, ["dices"]=10723343321, ["diff"]=10723343416,
    ["disc"]=10723343537, ["divide"]=10723343805, ["divide-circle"]=10723343636,
    ["divide-square"]=10723343737, ["dollar-sign"]=10723343958, ["download"]=10723344270,
    ["download-cloud"]=10723344088, ["droplet"]=10723344432, ["droplets"]=10734883356,
    ["drumstick"]=10723344737, ["edit"]=10734883598, ["edit-2"]=10723344885, ["edit-3"]=10723345088,
    ["egg"]=10723345518, ["egg-fried"]=10723345347, ["electricity"]=10723345749,
    ["electricity-off"]=10723345643, ["equal"]=10723345990, ["equal-not"]=10723345866,
    ["eraser"]=10723346158, ["euro"]=10723346372, ["expand"]=10723346553, ["external-link"]=10723346684,
    ["eye"]=10723346959, ["eye-off"]=10723346871, ["factory"]=10723347051, ["fan"]=10723354359,
    ["fast-forward"]=10723354521, ["feather"]=10723354671, ["figma"]=10723354801, ["file"]=10723374641,
    ["file-archive"]=10723354921, ["file-audio"]=10723355148, ["file-audio-2"]=10723355026,
    ["file-axis-3d"]=10723355272, ["file-badge"]=10723355622, ["file-badge-2"]=10723355451,
    ["file-bar-chart"]=10723355887, ["file-bar-chart-2"]=10723355746, ["file-box"]=10723355989,
    ["file-check"]=10723356210, ["file-check-2"]=10723356100, ["file-clock"]=10723356329,
    ["file-code"]=10723356507, ["file-cog"]=10723356830, ["file-cog-2"]=10723356676,
    ["file-diff"]=10723357039, ["file-digit"]=10723357151, ["file-down"]=10723357322,
    ["file-edit"]=10723357495, ["file-heart"]=10723357637, ["file-image"]=10723357790,
    ["file-input"]=10723357933, ["file-json"]=10723364435, ["file-json-2"]=10723364361,
    ["file-key"]=10723364605, ["file-key-2"]=10723364515, ["file-line-chart"]=10723364725,
    ["file-lock"]=10723364957, ["file-lock-2"]=10723364861, ["file-minus"]=10723365254,
    ["file-minus-2"]=10723365086, ["file-output"]=10723365457, ["file-pie-chart"]=10723365598,
    ["file-plus"]=10723365877, ["file-plus-2"]=10723365766, ["file-question"]=10723365987,
    ["file-scan"]=10723366167, ["file-search"]=10723366550, ["file-search-2"]=10723366340,
    ["file-signature"]=10723366741, ["file-spreadsheet"]=10723366962, ["file-symlink"]=10723367098,
    ["file-terminal"]=10723367244, ["file-text"]=10723367380, ["file-type"]=10723367606,
    ["file-type-2"]=10723367509, ["file-up"]=10723367734, ["file-video"]=10723373884,
    ["file-video-2"]=10723367834, ["file-volume"]=10723374172, ["file-volume-2"]=10723374030,
    ["file-warning"]=10723374276, ["file-x"]=10723374544, ["file-x-2"]=10723374378, ["files"]=10723374759,
    ["film"]=10723374981, ["filter"]=10723375128, ["fingerprint"]=10723375250, ["flag"]=10723375890,
    ["flag-off"]=10723375443, ["flag-triangle-left"]=10723375608, ["flag-triangle-right"]=10723375727,
    ["flame"]=10723376114, ["flashlight"]=10723376471, ["flashlight-off"]=10723376365,
    ["flask-conical"]=10734883986, ["flask-round"]=10723376614, ["flip-horizontal"]=10723376884,
    ["flip-horizontal-2"]=10723376745, ["flip-vertical"]=10723377138, ["flip-vertical-2"]=10723377026,
    ["flower"]=10747830374, ["flower-2"]=10723377305, ["focus"]=10723377537, ["folder"]=10723387563,
    ["folder-archive"]=10723384478, ["folder-check"]=10723384605, ["folder-clock"]=10723384731,
    ["folder-closed"]=10723384893, ["folder-cog"]=10723385213, ["folder-cog-2"]=10723385036,
    ["folder-down"]=10723385338, ["folder-edit"]=10723385445, ["folder-heart"]=10723385545,
    ["folder-input"]=10723385721, ["folder-key"]=10723385848, ["folder-lock"]=10723386005,
    ["folder-minus"]=10723386127, ["folder-open"]=10723386277, ["folder-output"]=10723386386,
    ["folder-plus"]=10723386531, ["folder-search"]=10723386787, ["folder-search-2"]=10723386674,
    ["folder-symlink"]=10723386930, ["folder-tree"]=10723387085, ["folder-up"]=10723387265,
    ["folder-x"]=10723387448, ["folders"]=10723387721, ["form-input"]=10723387841, ["forward"]=10723388016,
    ["frame"]=10723394389, ["framer"]=10723394565, ["frown"]=10723394681, ["fuel"]=10723394846,
    ["function-square"]=10723395041, ["gamepad"]=10723395457, ["gamepad-2"]=10723395215,
    ["gauge"]=10723395708, ["gavel"]=10723395896, ["gem"]=10723396000, ["ghost"]=10723396107,
    ["gift"]=10723396402, ["gift-card"]=10723396225, ["git-branch"]=10723396676,
    ["git-branch-plus"]=10723396542, ["git-commit"]=10723396812, ["git-compare"]=10723396954,
    ["git-fork"]=10723397049, ["git-merge"]=10723397165, ["git-pull-request"]=10723397431,
    ["git-pull-request-closed"]=10723397268, ["git-pull-request-draft"]=10734884302, ["glass"]=10723397788,
    ["glass-2"]=10723397529, ["glass-water"]=10723397678, ["glasses"]=10723397895, ["globe"]=10723404337,
    ["globe-2"]=10723398002, ["grab"]=10723404472, ["graduation-cap"]=10723404691, ["grape"]=10723404822,
    ["grid"]=10723404936, ["grip-horizontal"]=10723405089, ["grip-vertical"]=10723405236,
    ["hammer"]=10723405360, ["hand"]=10723405649, ["hand-metal"]=10723405508, ["hard-drive"]=10723405749,
    ["hard-hat"]=10723405859, ["hash"]=10723405975, ["haze"]=10723406078, ["headphones"]=10723406165,
    ["heart"]=10723406885, ["heart-crack"]=10723406299, ["heart-handshake"]=10723406480,
    ["heart-off"]=10723406662, ["heart-pulse"]=10723406795, ["help-circle"]=10723406988,
    ["hexagon"]=10723407092, ["highlighter"]=10723407192, ["history"]=10723407335, ["home"]=10723407389,
    ["hourglass"]=10723407498, ["ice-cream"]=10723414308, ["image"]=10723415040, ["image-minus"]=10723414487,
    ["image-off"]=10723414677, ["image-plus"]=10723414827, ["import"]=10723415205, ["inbox"]=10723415335,
    ["indent"]=10723415494, ["indian-rupee"]=10723415642, ["infinity"]=10723415766, ["info"]=10723415903,
    ["inspect"]=10723416057, ["italic"]=10723416195, ["japanese-yen"]=10723416363, ["joystick"]=10723416527,
    ["key"]=10723416652, ["keyboard"]=10723416765, ["lamp"]=10723417513, ["lamp-ceiling"]=10723416922,
    ["lamp-desk"]=10723417016, ["lamp-floor"]=10723417131, ["lamp-wall-down"]=10723417240,
    ["lamp-wall-up"]=10723417356, ["landmark"]=10723417608, ["languages"]=10723417703,
    ["laptop"]=10723423881, ["laptop-2"]=10723417797, ["lasso"]=10723424235, ["lasso-select"]=10723424058,
    ["laugh"]=10723424372, ["layers"]=10723424505, ["layout"]=10723425376, ["layout-dashboard"]=10723424646,
    ["layout-grid"]=10723424838, ["layout-list"]=10723424963, ["layout-template"]=10723425187,
    ["leaf"]=10723425539, ["library"]=10723425615, ["life-buoy"]=10723425685, ["lightbulb"]=10723425852,
    ["lightbulb-off"]=10723425762, ["line-chart"]=10723426393, ["link"]=10723426722, ["link-2"]=10723426595,
    ["link-2-off"]=10723426513, ["list"]=10723433811, ["list-checks"]=10734884548, ["list-end"]=10723426886,
    ["list-minus"]=10723426986, ["list-music"]=10723427081, ["list-ordered"]=10723427199,
    ["list-plus"]=10723427334, ["list-start"]=10723427494, ["list-video"]=10723427619,
    ["list-x"]=10723433655, ["loader"]=10723434070, ["loader-2"]=10723433935, ["locate"]=10723434557,
    ["locate-fixed"]=10723434236, ["locate-off"]=10723434379, ["lock"]=10723434711, ["log-in"]=10723434830,
    ["log-out"]=10723434906, ["luggage"]=10723434993, ["magnet"]=10723435069, ["mail"]=10734885430,
    ["mail-check"]=10723435182, ["mail-minus"]=10723435261, ["mail-open"]=10723435342,
    ["mail-plus"]=10723435443, ["mail-question"]=10723435515, ["mail-search"]=10734884739,
    ["mail-warning"]=10734885015, ["mail-x"]=10734885247, ["mails"]=10734885614, ["map"]=10734886202,
    ["map-pin"]=10734886004, ["map-pin-off"]=10734885803, ["maximize"]=10734886735,
    ["maximize-2"]=10734886496, ["medal"]=10734887072, ["megaphone"]=10734887454,
    ["megaphone-off"]=10734887311, ["meh"]=10734887603, ["menu"]=10734887784, ["message-circle"]=10734888000,
    ["message-square"]=10734888228, ["mic"]=10734888864, ["mic-2"]=10734888430, ["mic-off"]=10734888646,
    ["microscope"]=10734889106, ["microwave"]=10734895076, ["milestone"]=10734895310,
    ["minimize"]=10734895698, ["minimize-2"]=10734895530, ["minus"]=10734896206,
    ["minus-circle"]=10734895856, ["minus-square"]=10734896029, ["monitor"]=10734896881,
    ["monitor-off"]=10734896360, ["monitor-speaker"]=10734896512, ["moon"]=10734897102,
    ["more-horizontal"]=10734897250, ["more-vertical"]=10734897387, ["mountain"]=10734897956,
    ["mountain-snow"]=10734897665, ["mouse"]=10734898592, ["mouse-pointer"]=10734898476,
    ["mouse-pointer-2"]=10734898194, ["mouse-pointer-click"]=10734898355, ["move"]=10734900011,
    ["move-3d"]=10734898756, ["move-diagonal"]=10734899164, ["move-diagonal-2"]=10734898934,
    ["move-horizontal"]=10734899414, ["move-vertical"]=10734899821, ["music"]=10734905958,
    ["music-2"]=10734900215, ["music-3"]=10734905665, ["music-4"]=10734905823, ["navigation"]=10734906744,
    ["navigation-2"]=10734906332, ["navigation-2-off"]=10734906144, ["navigation-off"]=10734906580,
    ["network"]=10734906975, ["newspaper"]=10734907168, ["octagon"]=10734907361, ["option"]=10734907649,
    ["outdent"]=10734907933, ["package"]=10734909540, ["package-2"]=10734908151,
    ["package-check"]=10734908384, ["package-minus"]=10734908626, ["package-open"]=10734908793,
    ["package-plus"]=10734909016, ["package-search"]=10734909196, ["package-x"]=10734909375,
    ["paint-bucket"]=10734909847, ["paintbrush"]=10734910187, ["paintbrush-2"]=10734910030,
    ["palette"]=10734910430, ["palmtree"]=10734910680, ["paperclip"]=10734910927,
    ["party-popper"]=10734918735, ["pause"]=10734919336, ["pause-circle"]=10735024209,
    ["pause-octagon"]=10734919143, ["pen-tool"]=10734919503, ["pencil"]=10734919691, ["percent"]=10734919919,
    ["person-standing"]=10734920149, ["phone"]=10734921524, ["phone-call"]=10734920305,
    ["phone-forwarded"]=10734920508, ["phone-incoming"]=10734920694, ["phone-missed"]=10734920845,
    ["phone-off"]=10734921077, ["phone-outgoing"]=10734921288, ["pie-chart"]=10734921727,
    ["piggy-bank"]=10734921935, ["pin"]=10734922324, ["pin-off"]=10734922180, ["pipette"]=10734922497,
    ["pizza"]=10734922774, ["plane"]=10734922971, ["play"]=10734923549, ["play-circle"]=10734923214,
    ["plus"]=10734924532, ["plus-circle"]=10734923868, ["plus-square"]=10734924219, ["podcast"]=10734929553,
    ["pointer"]=10734929723, ["pound-sterling"]=10734929981, ["power"]=10734930466,
    ["power-off"]=10734930257, ["printer"]=10734930632, ["puzzle"]=10734930886, ["quote"]=10734931234,
    ["radio"]=10734931596, ["radio-receiver"]=10734931402, ["rectangle-horizontal"]=10734931777,
    ["rectangle-vertical"]=10734932081, ["recycle"]=10734932295, ["redo"]=10734932822,
    ["redo-2"]=10734932586, ["refresh-ccw"]=10734933056, ["refresh-cw"]=10734933222,
    ["refrigerator"]=10734933465, ["regex"]=10734933655, ["repeat"]=10734933966, ["repeat-1"]=10734933826,
    ["reply"]=10734934252, ["reply-all"]=10734934132, ["rewind"]=10734934347, ["rocket"]=10734934585,
    ["rocking-chair"]=10734939942, ["rotate-3d"]=10734940107, ["rotate-ccw"]=10734940376,
    ["rotate-cw"]=10734940654, ["rss"]=10734940825, ["ruler"]=10734941018, ["russian-ruble"]=10734941199,
    ["sailboat"]=10734941354, ["save"]=10734941499, ["scale"]=10734941912, ["scale-3d"]=10734941739,
    ["scaling"]=10734942072, ["scan"]=10734942565, ["scan-face"]=10734942198, ["scan-line"]=10734942351,
    ["scissors"]=10734942778, ["screen-share"]=10734943193, ["screen-share-off"]=10734942967,
    ["scroll"]=10734943448, ["search"]=10734943674, ["send"]=10734943902,
    ["separator-horizontal"]=10734944115, ["separator-vertical"]=10734944326, ["server"]=10734949856,
    ["server-cog"]=10734944444, ["server-crash"]=10734944554, ["server-off"]=10734944668,
    ["settings"]=10734950309, ["settings-2"]=10734950020, ["share"]=10734950813, ["share-2"]=10734950553,
    ["sheet"]=10734951038, ["shield"]=10734951847, ["shield-alert"]=10734951173,
    ["shield-check"]=10734951367, ["shield-close"]=10734951535, ["shield-off"]=10734951684,
    ["shirt"]=10734952036, ["shopping-bag"]=10734952273, ["shopping-cart"]=10734952479,
    ["shovel"]=10734952773, ["shower-head"]=10734952942, ["shrink"]=10734953073, ["shrub"]=10734953241,
    ["shuffle"]=10734953451, ["sidebar"]=10734954301, ["sidebar-close"]=10734953715,
    ["sidebar-open"]=10734954000, ["sigma"]=10734954538, ["signal"]=10734961133, ["signal-high"]=10734954807,
    ["signal-low"]=10734955080, ["signal-medium"]=10734955336, ["signal-zero"]=10734960878,
    ["siren"]=10734961284, ["skip-back"]=10734961526, ["skip-forward"]=10734961809, ["skull"]=10734962068,
    ["slack"]=10734962339, ["slash"]=10734962600, ["slice"]=10734963024, ["sliders"]=10734963400,
    ["sliders-horizontal"]=10734963191, ["smartphone"]=10734963940, ["smartphone-charging"]=10734963671,
    ["smile"]=10734964441, ["smile-plus"]=10734964188, ["snowflake"]=10734964600, ["sofa"]=10734964852,
    ["sort-asc"]=10734965115, ["sort-desc"]=10734965287, ["speaker"]=10734965419, ["sprout"]=10734965572,
    ["square"]=10734965702, ["star"]=10734966248, ["star-half"]=10734965897, ["star-off"]=10734966097,
    ["stethoscope"]=10734966384, ["sticker"]=10734972234, ["sticky-note"]=10734972463,
    ["stop-circle"]=10734972621, ["stretch-horizontal"]=10734972862, ["stretch-vertical"]=10734973130,
    ["strikethrough"]=10734973290, ["subscript"]=10734973457, ["sun"]=10734974297, ["sun-dim"]=10734973645,
    ["sun-medium"]=10734973778, ["sun-moon"]=10734973999, ["sun-snow"]=10734974130, ["sunrise"]=10734974522,
    ["sunset"]=10734974689, ["superscript"]=10734974850, ["swiss-franc"]=10734975024,
    ["switch-camera"]=10734975214, ["sword"]=10734975486, ["swords"]=10734975692, ["syringe"]=10734975932,
    ["table"]=10734976230, ["table-2"]=10734976097, ["tablet"]=10734976394, ["tag"]=10734976528,
    ["tags"]=10734976739, ["target"]=10734977012, ["tent"]=10734981750, ["terminal"]=10734982144,
    ["terminal-square"]=10734981995, ["text-cursor"]=10734982395, ["text-cursor-input"]=10734982297,
    ["thermometer"]=10734983134, ["thermometer-snowflake"]=10734982571, ["thermometer-sun"]=10734982771,
    ["thumbs-down"]=10734983359, ["thumbs-up"]=10734983629, ["ticket"]=10734983868, ["timer"]=10734984606,
    ["timer-off"]=10734984138, ["timer-reset"]=10734984355, ["toggle-left"]=10734984834,
    ["toggle-right"]=10734985040, ["tornado"]=10734985247, ["toy-brick"]=10747361919, ["train"]=10747362105,
    ["trash"]=10747362393, ["trash-2"]=10747362241, ["tree-deciduous"]=10747362534,
    ["tree-pine"]=10747362748, ["trees"]=10747363016, ["trending-down"]=10747363205,
    ["trending-up"]=10747363465, ["triangle"]=10747363621, ["trophy"]=10747363809, ["truck"]=10747364031,
    ["tv"]=10747364593, ["tv-2"]=10747364302, ["type"]=10747364761, ["umbrella"]=10747364971,
    ["underline"]=10747365191, ["undo"]=10747365484, ["undo-2"]=10747365359, ["unlink"]=10747365771,
    ["unlink-2"]=10747397871, ["unlock"]=10747366027, ["upload"]=10747366434, ["upload-cloud"]=10747366266,
    ["usb"]=10747366606, ["user"]=10747373176, ["user-check"]=10747371901, ["user-cog"]=10747372167,
    ["user-minus"]=10747372346, ["user-plus"]=10747372702, ["user-x"]=10747372992, ["users"]=10747373426,
    ["utensils"]=10747373821, ["utensils-crossed"]=10747373629, ["venetian-mask"]=10747374003,
    ["verified"]=10747374131, ["vibrate"]=10747374489, ["vibrate-off"]=10747374269, ["video"]=10747374938,
    ["video-off"]=10747374721, ["view"]=10747375132, ["voicemail"]=10747375281, ["volume"]=10747376008,
    ["volume-1"]=10747375450, ["volume-2"]=10747375679, ["volume-x"]=10747375880, ["wallet"]=10747376205,
    ["wand"]=10747376565, ["wand-2"]=10747376349, ["watch"]=10747376722, ["waves"]=10747376931,
    ["webcam"]=10747381992, ["wifi"]=10747382504, ["wifi-off"]=10747382268, ["wind"]=10747382750,
    ["wrap-text"]=10747383065, ["wrench"]=10747383470, ["x"]=10747384394, ["x-circle"]=10747383819,
    ["x-octagon"]=10747384037, ["x-square"]=10747384217, ["zoom-in"]=10747384552, ["zoom-out"]=10747384679,
}

-- ==========================================
-- FILE SYSTEM (executor)
-- ==========================================
local FS = {
    write = writefile, read = readfile, isfile = isfile, isfolder = isfolder,
    makefolder = makefolder, list = listfiles, delete = delfile,
}
local hasFS = FS.write ~= nil and FS.read ~= nil and FS.isfile ~= nil

-- ==========================================
-- THEMES (độc quyền)
-- ==========================================
local C = Color3.fromRGB
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)

local function makeTheme(name, o)
    o.Name = name
    o.AccentGradient = ColorSequence.new(o.Accent, o.Accent2)
    o.BgGradient = ColorSequence.new(o.Bg, o.Bg2)
    o.Success = C(52, 211, 153)
    o.Warning = C(251, 191, 36)
    o.Error = C(248, 91, 91)
    return o
end

Library.ThemeData = {
    Aurora = makeTheme("Aurora", {
        Bg = C(9, 13, 24), Bg2 = C(18, 12, 38), Surface = C(21, 27, 45), Surface2 = C(31, 39, 63), Stroke = C(54, 66, 100),
        Text = C(235, 241, 255), SubText = C(142, 156, 190), Accent = C(45, 212, 191), Accent2 = C(129, 140, 248),
    }),
    Ember = makeTheme("Ember", {
        Bg = C(20, 9, 11), Bg2 = C(38, 12, 22), Surface = C(38, 22, 27), Surface2 = C(53, 31, 37), Stroke = C(90, 53, 60),
        Text = C(255, 239, 233), SubText = C(190, 152, 148), Accent = C(251, 146, 60), Accent2 = C(236, 72, 153),
    }),
    Nebula = makeTheme("Nebula", {
        Bg = C(13, 9, 28), Bg2 = C(30, 11, 48), Surface = C(30, 22, 55), Surface2 = C(43, 31, 74), Stroke = C(78, 62, 124),
        Text = C(241, 235, 255), SubText = C(162, 150, 204), Accent = C(167, 139, 250), Accent2 = C(244, 114, 182),
    }),
    Matcha = makeTheme("Matcha", {
        Bg = C(9, 18, 13), Bg2 = C(13, 28, 20), Surface = C(20, 35, 27), Surface2 = C(28, 48, 37), Stroke = C(48, 80, 61),
        Text = C(233, 251, 239), SubText = C(134, 172, 148), Accent = C(132, 204, 22), Accent2 = C(45, 212, 191),
    }),
    Obsidian = makeTheme("Obsidian", {
        Bg = C(11, 11, 11), Bg2 = C(24, 21, 15), Surface = C(26, 26, 26), Surface2 = C(37, 37, 36), Stroke = C(64, 60, 49),
        Text = C(246, 241, 229), SubText = C(152, 146, 130), Accent = C(234, 179, 8), Accent2 = C(249, 115, 22),
    }),
    Void = makeTheme("Void", {
        Bg = C(0, 0, 0), Bg2 = C(5, 11, 16), Surface = C(13, 16, 21), Surface2 = C(21, 26, 33), Stroke = C(40, 49, 60),
        Text = C(231, 245, 251), SubText = C(122, 142, 158), Accent = C(34, 211, 238), Accent2 = C(59, 130, 246),
    }),
    Sakura = makeTheme("Sakura", {
        Bg = C(255, 245, 249), Bg2 = C(249, 231, 243), Surface = C(255, 255, 255), Surface2 = C(252, 235, 244), Stroke = C(238, 198, 217),
        Text = C(62, 30, 50), SubText = C(142, 100, 124), Accent = C(236, 72, 153), Accent2 = C(168, 85, 247),
    }),
    Glacier = makeTheme("Glacier", {
        Bg = C(239, 247, 255), Bg2 = C(224, 237, 253), Surface = C(255, 255, 255), Surface2 = C(231, 241, 255), Stroke = C(184, 207, 237),
        Text = C(20, 36, 66), SubText = C(92, 117, 154), Accent = C(14, 116, 244), Accent2 = C(6, 182, 212),
    }),
}
Library.Themes = { "Aurora", "Ember", "Nebula", "Matcha", "Obsidian", "Void", "Sakura", "Glacier" }

local Theme = table.clone(Library.ThemeData.Aurora)

-- ==========================================
-- CREATOR
-- ==========================================
local FAMILY = Font.fromEnum(Enum.Font.Montserrat).Family
local F_REG = Font.new(FAMILY, Enum.FontWeight.Regular)
local F_MED = Font.new(FAMILY, Enum.FontWeight.Medium)
local F_SEMI = Font.new(FAMILY, Enum.FontWeight.SemiBold)
local F_BOLD = Font.new(FAMILY, Enum.FontWeight.Bold)

local Registry = setmetatable({}, { __mode = "k" })
local Signals = {}
local ThemeCallbacks = {}

local ClassDefaults = {
    Frame = { BorderSizePixel = 0, BackgroundColor3 = WHITE },
    TextButton = { BorderSizePixel = 0, AutoButtonColor = false, Text = "", FontFace = F_MED, TextSize = 13, BackgroundColor3 = WHITE },
    TextLabel = { BorderSizePixel = 0, BackgroundTransparency = 1, FontFace = F_REG, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Text = "" },
    TextBox = { BorderSizePixel = 0, FontFace = F_MED, TextSize = 12, ClearTextOnFocus = false, Text = "", BackgroundColor3 = WHITE },
    ImageLabel = { BorderSizePixel = 0, BackgroundTransparency = 1 },
    ScrollingFrame = { BorderSizePixel = 0, BackgroundTransparency = 1, CanvasSize = UDim2.new() },
}

local function New(class, props, children)
    local inst = Instance.new(class)
    local defaults = ClassDefaults[class]
    if defaults then for k, v in pairs(defaults) do inst[k] = v end end
    local tag, parent
    for k, v in pairs(props or {}) do
        if k == "ThemeTag" then tag = v
        elseif k == "Parent" then parent = v
        else inst[k] = v end
    end
    if tag then
        Registry[inst] = tag
        for prop, key in pairs(tag) do inst[prop] = Theme[key] end
    end
    for _, c in ipairs(children or {}) do c.Parent = inst end
    if parent then inst.Parent = parent end
    return inst
end

local function Corner(r) return New("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function Pad(l, t, r, b)
    return New("UIPadding", {
        PaddingLeft = UDim.new(0, l or 0), PaddingTop = UDim.new(0, t or 0),
        PaddingRight = UDim.new(0, r or 0), PaddingBottom = UDim.new(0, b or 0),
    })
end
local function List(padding, extra)
    local p = { Padding = UDim.new(0, padding or 0), SortOrder = Enum.SortOrder.LayoutOrder }
    for k, v in pairs(extra or {}) do p[k] = v end
    return New("UIListLayout", p)
end
local function Stroke(colorKey, transparency, thickness)
    return New("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = transparency or 0,
        Thickness = thickness or 1, ThemeTag = { Color = colorKey },
    })
end
local function Grad(key, rotation)
    return New("UIGradient", { Rotation = rotation or 0, ThemeTag = { Color = key or "AccentGradient" } })
end
local function Label(props, children)
    local p = { ThemeTag = { TextColor3 = "Text" } }
    for k, v in pairs(props or {}) do p[k] = v end
    return New("TextLabel", p, children)
end

local function AddSignal(signal, fn)
    local c = signal:Connect(fn)
    table.insert(Signals, c)
    return c
end

local function Tween(inst, time, props, style)
    local tw = TweenService:Create(inst, TweenInfo.new(time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function isPointer(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function inside(gui, pos)
    local p, s = gui.AbsolutePosition, gui.AbsoluteSize
    return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
end

local function toHex(c)
    return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local function fromHex(s)
    s = tostring(s):gsub("[#%s]", "")
    if #s == 3 then s = s:sub(1, 1):rep(2) .. s:sub(2, 2):rep(2) .. s:sub(3, 3):rep(2) end
    if not s:match("^%x%x%x%x%x%x$") then return nil end
    return Color3.fromRGB(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16))
end

function Library.Round(n, d)
    d = d or 0
    if d <= 0 then return math.floor(n + 0.5) end
    return tonumber(string.format("%." .. d .. "f", n))
end

function Library:GetIcon(name)
    if name == nil or name == "" then return nil end
    if type(name) == "number" then return "rbxassetid://" .. name end
    name = tostring(name)
    if name:find("rbxassetid://", 1, true) or name:find("rbxasset://", 1, true) then return name end
    name = name:gsub("^lucide%-", "")
    local id = Icons[name]
    if id then return "rbxassetid://" .. id end
    return nil
end

local function cardBase() return 0.06 + Library.Alpha * 0.6 end

-- ==========================================
-- SPRING MOTOR (1 vòng Heartbeat dùng chung)
-- ==========================================
local Motors = {}
local MotorConn = nil

local function MotorStep(dt)
    dt = math.min(dt, 1 / 20)
    local list = {}
    for m in pairs(Motors) do list[#list + 1] = m end
    for _, m in ipairs(list) do
        local steps = math.max(1, math.ceil(dt / (1 / 120)))
        local h = dt / steps
        for _ = 1, steps do
            local acc = -m.w * m.w * (m.x - m.g) - 2 * m.z * m.w * m.v
            m.v = m.v + acc * h
            m.x = m.x + m.v * h
        end
        if math.abs(m.x - m.g) < 1e-3 and math.abs(m.v) < 1e-3 then
            m.x, m.v = m.g, 0
            Motors[m] = nil
        end
        m.apply(m.x)
    end
    if next(Motors) == nil and MotorConn then
        MotorConn:Disconnect()
        MotorConn = nil
    end
end

local function Motor(initial, apply, freq, damping)
    local m = { x = initial, v = 0, g = initial, w = (freq or 6) * 2 * math.pi, z = damping or 1, apply = apply }
    function m.Set(goal, instant)
        m.g = goal
        if instant then
            m.x, m.v = goal, 0
            Motors[m] = nil
            apply(goal)
        else
            Motors[m] = true
            if not MotorConn then MotorConn = RunService.Heartbeat:Connect(MotorStep) end
        end
    end
    apply(initial)
    return m
end

local function SpringMotor(initial, inst, prop, freq, damping)
    local m = Motor(initial, function(v) inst[prop] = v end, freq, damping)
    return m.Set, m
end

local function DragValue(obj, onUpdate, onEnd)
    local dragging, dragInput, scroller = false, nil, nil
    local conns = {}
    table.insert(conns, obj.InputBegan:Connect(function(input)
        if isPointer(input) then
            dragging, dragInput = true, input
            scroller = obj:FindFirstAncestorWhichIsA("ScrollingFrame")
            if scroller then scroller.ScrollingEnabled = false end
            onUpdate(input.Position, true)
        end
    end))
    table.insert(conns, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInput) then
            onUpdate(input.Position, false)
        end
    end))
    table.insert(conns, UserInputService.InputEnded:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
            if scroller then scroller.ScrollingEnabled = true end
            if onEnd then onEnd() end
        end
    end))
    for _, c in ipairs(conns) do table.insert(Signals, c) end
    return function()
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    end
end

-- ==========================================
-- THEME / EFFECT API
-- ==========================================
function Library:UpdateTheme()
    for inst, tag in pairs(Registry) do
        for prop, key in pairs(tag) do
            pcall(function() inst[prop] = Theme[key] end)
        end
    end
    for _, fn in ipairs(ThemeCallbacks) do pcall(fn) end
end

function Library:SetTheme(name, silent)
    local t = Library.ThemeData[name]
    if not t then return false end
    Library.Theme = name
    Theme = table.clone(t)
    if not silent then Library:UpdateTheme() end
    return true
end

function Library:SetAccent(c1, c2)
    Theme.Accent = c1
    Theme.Accent2 = c2 or Theme.Accent2
    Theme.AccentGradient = ColorSequence.new(Theme.Accent, Theme.Accent2)
    Library:UpdateTheme()
end

function Library:SetAlpha(a)
    Library.Alpha = math.clamp(a, 0, 0.7)
    if Library.Window then Library.Window.Body.BackgroundTransparency = Library.Alpha end
    for _, fn in ipairs(ThemeCallbacks) do pcall(fn) end
end

local BlurFx = nil
local function applyBlur()
    local W = Library.Window
    local on = Library.Blur and W ~= nil and not W.Hidden
    if on and not BlurFx then
        BlurFx = Instance.new("BlurEffect")
        BlurFx.Name = "PrismBlur"
        BlurFx.Size = 0
        BlurFx.Parent = Lighting
    end
    if BlurFx then Tween(BlurFx, 0.3, { Size = on and 14 or 0 }) end
end
function Library:SetBlur(on)
    Library.Blur = on == true
    applyBlur()
end
function Library:SetAmbient(on) Library.Ambient = on == true end

function Library.SafeCallback(fn, ...)
    if not fn then return end
    local ok, err = pcall(fn, ...)
    if not ok then
        err = tostring(err)
        local _, i = err:find(":%d+: ")
        Library:Notify({ Title = "Callback error", Content = i and err:sub(i + 1) or err, Duration = 6, Type = "Error" })
    end
end
local SafeCallback = Library.SafeCallback

-- ==========================================
-- TOOLTIP (dock)
-- ==========================================
local Tip = {}
function Tip.Create(parent)
    Tip.Frame = New("Frame", { Visible = false, ZIndex = 80, AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 28), Parent = parent }, {
        Corner(8), Stroke("Stroke", 0.2), Pad(10, 0, 10, 0),
    })
    Registry[Tip.Frame] = { BackgroundColor3 = "Surface2" }
    Tip.Frame.BackgroundColor3 = Theme.Surface2
    Tip.Label = Label({ Text = "", TextSize = 12, FontFace = F_SEMI, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 28), Parent = Tip.Frame })
end
function Tip.Show(btn, text, root)
    if not Tip.Frame or not UserInputService.MouseEnabled then return end
    Tip.Label.Text = text
    local p = btn.AbsolutePosition - root.AbsolutePosition
    Tip.Frame.Position = UDim2.fromOffset(p.X + btn.AbsoluteSize.X + 10, p.Y + btn.AbsoluteSize.Y / 2 - 14)
    Tip.Frame.Visible = true
end
function Tip.Hide() if Tip.Frame then Tip.Frame.Visible = false end end

-- ==========================================
-- ELEMENT BASE
-- ==========================================
local Container = {}
Container.__index = Container

local function parseArgs(a, b)
    if type(a) == "string" then return a, b or {} end
    a = a or {}
    return a.Flag or a.Idx, a
end

function Container:_Order()
    self._order = (self._order or 0) + 1
    return self._order
end

local function NewElement(container, title, desc, reserve, hoverable)
    local E = { Container = container, _listeners = {}, _active = false }
    E.Frame = New("TextButton", {
        Name = "Card", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = container:_Order(), Parent = container.Content,
    }, { Corner(12), New("UISizeConstraint", { MinSize = Vector2.new(0, Library.Compact and 52 or 46) }) })
    E.Scale = New("UIScale", { Parent = E.Frame })
    E.Stroke = New("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1, Parent = E.Frame })
    New("Frame", { Name = "Sheen", Size = UDim2.fromScale(1, 1), Parent = E.Frame }, {
        Corner(12),
        New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.94), NumberSequenceKeypoint.new(1, 1) }) }),
    })
    E.Notch = New("Frame", {
        Size = UDim2.fromOffset(3, 20), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 5, 0.5, 0),
        BackgroundTransparency = 1, Parent = E.Frame, ThemeTag = { BackgroundColor3 = "Accent" },
    }, { Corner(2) })

    E.LabelHolder = New("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, -(reserve or 0), 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = E.Frame,
    }, { List(3), Pad(18, 12, 10, 12) })
    E.TitleLabel = Label({
        Text = tostring(title or ""), TextSize = 13, FontFace = F_SEMI, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = E.LabelHolder,
    })
    desc = desc or ""
    E.DescLabel = Label({
        Text = desc, TextSize = 11, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Visible = desc ~= "", LayoutOrder = 2, Parent = E.LabelHolder, ThemeTag = { TextColor3 = "SubText" },
    })

    local hover = Motor(0, function(t)
        E.Frame.BackgroundColor3 = Theme.Surface:Lerp(Theme.Surface2, t)
        E.Frame.BackgroundTransparency = cardBase()
        E.Stroke.Color = Theme.Stroke:Lerp(Theme.Accent, t * 0.8)
        E.Stroke.Transparency = 0.45 - 0.35 * t
        E.Notch.BackgroundTransparency = 1 - 0.9 * math.max(t, E._active and 1 or 0)
    end, 9)
    local press = Motor(1, function(s) E.Scale.Scale = s end, 12)
    if hoverable then
        AddSignal(E.Frame.MouseEnter, function() hover.Set(1) end)
        AddSignal(E.Frame.MouseLeave, function() hover.Set(0); press.Set(1) end)
        AddSignal(E.Frame.MouseButton1Down, function() press.Set(0.985) end)
        AddSignal(E.Frame.MouseButton1Up, function() press.Set(1) end)
    end
    table.insert(ThemeCallbacks, function() hover.apply(hover.x) end)
    function E:_SetActive(v)
        self._active = v
        hover.apply(hover.x)
    end

    local tab = container.Tab
    local item = { Frame = E.Frame, Name = tostring(title or ""), Hidden = false }
    E._item = item
    if tab then table.insert(tab._all, item) end

    function E:SetTitle(t)
        self.TitleLabel.Text = tostring(t)
        item.Name = tostring(t)
    end
    function E:SetDesc(t)
        t = t or ""
        self.DescLabel.Text = t
        self.DescLabel.Visible = t ~= ""
    end
    function E:SetVisible(v)
        item.Hidden = not v
        if Library.Window then Library.Window:_ApplySearch() end
        if not (tab and tab.Selected) then self.Frame.Visible = v end
    end
    function E:Destroy()
        if self.Idx and Library.Options[self.Idx] == self then Library.Options[self.Idx] = nil end
        if self._onDestroy then self._onDestroy() end
        self.Frame:Destroy()
    end
    function E:OnChanged(fn)
        table.insert(self._listeners, fn)
        return self
    end
    function E:_Fire(...)
        SafeCallback(self.Callback, ...)
        for _, fn in ipairs(self._listeners) do SafeCallback(fn, ...) end
    end
    return E
end

local function register(E, idx)
    if idx then
        E.Idx = idx
        Library.Options[idx] = E
    end
    return E
end

local function chip(parent, w, h)
    return New("Frame", { Size = UDim2.fromOffset(w, h), Parent = parent, ThemeTag = { BackgroundColor3 = "Surface2" } }, { Corner(9), Stroke("Stroke", 0.35) })
end

-- ------------------------------------------
-- Section
-- ------------------------------------------
function Container:AddSection(title)
    local sec = setmetatable({ Window = self.Window, Page = self.Page, Tab = self.Tab, _order = 0 }, Container)
    sec.Frame = New("Frame", {
        Name = "Section", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = self:_Order(), Parent = self.Content,
    }, { List(6) })
    sec.Header = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 0, Parent = sec.Frame })
    New("Frame", {
        Size = UDim2.fromOffset(7, 7), Rotation = 45, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 2), Parent = sec.Header,
    }, { Corner(2), Grad("AccentGradient", 45) })
    sec.HeaderLabel = Label({
        Text = string.upper(tostring(title or "")), TextSize = 11, FontFace = F_BOLD, Position = UDim2.fromOffset(18, 2),
        Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Parent = sec.Header, ThemeTag = { TextColor3 = "SubText" },
    })
    sec.Line = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 2), Size = UDim2.new(1, -120, 0, 1), Parent = sec.Header,
    }, { New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.4) }), ThemeTag = { Color = "AccentGradient" } }) })
    sec.Line.Size = UDim2.new(1, -(30 + #tostring(title or "") * 8), 0, 1)
    sec.Content = sec.Frame
    function sec:SetTitle(t) self.HeaderLabel.Text = string.upper(tostring(t)) end
    function sec:SetVisible(v) self.Frame.Visible = v end
    function sec:Destroy() self.Frame:Destroy() end
    return sec
end

-- ------------------------------------------
-- Paragraph / Label / Divider
-- ------------------------------------------
function Container:AddParagraph(opts)
    opts = opts or {}
    local E = NewElement(self, opts.Title or "", opts.Content or "", 0, false)
    E.Type = "Paragraph"
    E._active = true
    E.Notch.BackgroundTransparency = 0.1
    E.Notch.Size = UDim2.fromOffset(3, 28)
    function E:SetContent(t) self:SetDesc(t) end
    return E
end

function Container:AddLabel(text)
    if type(text) == "table" then text = text.Text or text.Title end
    local f = New("Frame", {
        Name = "Label", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = self:_Order(), Parent = self.Content,
    }, { Pad(6, 2, 6, 2) })
    New("Frame", { Size = UDim2.fromOffset(5, 5), Position = UDim2.fromOffset(0, 7), Parent = f }, { Corner(3), Grad("AccentGradient", 45) })
    local lbl = Label({
        Text = tostring(text or ""), TextSize = 12, TextWrapped = true, Size = UDim2.new(1, -4, 0, 0),
        Position = UDim2.fromOffset(4, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = f, ThemeTag = { TextColor3 = "SubText" },
    })
    local obj = { Instance = f, Type = "Label" }
    function obj:SetText(t) lbl.Text = tostring(t) end
    function obj:SetVisible(v) f.Visible = v end
    function obj:Destroy() f:Destroy() end
    return obj
end

function Container:AddDivider()
    local f = New("Frame", { Name = "Divider", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 12), LayoutOrder = self:_Order(), Parent = self.Content })
    New("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0.5, 0), Parent = f }, {
        New("UIGradient", {
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1) }),
            ThemeTag = { Color = "AccentGradient" },
        }),
    })
    local obj = { Instance = f, Type = "Divider" }
    function obj:SetVisible(v) f.Visible = v end
    function obj:Destroy() f:Destroy() end
    return obj
end

-- ------------------------------------------
-- Button  (Style = "Primary" để tô gradient)
-- ------------------------------------------
function Container:AddButton(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Button", opts.Description, 56, true)
    E.Type, E.Callback = "Button", opts.Callback
    local primary = opts.Style == "Primary"
    local orb = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(30, 30), Parent = E.Frame,
        ThemeTag = { BackgroundColor3 = "Surface2" },
    }, { Corner(15), Stroke("Stroke", primary and 1 or 0.4) })
    local fillO = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = primary and 0 or 1, Parent = orb }, { Corner(15), Grad("AccentGradient", 45) })
    local arrow = New("ImageLabel", {
        Image = Library:GetIcon("chevron-right") or "", Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Parent = orb,
    })
    local flash = Motor(0, function(t)
        fillO.BackgroundTransparency = primary and 0 or (1 - t)
        arrow.ImageColor3 = Theme.SubText:Lerp(WHITE, math.max(t, primary and 1 or 0))
    end, 10)
    table.insert(ThemeCallbacks, function() flash.apply(flash.x) end)
    AddSignal(E.Frame.MouseEnter, function() flash.Set(1) end)
    AddSignal(E.Frame.MouseLeave, function() flash.Set(0) end)
    AddSignal(E.Frame.MouseButton1Click, function()
        task.delay(0.18, function() if E.Frame.Parent then E:_SetActive(false) end end)
        E:_SetActive(true)
        E:_Fire()
    end)
    function E:Fire() self:_Fire() end
    return register(E, idx)
end

-- ------------------------------------------
-- Toggle
-- ------------------------------------------
function Container:AddToggle(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Toggle", opts.Description, 76, true)
    E.Type, E.Callback, E.Value = "Toggle", opts.Callback, opts.Default == true

    local track = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(48, 26), Parent = E.Frame,
    }, { Corner(13) })
    local tStroke = New("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1.2, Parent = track })
    local fillF = New("Frame", { Size = UDim2.fromScale(1, 1), Parent = track }, { Corner(13), Grad("AccentGradient", 0) })
    local knob = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(20, 20), Parent = track }, { Corner(10) })
    local pressW = 0
    local m
    local function apply(t)
        local c = math.clamp(t, 0, 1)
        track.BackgroundColor3 = Theme.Surface2
        tStroke.Color = Theme.Stroke:Lerp(Theme.Accent, c)
        fillF.BackgroundTransparency = 1 - c
        local w = 20 + pressW
        knob.Size = UDim2.fromOffset(w, 20)
        knob.Position = UDim2.new(0, 3 + (48 - 6 - w) * t, 0.5, 0)
    end
    m = Motor(E.Value and 1 or 0, apply, 7, 0.62)
    local pm = Motor(0, function(v) pressW = v; apply(m.x) end, 14)
    table.insert(ThemeCallbacks, function() apply(m.x) end)
    E:_SetActive(E.Value)

    function E:SetValue(v, silent)
        v = v == true
        local changed = v ~= self.Value
        self.Value = v
        m.Set(v and 1 or 0)
        self:_SetActive(v)
        if changed and not silent then self:_Fire(v) end
    end
    AddSignal(E.Frame.MouseButton1Down, function() pm.Set(5) end)
    AddSignal(E.Frame.MouseButton1Up, function() pm.Set(0) end)
    AddSignal(E.Frame.MouseLeave, function() pm.Set(0) end)
    AddSignal(E.Frame.MouseButton1Click, function() E:SetValue(not E.Value) end)
    return register(E, idx)
end

-- ------------------------------------------
-- Slider
-- ------------------------------------------
function Container:AddSlider(a, b)
    local idx, opts = parseArgs(a, b)
    local min, max = opts.Min or 0, opts.Max or 100
    local rounding = opts.Rounding or 0
    local inc = opts.Increment
    local suffix = opts.Suffix or ""
    local E = NewElement(self, opts.Title or "Slider", opts.Description, Library.Compact and 232 or 244, true)
    E.Type, E.Callback, E.Min, E.Max, E.Rounding = "Slider", opts.Callback, min, max, rounding

    local function fix(v)
        v = math.clamp(v, min, max)
        if inc and inc > 0 then v = min + math.floor((v - min) / inc + 0.5) * inc end
        return Library.Round(math.clamp(v, min, max), rounding)
    end
    E.Value = fix(opts.Default or min)

    local right = New("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(Library.Compact and 214 or 226, 30), Parent = E.Frame,
    })
    local valBox = New("TextBox", {
        Size = UDim2.fromOffset(58, 28), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
        TextSize = 12, FontFace = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center, Parent = right,
        ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Accent" },
    }, { Corner(9), Stroke("Stroke", 0.35) })
    local hitW = (Library.Compact and 214 or 226) - 68
    local hit = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(hitW, 30), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Parent = right })
    local rail = New("Frame", {
        Size = UDim2.new(1, -14, 0, 8), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = hit,
        ThemeTag = { BackgroundColor3 = "Surface2" },
    }, { Corner(4), Stroke("Stroke", 0.4) })
    local fill = New("Frame", { Size = UDim2.fromScale(0, 1), Parent = rail }, { Corner(4), Grad("AccentGradient", 0) })
    local knob = New("Frame", { Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5), Parent = rail }, { Corner(9) })
    local knobRing = New("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 3, Parent = knob })

    local function frac(v) if max == min then return 0 end return (v - min) / (max - min) end
    local grow = 0
    local setFrac
    local function paint(f)
        fill.Size = UDim2.fromScale(f, 1)
        knob.Position = UDim2.fromScale(f, 0.5)
    end
    local fm = Motor(frac(E.Value), paint, 14)
    setFrac = fm.Set
    local gm = Motor(0, function(g)
        grow = g
        knob.Size = UDim2.fromOffset(18 + 6 * g, 18 + 6 * g)
        knobRing.Transparency = 0.5 - 0.5 * g
        knobRing.Color = Theme.Accent
    end, 12)
    table.insert(ThemeCallbacks, function() gm.apply(gm.x) end)
    knob.BackgroundColor3 = WHITE
    valBox.Text = tostring(E.Value) .. suffix

    function E:SetValue(v, silent)
        v = tonumber(v)
        if not v then return end
        v = fix(v)
        local changed = v ~= self.Value
        self.Value = v
        valBox.Text = tostring(v) .. suffix
        setFrac(frac(v))
        if changed and not silent then self:_Fire(v) end
    end

    local cleanup = DragValue(hit, function(pos, first)
        if first then gm.Set(1) end
        local f = math.clamp((pos.X - rail.AbsolutePosition.X) / math.max(rail.AbsoluteSize.X, 1), 0, 1)
        E:SetValue(min + (max - min) * f)
    end, function() gm.Set(0) end)
    E._onDestroy = cleanup
    AddSignal(valBox.Focused, function() valBox.Text = tostring(E.Value) end)
    AddSignal(valBox.FocusLost, function()
        local n = tonumber(valBox.Text)
        if n then E:SetValue(n) end
        valBox.Text = tostring(E.Value) .. suffix
    end)
    return register(E, idx)
end

-- ------------------------------------------
-- Input
-- ------------------------------------------
function Container:AddInput(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Input", opts.Description, 186, true)
    E.Type, E.Callback, E.Value = "Input", opts.Callback, tostring(opts.Default or "")
    E.Numeric, E.Finished = opts.Numeric == true, opts.Finished == true

    local field = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(166, 32), Parent = E.Frame,
        ThemeTag = { BackgroundColor3 = "Surface2" },
    }, { Corner(10) })
    local fStroke = Stroke("Stroke", 0.3)
    fStroke.Parent = field
    local tb = New("TextBox", {
        Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, Text = E.Value, PlaceholderText = opts.Placeholder or "",
        ClipsDescendants = true, Parent = field, ThemeTag = { TextColor3 = "Text", PlaceholderColor3 = "SubText" },
    })
    local focus = Motor(0, function(t)
        fStroke.Color = Theme.Stroke:Lerp(Theme.Accent, t)
        fStroke.Transparency = 0.3 - 0.3 * t
        fStroke.Thickness = 1 + t
    end, 10)
    table.insert(ThemeCallbacks, function() focus.apply(focus.x) end)

    local setting = false
    function E:SetValue(v, silent)
        v = tostring(v or "")
        setting = true
        tb.Text = v
        setting = false
        self.Value = v
        if not silent then self:_Fire(v) end
    end
    AddSignal(tb:GetPropertyChangedSignal("Text"), function()
        if setting then return end
        if E.Numeric then
            local cleaned = tb.Text:gsub("[^%d%.%-]", "")
            if cleaned ~= tb.Text then
                setting = true
                tb.Text = cleaned
                setting = false
            end
        end
        E.Value = tb.Text
        if not E.Finished then E:_Fire(E.Value) end
    end)
    AddSignal(tb.Focused, function() focus.Set(1) end)
    AddSignal(tb.FocusLost, function(enter)
        focus.Set(0)
        if E.Finished and enter then E:_Fire(E.Value) end
    end)
    return register(E, idx)
end

-- ------------------------------------------
-- Dropdown (đơn / đa chọn / tìm kiếm)
-- ------------------------------------------
function Container:AddDropdown(a, b)
    local idx, opts = parseArgs(a, b)
    local multi = opts.Multi == true
    local values = {}
    for _, v in ipairs(opts.Values or {}) do table.insert(values, tostring(v)) end

    local E = NewElement(self, opts.Title or "Dropdown", opts.Description, 192, true)
    E.Type, E.Callback, E.Multi, E.Values, E.AllowNull = "Dropdown", opts.Callback, multi, values, opts.AllowNull == true
    E.Value = multi and {} or nil

    local d = opts.Default
    if multi then
        if type(d) == "table" then
            for k, v in pairs(d) do
                if type(k) == "number" then
                    local name = type(v) == "number" and values[v] or v
                    if name then E.Value[tostring(name)] = true end
                elseif v then
                    E.Value[k] = true
                end
            end
        end
    else
        if type(d) == "number" then E.Value = values[d]
        elseif type(d) == "string" then E.Value = d end
    end

    local box = chip(E.Frame, 170, 32)
    box.AnchorPoint = Vector2.new(1, 0.5)
    box.Position = UDim2.new(1, -12, 0.5, 0)
    local shown = Label({
        Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(12, 0), TextSize = 12, FontFace = F_MED,
        TextTruncate = Enum.TextTruncate.AtEnd, Parent = box,
    })
    local chev = New("ImageLabel", {
        Image = Library:GetIcon("chevron-down") or "", Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(1, -16, 0.5, 0), Parent = box, ThemeTag = { ImageColor3 = "Accent" },
    })

    local W = Library.Window
    local hasSearch = opts.Search == true or (opts.Search ~= false and #values > 8)
    local searchH = hasSearch and 36 or 0
    local holder = New("Frame", {
        Name = "DropPanel", Visible = false, ZIndex = 30, ClipsDescendants = true, Size = UDim2.fromOffset(180, 0), Parent = W.Body,
        ThemeTag = { BackgroundColor3 = "Surface" },
    }, { Corner(14), Stroke("Accent", 0.55, 1.2), Pad(6, 6, 6, 6) })
    local search
    if hasSearch then
        search = New("TextBox", {
            Size = UDim2.new(1, 0, 0, 30), PlaceholderText = Library.Strings.Search, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
            Parent = holder, ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Text", PlaceholderColor3 = "SubText" },
        }, { Corner(9), Pad(10, 0, 10, 0) })
    end
    local list = New("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -searchH), Position = UDim2.fromOffset(0, searchH), ScrollBarThickness = 2,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = holder, ThemeTag = { ScrollBarImageColor3 = "Accent" },
    }, { List(3) })

    local buttons = {}
    local isOpen = false
    local token = 0

    local function isSel(v)
        if multi then return E.Value[v] == true end
        return E.Value == v
    end
    local function refreshDisplay()
        if multi then
            local out = {}
            for _, v in ipairs(values) do if E.Value[v] then table.insert(out, v) end end
            shown.Text = #out > 0 and table.concat(out, ", ") or "—"
        else
            shown.Text = E.Value or "—"
        end
    end
    local function paintAll() for v, o in pairs(buttons) do o.setSel(isSel(v)) end end
    local function visibleCount()
        local n = 0
        for _, o in pairs(buttons) do if o.Btn.Visible then n = n + 1 end end
        return n
    end
    local function holderHeight() return math.max(math.min(visibleCount(), 6) * 37 + 12 + searchH, 52) end

    local function closeList()
        if not isOpen then return end
        isOpen = false
        token = token + 1
        local my = token
        Tween(chev, 0.25, { Rotation = 0 })
        Tween(holder, 0.18, { Size = UDim2.fromOffset(holder.Size.X.Offset, 0) })
        task.delay(0.2, function() if my == token then holder.Visible = false end end)
    end
    local function openList()
        W:CloseOverlays(E)
        isOpen = true
        token = token + 1
        if search then search.Text = "" end
        for _, o in pairs(buttons) do o.Btn.Visible = true end
        local bp = box.AbsolutePosition - W.Body.AbsolutePosition
        local w = math.max(box.AbsoluteSize.X + 10, 190)
        local h = holderHeight()
        local y = bp.Y + box.AbsoluteSize.Y + 6
        if y + h > W.Body.AbsoluteSize.Y - 8 then y = bp.Y - h - 6 end
        y = math.max(y, 8)
        local x = math.clamp(bp.X + box.AbsoluteSize.X - w, 8, math.max(8, W.Body.AbsoluteSize.X - w - 8))
        holder.Position = UDim2.fromOffset(x, y)
        holder.Size = UDim2.fromOffset(w, 0)
        holder.Visible = true
        Tween(holder, 0.25, { Size = UDim2.fromOffset(w, h) })
        Tween(chev, 0.25, { Rotation = 180 })
    end
    W._closers[E] = closeList

    local function choose(v)
        if multi then
            if E.Value[v] then E.Value[v] = nil else E.Value[v] = true end
        else
            if E.Value == v then
                if not E.AllowNull then closeList() return end
                E.Value = nil
            else
                E.Value = v
            end
        end
        paintAll()
        refreshDisplay()
        E:_Fire(E.Value)
        if not multi then closeList() end
    end

    local function build()
        for _, o in pairs(buttons) do o.Btn:Destroy() end
        buttons = {}
        for i, v in ipairs(values) do
            local btn = New("TextButton", { Size = UDim2.new(1, -4, 0, 34), BackgroundTransparency = 1, LayoutOrder = i, Parent = list, ThemeTag = { BackgroundColor3 = "Accent" } }, { Corner(9) })
            local lbl = Label({
                Text = v, TextSize = 12, FontFace = F_MED, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -44, 1, 0),
                TextTruncate = Enum.TextTruncate.AtEnd, Parent = btn,
            })
            local mark = New("Frame", {
                Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Parent = btn,
                ThemeTag = { BackgroundColor3 = "Surface2" },
            }, { Corner(multi and 5 or 9), Stroke("Stroke", 0.2) })
            local markFill = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = mark }, { Corner(multi and 5 or 9), Grad("AccentGradient", 45) })
            local tick = New("ImageLabel", {
                Image = Library:GetIcon("check") or "", Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = WHITE, ImageTransparency = 1, Parent = mark,
            })
            local sel, hov = false, 0
            local sm = Motor(0, function(t)
                markFill.BackgroundTransparency = 1 - t
                tick.ImageTransparency = 1 - t
                btn.BackgroundTransparency = 1 - (0.12 * t + 0.07 * hov)
                lbl.TextColor3 = Theme.Text:Lerp(Theme.Accent, t * 0.8)
            end, 10)
            local o = { Btn = btn }
            function o.setSel(s) sel = s; sm.Set(s and 1 or 0) end
            AddSignal(btn.MouseEnter, function() hov = 1; sm.apply(sm.x) end)
            AddSignal(btn.MouseLeave, function() hov = 0; sm.apply(sm.x) end)
            AddSignal(btn.MouseButton1Click, function() choose(v) end)
            buttons[v] = o
            sm.Set(isSel(v) and 1 or 0, true)
        end
        refreshDisplay()
    end
    build()

    if search then
        AddSignal(search:GetPropertyChangedSignal("Text"), function()
            local q = search.Text:lower()
            for v, o in pairs(buttons) do o.Btn.Visible = q == "" or v:lower():find(q, 1, true) ~= nil end
            if isOpen then Tween(holder, 0.15, { Size = UDim2.fromOffset(holder.Size.X.Offset, holderHeight()) }) end
        end)
    end
    AddSignal(E.Frame.MouseButton1Click, function()
        if isOpen then closeList() else openList() end
    end)
    AddSignal(UserInputService.InputBegan, function(input)
        if isOpen and isPointer(input) then
            local p = input.Position
            if not inside(holder, p) and not inside(E.Frame, p) then closeList() end
        end
    end)
    AddSignal(self.Page:GetPropertyChangedSignal("CanvasPosition"), closeList)

    function E:GetActiveValues()
        if multi then
            local out = {}
            for _, v in ipairs(values) do if self.Value[v] then table.insert(out, v) end end
            return out
        end
        return self.Value and { self.Value } or {}
    end
    function E:SetValue(v, silent)
        if multi then
            local map = {}
            if type(v) == "table" then
                for k, val in pairs(v) do
                    if type(k) == "number" then map[tostring(val)] = true elseif val then map[k] = true end
                end
            end
            local clean = {}
            for name in pairs(map) do if table.find(values, name) then clean[name] = true end end
            self.Value = clean
        else
            if v ~= nil and not table.find(values, v) then return end
            self.Value = v
        end
        paintAll()
        refreshDisplay()
        if not silent then self:_Fire(self.Value) end
    end
    function E:SetValues(newValues)
        values = {}
        for _, v in ipairs(newValues or {}) do table.insert(values, tostring(v)) end
        self.Values = values
        if multi then
            for name in pairs(self.Value) do if not table.find(values, name) then self.Value[name] = nil end end
        elseif self.Value and not table.find(values, self.Value) then
            self.Value = nil
        end
        build()
        if isOpen then Tween(holder, 0.15, { Size = UDim2.fromOffset(holder.Size.X.Offset, holderHeight()) }) end
    end
    E._onDestroy = function()
        W._closers[E] = nil
        holder:Destroy()
    end
    return register(E, idx)
end
Container.AddMultiDropdown = function(self, a, b)
    local idx, opts = parseArgs(a, b)
    opts.Multi = true
    if idx then return self:AddDropdown(idx, opts) end
    return self:AddDropdown(opts)
end

-- ------------------------------------------
-- Keybind (keycap 3D)
-- ------------------------------------------
local KeyModes = { "Toggle", "Hold", "Always" }

local function inputKeyName(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then return input.KeyCode.Name end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then return "MouseRight" end
    if input.UserInputType == Enum.UserInputType.MouseButton3 then return "MouseMiddle" end
    return nil
end

function Container:AddKeybind(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Keybind", opts.Description, 214, true)
    local def = opts.Default
    if typeof(def) == "EnumItem" then def = def.Name end
    E.Type, E.Callback, E.ChangedCallback = "Keybind", opts.Callback, opts.ChangedCallback
    E.Value, E.Mode, E.Toggled = def or "None", opts.Mode or "Toggle", false
    E._clicks = {}

    local right = New("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.new(0, 0, 0, 32), AutomaticSize = Enum.AutomaticSize.X, Parent = E.Frame,
    }, { List(8, { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Right }) })
    local modeBtn = New("TextButton", {
        Size = UDim2.new(0, 0, 0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 0.8, TextSize = 10,
        FontFace = F_BOLD, LayoutOrder = 1, Visible = opts.ModeSelector ~= false, Parent = right,
        ThemeTag = { TextColor3 = "Accent", BackgroundColor3 = "Accent" },
    }, { Corner(11), Pad(10, 0, 10, 0) })
    local cap = New("TextButton", {
        Size = UDim2.new(0, 0, 0, 32), AutomaticSize = Enum.AutomaticSize.X, TextSize = 12, FontFace = F_BOLD, LayoutOrder = 2, Parent = right,
        ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Text" },
    }, { Corner(9), Stroke("Stroke", 0.2), Pad(14, 0, 14, 3), New("UISizeConstraint", { MinSize = Vector2.new(56, 0) }) })
    local lip = New("Frame", { Size = UDim2.new(1, 0, 0, 3), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Parent = cap, ThemeTag = { BackgroundColor3 = "Stroke" } }, { Corner(2) })

    local listening = false
    local glow = Motor(0, function(t)
        lip.BackgroundColor3 = Theme.Stroke:Lerp(Theme.Accent, t)
        cap.TextColor3 = Theme.Text:Lerp(Theme.Accent, t)
    end, 10)
    table.insert(ThemeCallbacks, function() glow.apply(glow.x) end)
    local function render()
        modeBtn.Text = string.upper(E.Mode)
        cap.Text = listening and "..." or E.Value
        glow.Set(listening and 1 or 0)
    end
    render()

    function E:GetState()
        if self.Mode == "Always" then return true end
        return self.Toggled
    end
    function E:OnClick(fn)
        table.insert(self._clicks, fn)
        return self
    end
    function E:SetValue(key, mode, silent)
        if typeof(key) == "EnumItem" then key = key.Name end
        self.Value = key or "None"
        if mode then self.Mode = mode end
        render()
        if not silent then
            SafeCallback(self.ChangedCallback, self.Value)
            for _, fn in ipairs(self._listeners) do SafeCallback(fn, self.Value) end
        end
    end
    local function press(state)
        SafeCallback(E.Callback, state)
        for _, fn in ipairs(E._clicks) do SafeCallback(fn, state) end
    end

    AddSignal(cap.MouseButton1Click, function()
        if listening then return end
        listening = true
        Library.Window._listening = true
        render()
    end)
    AddSignal(modeBtn.MouseButton1Click, function()
        local i = table.find(KeyModes, E.Mode) or 1
        E.Mode = KeyModes[(i % #KeyModes) + 1]
        E.Toggled = false
        render()
        SafeCallback(E.ChangedCallback, E.Value)
    end)
    AddSignal(UserInputService.InputBegan, function(input, gp)
        if listening then
            local name = inputKeyName(input)
            if name then
                listening = false
                task.defer(function() if Library.Window then Library.Window._listening = false end end)
                if name == "Escape" then render()
                elseif name == "Backspace" then E:SetValue("None")
                else E:SetValue(name) end
            end
            return
        end
        if gp or E.Value == "None" then return end
        if inputKeyName(input) == E.Value then
            if E.Mode == "Toggle" then
                E.Toggled = not E.Toggled
                press(E.Toggled)
            elseif E.Mode == "Hold" then
                E.Toggled = true
                press(true)
            else
                press(true)
            end
        end
    end)
    AddSignal(UserInputService.InputEnded, function(input)
        if E.Mode == "Hold" and E.Toggled and inputKeyName(input) == E.Value then
            E.Toggled = false
            press(false)
        end
    end)
    return register(E, idx)
end

-- ------------------------------------------
-- Dialog (modal dùng chung)
-- ------------------------------------------
function Library:_CreateDialog(title, width)
    local W = Library.Window
    assert(W, "Cần CreateWindow trước")
    local d = { Count = 0, _btns = {} }
    d.Tint = New("TextButton", { Name = "DialogTint", Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 1, ZIndex = 60, Parent = W.Body })
    local setTint = SpringMotor(1, d.Tint, "BackgroundTransparency", 8)
    local scale = New("UIScale", { Scale = 0.9 })
    local sm = Motor(0.9, function(s) scale.Scale = s end, 8, 0.7)
    d.Panel = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, math.min(width or 320, W.Size.X - 24), 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, ClipsDescendants = true, Parent = d.Tint, ThemeTag = { BackgroundColor3 = "Surface" },
    }, { Corner(18), Stroke("Stroke", 0.2), List(0), scale })
    New("Frame", { Size = UDim2.new(1, 0, 0, 3), BackgroundTransparency = 1, LayoutOrder = 0, Parent = d.Panel }, {
        New("Frame", { Size = UDim2.new(1, -48, 1, 0), Position = UDim2.fromOffset(24, 0) }, { Corner(2), Grad("AccentGradient", 0) }),
    })
    d.Body = New("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = d.Panel,
    }, { List(10), Pad(22, 20, 22, 18) })
    d.TitleLabel = Label({
        Text = tostring(title or ""), TextSize = 17, FontFace = F_BOLD, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = d.Body,
    })
    d.Row = New("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 3, Parent = d.Body,
    }, { List(8, { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right }) })

    function d:Button(text, callback, primary)
        self.Count = self.Count + 1
        local btn = New("TextButton", {
            Text = tostring(text), TextSize = 13, FontFace = F_SEMI, TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = self.Count,
            Size = UDim2.new(0.5, -4, 1, 0), Parent = self.Row, ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Text" },
        }, { Corner(11), Stroke("Stroke", 0.3) })
        local fill = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = primary and 0 or 1, Parent = btn }, { Corner(11), Grad("AccentGradient", 20) })
        New("TextLabel", {
            Text = tostring(text), TextSize = 13, FontFace = F_SEMI, TextColor3 = WHITE, Size = UDim2.fromScale(1, 1),
            TextXAlignment = Enum.TextXAlignment.Center, Visible = primary == true, ZIndex = 2, Parent = btn,
        })
        if primary then btn.TextTransparency = 1 end
        local hm = Motor(0, function(t)
            if not primary then fill.BackgroundTransparency = 1 - 0.18 * t else fill.BackgroundTransparency = 0.12 * t end
        end, 12)
        AddSignal(btn.MouseEnter, function() hm.Set(1) end)
        AddSignal(btn.MouseLeave, function() hm.Set(0) end)
        AddSignal(btn.MouseButton1Click, function() if callback then callback() end end)
        table.insert(self._btns, btn)
        for _, b in ipairs(self._btns) do
            b.Size = UDim2.new(1 / self.Count, -(8 * (self.Count - 1)) / self.Count, 1, 0)
        end
        return btn
    end
    function d:Open()
        Library.DialogOpen = true
        setTint(0.45)
        sm.Set(1)
    end
    function d:Close()
        if self._closed then return end
        self._closed = true
        Library.DialogOpen = false
        setTint(1)
        sm.Set(0.9)
        task.delay(0.25, function() if self.Tint then self.Tint:Destroy() end end)
    end
    return d
end

-- ------------------------------------------
-- Colorpicker (popup + preset + độ trong suốt)
-- ------------------------------------------
local Presets = {
    C(255, 255, 255), C(248, 91, 91), C(251, 146, 60), C(251, 191, 36), C(52, 211, 153), C(45, 212, 191),
    C(59, 130, 246), C(129, 140, 248), C(167, 139, 250), C(244, 114, 182), C(15, 23, 42), C(148, 163, 184),
}

function Container:AddColorpicker(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Colorpicker", opts.Description, 74, true)
    E.Type, E.Callback = "Colorpicker", opts.Callback
    E.Value = opts.Default or C(45, 212, 191)
    E.HasTransparency = opts.Transparency ~= nil
    E.Transparency = opts.Transparency or 0

    local ring = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(34, 34), Parent = E.Frame,
        ThemeTag = { BackgroundColor3 = "Surface2" },
    }, { Corner(17), Stroke("Stroke", 0.2) })
    local swatch = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(24, 24),
        BackgroundColor3 = E.Value, BackgroundTransparency = E.Transparency, Parent = ring,
    }, { Corner(12) })

    function E:SetValueRGB(c, t, silent)
        self.Value = c
        if t ~= nil then self.Transparency = t end
        swatch.BackgroundColor3 = c
        swatch.BackgroundTransparency = self.Transparency
        if not silent then self:_Fire(c, self.Transparency) end
    end
    function E:SetValue(v, t, silent)
        if typeof(v) == "table" then v = Color3.fromHSV(v[1] or 0, v[2] or 0, v[3] or 1) end
        if typeof(v) == "Color3" then self:SetValueRGB(v, t, silent) end
    end

    local function openPicker()
        if Library.DialogOpen then return end
        local d = Library:_CreateDialog(opts.Title or "Colorpicker", 340)
        local startColor, startTrans = E.Value, E.Transparency
        local h, s, v = E.Value:ToHSV()
        local trans = E.Transparency
        local cleanups = {}
        local yHue = 160
        local yTrans = 192
        local yPre = E.HasTransparency and 224 or 192
        local yIn = yPre + 34
        local holder = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, yIn + 42), LayoutOrder = 2, Parent = d.Body })

        local map = New("Frame", { Size = UDim2.new(1, 0, 0, 148), Parent = holder }, { Corner(10) })
        New("Frame", { Size = UDim2.fromScale(1, 1), Parent = map }, {
            Corner(10), New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }) }),
        })
        New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, Parent = map }, {
            Corner(10), New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }) }),
        })
        local mapKnob = New("Frame", { Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Parent = map }, {
            Corner(8), New("UIStroke", { Color = WHITE, Thickness = 2.5 }),
        })
        local hueBar = New("Frame", { Position = UDim2.fromOffset(0, yHue), Size = UDim2.new(1, 0, 0, 16), Parent = holder }, {
            Corner(8),
            New("UIGradient", { Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, C(255, 0, 0)), ColorSequenceKeypoint.new(1 / 6, C(255, 255, 0)),
                ColorSequenceKeypoint.new(2 / 6, C(0, 255, 0)), ColorSequenceKeypoint.new(3 / 6, C(0, 255, 255)),
                ColorSequenceKeypoint.new(4 / 6, C(0, 0, 255)), ColorSequenceKeypoint.new(5 / 6, C(255, 0, 255)),
                ColorSequenceKeypoint.new(1, C(255, 0, 0)),
            }) }),
        })
        local hueKnob = New("Frame", { Size = UDim2.fromOffset(8, 24), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, Parent = hueBar }, {
            Corner(4), New("UIStroke", { Color = BLACK, Thickness = 1, Transparency = 0.5 }),
        })
        local transBar, transKnob
        if E.HasTransparency then
            transBar = New("Frame", { Position = UDim2.fromOffset(0, yTrans), Size = UDim2.new(1, 0, 0, 16), Parent = holder }, {
                Corner(8), New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.92) }) }),
            })
            transKnob = New("Frame", { Size = UDim2.fromOffset(8, 24), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, Parent = transBar }, {
                Corner(4), New("UIStroke", { Color = BLACK, Thickness = 1, Transparency = 0.5 }),
            })
        end

        local function mkInput(x, w, text)
            Label({ Text = text, TextSize = 10, FontFace = F_BOLD, Position = UDim2.fromOffset(x, yIn), Size = UDim2.fromOffset(w, 12), Parent = holder, ThemeTag = { TextColor3 = "SubText" } })
            return New("TextBox", {
                Position = UDim2.fromOffset(x, yIn + 14), Size = UDim2.fromOffset(w, 28), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
                Parent = holder, ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Text" },
            }, { Corner(9), Stroke("Stroke", 0.3) })
        end
        local hexBox = mkInput(0, 90, "HEX")
        local rBox = mkInput(96, 62, "R")
        local gBox = mkInput(162, 62, "G")
        local bBox = mkInput(228, 62, "B")

        local function render()
            local c = Color3.fromHSV(h, s, v)
            map.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            mapKnob.Position = UDim2.new(s, 0, 1 - v, 0)
            hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
            if transBar then
                transBar.BackgroundColor3 = c
                transKnob.Position = UDim2.new(trans, 0, 0.5, 0)
            end
            hexBox.Text = toHex(c)
            rBox.Text = tostring(math.floor(c.R * 255 + 0.5))
            gBox.Text = tostring(math.floor(c.G * 255 + 0.5))
            bBox.Text = tostring(math.floor(c.B * 255 + 0.5))
            E:SetValueRGB(c, E.HasTransparency and trans or nil)
        end

        -- preset
        local pre = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, yPre), Size = UDim2.new(1, 0, 0, 24), Parent = holder }, {
            List(5, { FillDirection = Enum.FillDirection.Horizontal }),
        })
        for i, pc in ipairs(Presets) do
            local dot = New("TextButton", { Size = UDim2.fromOffset(19, 19), BackgroundColor3 = pc, LayoutOrder = i, Parent = pre }, { Corner(10), Stroke("Stroke", 0.2) })
            AddSignal(dot.MouseButton1Click, function()
                h, s, v = pc:ToHSV()
                render()
            end)
        end

        table.insert(cleanups, DragValue(map, function(p)
            s = math.clamp((p.X - map.AbsolutePosition.X) / math.max(map.AbsoluteSize.X, 1), 0, 1)
            v = 1 - math.clamp((p.Y - map.AbsolutePosition.Y) / math.max(map.AbsoluteSize.Y, 1), 0, 1)
            render()
        end))
        table.insert(cleanups, DragValue(hueBar, function(p)
            h = math.clamp((p.X - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 1)
            render()
        end))
        if transBar then
            table.insert(cleanups, DragValue(transBar, function(p)
                trans = math.clamp((p.X - transBar.AbsolutePosition.X) / math.max(transBar.AbsoluteSize.X, 1), 0, 1)
                render()
            end))
        end
        hexBox.FocusLost:Connect(function()
            local c = fromHex(hexBox.Text)
            if c then h, s, v = c:ToHSV() end
            render()
        end)
        local function rgbChanged()
            local r, g, b2 = tonumber(rBox.Text), tonumber(gBox.Text), tonumber(bBox.Text)
            if r and g and b2 then
                h, s, v = C(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b2, 0, 255)):ToHSV()
            end
            render()
        end
        rBox.FocusLost:Connect(rgbChanged)
        gBox.FocusLost:Connect(rgbChanged)
        bBox.FocusLost:Connect(rgbChanged)

        local function finish()
            for _, fn in ipairs(cleanups) do fn() end
            d:Close()
        end
        d:Button(Library.Strings.Cancel, function()
            E:SetValueRGB(startColor, startTrans)
            finish()
        end)
        d:Button(Library.Strings.Done, finish, true)
        render()
        d:Open()
    end
    AddSignal(E.Frame.MouseButton1Click, openPicker)
    return register(E, idx)
end
Container.AddColorPicker = Container.AddColorpicker
Container.AddTextbox = Container.AddInput

-- ------------------------------------------
-- ProgressBar
-- ------------------------------------------
function Container:AddProgressBar(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Progress", opts.Description, 226, false)
    E.Type, E.Value = "ProgressBar", math.clamp(opts.Default or 0, 0, 100)
    local pct = Label({
        Text = "", TextSize = 12, FontFace = F_BOLD, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(44, 20), Parent = E.Frame, ThemeTag = { TextColor3 = "Accent" },
    })
    local rail = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -62, 0.5, 0), Size = UDim2.fromOffset(140, 10), Parent = E.Frame,
        ThemeTag = { BackgroundColor3 = "Surface2" },
    }, { Corner(5), Stroke("Stroke", 0.4) })
    local fill = New("Frame", { Size = UDim2.fromScale(0, 1), Parent = rail }, { Corner(5), Grad("AccentGradient", 0) })
    local setP = Motor(E.Value, function(p)
        fill.Size = UDim2.fromScale(math.clamp(p / 100, 0, 1), 1)
        pct.Text = math.floor(p + 0.5) .. "%"
    end, 6).Set
    function E:SetValue(v)
        self.Value = math.clamp(tonumber(v) or 0, 0, 100)
        setP(self.Value)
    end
    return register(E, idx)
end

-- ==========================================
-- NOTIFY
-- ==========================================
function Library:Notify(cfg)
    local holder = Library.NotifHolder
    if not holder or Library.Unloaded then return end
    cfg = cfg or {}
    local kind = cfg.Type or "Info"
    local colorKey = ({ Info = "Accent", Success = "Success", Warning = "Warning", Error = "Error" })[kind] or "Accent"
    local iconName = ({ Info = "info", Success = "check", Warning = "alert-triangle", Error = "x" })[kind] or "info"

    local outer = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = holder })
    local inner = New("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.fromOffset(360, 0), ClipsDescendants = true,
        Parent = outer, ThemeTag = { BackgroundColor3 = "Surface" },
    }, { Corner(14), Stroke(colorKey, 0.45, 1.2) })
    local content = New("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = inner,
    }, { Pad(56, 12, 34, 16) })
    local textCol = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = content }, { List(3) })
    Label({ Text = tostring(cfg.Title or "Thông báo"), TextSize = 13, FontFace = F_BOLD, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = textCol })
    if cfg.Content and cfg.Content ~= "" then
        Label({ Text = tostring(cfg.Content), TextSize = 12, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = textCol, ThemeTag = { TextColor3 = "SubText" } })
    end
    if cfg.SubContent and cfg.SubContent ~= "" then
        Label({ Text = tostring(cfg.SubContent), TextSize = 11, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3, Parent = textCol, ThemeTag = { TextColor3 = "SubText" } })
    end
    local orb = New("Frame", { Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(14, 13), Parent = inner, ThemeTag = { BackgroundColor3 = colorKey } }, { Corner(15) })
    New("ImageLabel", {
        Image = Library:GetIcon(iconName) or "", Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = WHITE, Parent = orb,
    })
    local closeBtn = New("TextButton", {
        BackgroundTransparency = 1, Text = "×", TextSize = 18, FontFace = F_BOLD, Size = UDim2.fromOffset(28, 28),
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 6), Parent = inner, ThemeTag = { TextColor3 = "SubText" },
    })
    local bar = New("Frame", { Size = UDim2.new(1, 0, 0, 3), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), BackgroundTransparency = 1, Parent = inner })
    local fill = New("Frame", { Size = UDim2.fromScale(1, 1), Parent = bar }, { Grad("AccentGradient", 0) })

    local setX = Motor(360, function(x) inner.Position = UDim2.fromOffset(x, 0) end, 5, 0.75).Set
    setX(0)
    local closed = false
    local function close()
        if closed then return end
        closed = true
        setX(360)
        task.delay(0.45, function() outer:Destroy() end)
    end
    AddSignal(closeBtn.MouseButton1Click, close)
    if cfg.Duration then
        bar.BackgroundTransparency = 1
        Tween(fill, cfg.Duration, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
        task.delay(cfg.Duration, close)
    else
        bar.Visible = false
    end
    return { Close = close }
end

-- ==========================================
-- WINDOW
-- ==========================================
local Window = {}
Window.__index = Window

local function blob(parent, tagKey, size)
    local f = New("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size), Parent = parent })
    for _, k in ipairs({ 1, 0.82, 0.64, 0.46, 0.28 }) do
        New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(k, k),
            BackgroundTransparency = 0.955, Parent = f, ThemeTag = { BackgroundColor3 = tagKey },
        }, { Corner(size) })
    end
    return f
end

function Library:CreateWindow(cfg)
    cfg = cfg or {}
    assert(cfg.Title, "Window - Missing Title")
    if Library.Window then
        warn("[PrismUI] Chỉ được tạo 1 window.")
        return Library.Window
    end

    Library.MinimizeKey = cfg.MinimizeKey or Library.MinimizeKey
    Library:SetTheme(cfg.Theme or "Aurora", true)
    if cfg.Transparency ~= nil then Library.Alpha = math.clamp(cfg.Transparency, 0, 0.7) end
    if cfg.Ambient ~= nil then Library.Ambient = cfg.Ambient end

    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local touch = UserInputService.TouchEnabled
    Library.Compact = touch or vp.X < 760

    local want = cfg.Size
    local size
    if typeof(want) == "UDim2" then size = Vector2.new(want.X.Offset, want.Y.Offset)
    elseif typeof(want) == "Vector2" then size = want
    elseif Library.Compact then size = Vector2.new(560, 330)
    else size = Vector2.new(640, 430) end
    local minV = Vector2.new(math.min(380, vp.X - 20), math.min(260, vp.Y - 20))
    size = Vector2.new(
        math.clamp(size.X, minV.X, math.max(minV.X, vp.X - 24)),
        math.clamp(size.Y, minV.Y, math.max(minV.Y, vp.Y - 36))
    )

    local railW = Library.Compact and 56 or 64
    local btnSize = Library.Compact and 42 or 46
    local headH = Library.Compact and 46 or 52

    local parentGui
    if typeof(gethui) == "function" then
        local ok, ui = pcall(gethui)
        if ok then parentGui = ui end
    end
    parentGui = cfg.Parent or parentGui or LocalPlayer:WaitForChild("PlayerGui")
    local old = parentGui:FindFirstChild("PrismUI")
    if old then old:Destroy() end
    local gui = New("ScreenGui", { Name = "PrismUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999, Parent = parentGui })

    local W = setmetatable({
        Gui = gui, Tabs = {}, TabCount = 0, Size = size, Minimized = false, Maximized = false, Hidden = false,
        _closers = {}, _listening = false, _searchText = "",
    }, Window)

    W.Root = New("Frame", {
        Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromOffset(size.X, size.Y),
        Position = UDim2.new(0.5, -size.X / 2, 0.5, -size.Y / 2), Parent = gui,
    })
    local root = W.Root
    for _, L in ipairs({ { 4, 0.84 }, { 10, 0.91 }, { 18, 0.95 }, { 28, 0.97 } }) do
        New("Frame", {
            Size = UDim2.new(1, L[1] * 2, 1, L[1] * 2), Position = UDim2.new(0, -L[1], 0, -L[1] + 8),
            BackgroundColor3 = BLACK, BackgroundTransparency = L[2], Parent = root,
        }, { Corner(20 + L[1]) })
    end

    W.Body = New("Frame", {
        Name = "Body", Size = UDim2.fromScale(1, 1), ClipsDescendants = true, BackgroundTransparency = Library.Alpha, Parent = root,
    }, { Corner(20), Grad("BgGradient", 135) })
    local body = W.Body
    local rimGrad = New("UIGradient", { Rotation = 0, ThemeTag = { Color = "AccentGradient" } })
    New("UIStroke", { Thickness = 1.5, Transparency = 0.25, Color = WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = body }, { rimGrad })

    -- Aurora
    local blob1 = blob(body, "Accent", 340)
    local blob2 = blob(body, "Accent2", 380)

    -- Header
    W.Header = New("Frame", { Name = "Header", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, headH), Parent = body })
    local logo = New("Frame", {
        Size = UDim2.fromOffset(32, 32), Position = UDim2.new(0, 14, 0.5, -16), Parent = W.Header,
    }, { Corner(10), Grad("AccentGradient", 45) })
    local logoIcon = Library:GetIcon(cfg.Icon)
    if logoIcon then
        New("ImageLabel", { Image = logoIcon, Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = WHITE, Parent = logo })
    else
        New("TextLabel", {
            Text = string.upper(string.sub(cfg.Title, 1, 1)), TextSize = 16, FontFace = F_BOLD, TextColor3 = WHITE,
            Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Parent = logo,
        })
    end
    W.TitleLabel = Label({
        Text = cfg.Title, TextSize = 14, FontFace = F_BOLD, Position = UDim2.new(0, 56, 0, cfg.SubTitle and 8 or 15),
        Size = UDim2.new(1, -190, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd, Parent = W.Header,
    })
    W.SubTitleLabel = Label({
        Text = cfg.SubTitle or "", TextSize = 10, Position = UDim2.new(0, 56, 0, 27), Size = UDim2.new(1, -190, 0, 14),
        TextTruncate = Enum.TextTruncate.AtEnd, Visible = cfg.SubTitle ~= nil, Parent = W.Header, ThemeTag = { TextColor3 = "SubText" },
    })
    New("Frame", { Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), Parent = W.Header }, {
        New("UIGradient", {
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.45), NumberSequenceKeypoint.new(1, 1) }),
            ThemeTag = { Color = "AccentGradient" },
        }),
    })

    -- Nhóm nút điều khiển (capsule)
    local ctrl = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(106, 32), Parent = W.Header,
        ThemeTag = { BackgroundColor3 = "Surface2" },
    }, { Corner(16), Stroke("Stroke", 0.3), Pad(4, 3, 4, 3), List(2, { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center }) })
    local function ctrlButton(iconName, order, danger, cb)
        local btn = New("TextButton", { Size = UDim2.fromOffset(30, 26), BackgroundTransparency = 1, LayoutOrder = order, Parent = ctrl, ThemeTag = { BackgroundColor3 = danger and "Error" or "Accent" } }, { Corner(13) })
        local img = New("ImageLabel", {
            Image = Library:GetIcon(iconName) or "", Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5), Parent = btn, ThemeTag = { ImageColor3 = "SubText" },
        })
        local hm = Motor(0, function(t)
            btn.BackgroundTransparency = 1 - 0.85 * t
            img.ImageColor3 = Theme.SubText:Lerp(danger and Theme.Error or Theme.Accent, t)
        end, 12)
        table.insert(ThemeCallbacks, function() hm.apply(hm.x) end)
        AddSignal(btn.MouseEnter, function() hm.Set(1) end)
        AddSignal(btn.MouseLeave, function() hm.Set(0) end)
        AddSignal(btn.MouseButton1Click, cb)
        return img
    end
    ctrlButton("minus", 1, false, function() W:Minimize() end)
    W._maxImg = ctrlButton("maximize", 2, false, function() W:Maximize() end)
    ctrlButton("x", 3, true, function()
        W:Dialog({
            Title = Library.Strings.Close, Content = Library.Strings.CloseConfirm,
            Buttons = { { Title = Library.Strings.No }, { Title = Library.Strings.Yes, Primary = true, Callback = function() Library:Destroy() end } },
        })
    end)
    W._iconMax, W._iconRestore = Library:GetIcon("maximize"), Library:GetIcon("minimize")

    -- Dock
    W.Dock = New("Frame", {
        Name = "Dock", Position = UDim2.fromOffset(10, headH + 8), Size = UDim2.new(0, railW, 1, -(headH + 18)), Parent = body,
        ThemeTag = { BackgroundColor3 = "Surface" },
    }, { Corner(18), Stroke("Stroke", 0.35) })
    W.Dock.BackgroundTransparency = 0.2
    W.Rail = New("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = W.Dock,
    }, { List(8, { HorizontalAlignment = Enum.HorizontalAlignment.Center }), Pad(0, 8, 0, 8) })

    -- Content
    local cx = railW + 24
    W.TabTitle = Label({
        Text = "", TextSize = Library.Compact and 18 or 22, FontFace = F_BOLD, Position = UDim2.fromOffset(cx, headH + 8),
        Size = UDim2.new(1, -(cx + 186), 0, 34), TextTruncate = Enum.TextTruncate.AtEnd, Parent = body,
    })
    local searchWrap = New("Frame", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, headH + 10), Size = UDim2.fromOffset(Library.Compact and 140 or 164, 30), Parent = body,
        ThemeTag = { BackgroundColor3 = "Surface2" },
    }, { Corner(15), Stroke("Stroke", 0.35) })
    New("ImageLabel", {
        Image = Library:GetIcon("search") or "", Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 11, 0.5, 0), Parent = searchWrap, ThemeTag = { ImageColor3 = "SubText" },
    })
    local searchBox = New("TextBox", {
        Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(31, 0), BackgroundTransparency = 1, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, PlaceholderText = Library.Strings.SearchAll, Parent = searchWrap,
        ThemeTag = { TextColor3 = "Text", PlaceholderColor3 = "SubText" },
    })
    AddSignal(searchBox:GetPropertyChangedSignal("Text"), function()
        W._searchText = searchBox.Text
        W:_ApplySearch()
    end)
    W.Containers = New("Frame", {
        Name = "Containers", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(cx, headH + 48),
        Size = UDim2.new(1, -(cx + 14), 1, -(headH + 58)), Parent = body,
    })
    W._pageMotor = Motor(0, function(y)
        local t = W.SelectedTab
        if t then t.Page.Position = UDim2.fromOffset(0, y) end
    end, 7)
    W._dockBtn = btnSize
    W._railW = railW

    W.Grip = New("TextButton", { BackgroundTransparency = 1, Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -24, 1, -24), ZIndex = 10, Parent = body })
    Label({
        Text = "◢", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 0.5, Size = UDim2.fromScale(1, 1),
        Parent = W.Grip, ThemeTag = { TextColor3 = "SubText" },
    })

    Tip.Create(body)

    Library.NotifHolder = New("Frame", {
        Name = "Notifications", BackgroundTransparency = 1, Size = UDim2.new(0, math.min(330, vp.X - 20), 1, -20),
        Position = UDim2.new(1, -(math.min(330, vp.X - 20) + 10), 0, 10), Parent = gui,
    }, { List(8, { VerticalAlignment = Enum.VerticalAlignment.Bottom }) })

    -- Kéo cửa sổ
    do
        local dragging, dInput, dStart, startPos = false, nil, nil, nil
        AddSignal(W.Header.InputBegan, function(input)
            if isPointer(input) and not W.Maximized then
                dragging, dInput, dStart, startPos = true, input, input.Position, root.Position
            end
        end)
        AddSignal(UserInputService.InputChanged, function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == dInput) then
                local delta = input.Position - dStart
                root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)
        AddSignal(UserInputService.InputEnded, function(input)
            if dragging and (input == dInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
                dragging = false
                W:CloseOverlays()
            end
        end)
    end

    -- Resize
    do
        local resizing, rInput, rStart, startSize = false, nil, nil, nil
        AddSignal(W.Grip.InputBegan, function(input)
            if isPointer(input) and not W.Minimized and not W.Maximized then
                resizing, rInput, rStart, startSize = true, input, input.Position, W.Size
            end
        end)
        AddSignal(UserInputService.InputChanged, function(input)
            if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input == rInput) then
                local d = input.Position - rStart
                local v = gui.AbsoluteSize
                local w = math.clamp(startSize.X + d.X, minV.X, math.max(minV.X, v.X - 16))
                local h = math.clamp(startSize.Y + d.Y, minV.Y, math.max(minV.Y, v.Y - 16))
                W.Size = Vector2.new(w, h)
                root.Size = UDim2.fromOffset(w, h)
            end
        end)
        AddSignal(UserInputService.InputEnded, function(input)
            if resizing and (input == rInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
                resizing = false
                W:CloseOverlays()
            end
        end)
    end

    -- Phím ẩn/hiện
    AddSignal(UserInputService.InputBegan, function(input, gp)
        if gp or W._listening or Library.Unloaded then return end
        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Library.MinimizeKey then
            W:Toggle()
        end
    end)

    -- Ambient: aurora trôi + viền gradient xoay
    AddSignal(RunService.Heartbeat, function()
        if not Library.Ambient or W.Hidden or W.Minimized then return end
        local t = os.clock()
        blob1.Position = UDim2.new(0.12 + 0.1 * math.sin(t * 0.35), 0, 0.18 + 0.12 * math.cos(t * 0.27), 0)
        blob2.Position = UDim2.new(0.88 + 0.08 * math.cos(t * 0.31), 0, 0.85 + 0.1 * math.sin(t * 0.23), 0)
        rimGrad.Rotation = (t * 28) % 360
    end)
    blob1.Position = UDim2.fromScale(0.12, 0.18)
    blob2.Position = UDim2.fromScale(0.88, 0.85)

    Library.Window = W
    genv.PrismUI = Library
    applyBlur()
    return W
end

function Window:CloseOverlays(except)
    for el, fn in pairs(self._closers) do
        if el ~= except then pcall(fn) end
    end
    Tip.Hide()
end

function Window:Toggle(v)
    if v == nil then v = self.Hidden end
    self.Hidden = not v
    self.Root.Visible = v
    if not v then self:CloseOverlays() end
    applyBlur()
end

function Window:SetTitle(t) self.TitleLabel.Text = tostring(t) end
function Window:SetSubTitle(t)
    self.SubTitleLabel.Text = tostring(t or "")
    self.SubTitleLabel.Visible = (t or "") ~= ""
end

function Window:_ApplySearch()
    local tab = self.SelectedTab
    if not tab then return end
    local q = self._searchText:lower()
    for _, item in ipairs(tab._all) do
        if item.Frame and item.Frame.Parent then
            local match = q == "" or item.Name:lower():find(q, 1, true) ~= nil
            item.Frame.Visible = match and not item.Hidden
        end
    end
    for _, sec in ipairs(tab._sections) do
        if sec.Header and sec.Header.Parent then sec.Header.Visible = q == "" end
    end
end

function Window:Minimize(v)
    if v == nil then v = not self.Minimized end
    if v == self.Minimized then return end
    self.Minimized = v
    self:CloseOverlays()
    local headH = self.Header.AbsoluteSize.Y
    if v then
        Tween(self.Root, 0.28, { Size = UDim2.fromOffset(self.Root.Size.X.Offset, headH) })
        self.Grip.Visible = false
        task.delay(0.12, function()
            if self.Minimized then
                self.Dock.Visible, self.TabTitle.Visible, self.Containers.Visible = false, false, false
            end
        end)
    else
        self.Dock.Visible, self.TabTitle.Visible, self.Containers.Visible = true, true, true
        self.Grip.Visible = not self.Maximized
        Tween(self.Root, 0.3, { Size = UDim2.fromOffset(self.Size.X, self.Size.Y) })
    end
end

function Window:Maximize(v)
    if v == nil then v = not self.Maximized end
    if v == self.Maximized then return end
    if self.Minimized then self:Minimize(false) end
    self:CloseOverlays()
    self.Maximized = v
    if v then
        self._restore = { size = self.Size, pos = self.Root.Position }
        local ss = self.Gui.AbsoluteSize
        self.Size = Vector2.new(ss.X - 16, ss.Y - 16)
        Tween(self.Root, 0.3, { Size = UDim2.fromOffset(self.Size.X, self.Size.Y), Position = UDim2.fromOffset(8, 8) })
        self._maxImg.Image = self._iconRestore or ""
        self.Grip.Visible = false
    else
        local r = self._restore
        if r then
            self.Size = r.size
            Tween(self.Root, 0.3, { Size = UDim2.fromOffset(r.size.X, r.size.Y), Position = r.pos })
        end
        self._maxImg.Image = self._iconMax or ""
        self.Grip.Visible = true
    end
end

function Window:Dialog(cfg)
    cfg = cfg or {}
    local d = Library:_CreateDialog(cfg.Title or "", cfg.Width or 320)
    if cfg.Content and cfg.Content ~= "" then
        Label({
            Text = tostring(cfg.Content), TextSize = 13, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = d.Body, ThemeTag = { TextColor3 = "SubText" },
        })
    end
    local buttons = cfg.Buttons or { { Title = "OK", Primary = true } }
    for i, b in ipairs(buttons) do
        local primary = b.Primary
        if primary == nil then primary = (i == #buttons) end
        d:Button(b.Title or "OK", function()
            SafeCallback(b.Callback)
            d:Close()
        end, primary)
    end
    d:Open()
    return d
end

-- ------------------------------------------
-- Tabs (dock icon)
-- ------------------------------------------
function Window:AddTab(cfg)
    if type(cfg) == "string" then cfg = { Title = cfg } end
    cfg = cfg or {}
    local W = self
    W.TabCount = W.TabCount + 1
    local index = W.TabCount
    local tab = setmetatable({
        Window = W, Index = index, Name = cfg.Title or "Tab", _order = 0, Selected = false, _all = {}, _sections = {},
    }, Container)
    tab.Tab = tab

    local bs = W._dockBtn
    tab.Frame = New("TextButton", { Name = "TabButton", Size = UDim2.fromOffset(bs, bs), BackgroundTransparency = 1, LayoutOrder = index, Parent = W.Rail })
    local hoverBg = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = tab.Frame, ThemeTag = { BackgroundColor3 = "Surface2" } }, { Corner(15) })
    local activeBg = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = tab.Frame }, {
        Corner(15), Grad("AccentGradient", 45),
    })
    local glow = New("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 2, Transparency = 1, Parent = activeBg })
    local icon = Library:GetIcon(cfg.Icon)
    local iconObj
    if icon then
        iconObj = New("ImageLabel", { Image = icon, Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = tab.Frame })
    else
        iconObj = New("TextLabel", {
            Text = string.upper(string.sub(tab.Name, 1, 1)), TextSize = 16, FontFace = F_BOLD, Size = UDim2.fromScale(1, 1),
            TextXAlignment = Enum.TextXAlignment.Center, Parent = tab.Frame,
        })
    end
    local isImage = icon ~= nil
    local act, hov = 0, 0
    local am = Motor(0, function(t)
        act = t
        activeBg.BackgroundTransparency = 1 - math.clamp(t, 0, 1)
        glow.Transparency = 1 - 0.6 * math.clamp(t, 0, 1)
        glow.Color = Theme.Accent2
        local c = Theme.SubText:Lerp(WHITE, math.clamp(t, 0, 1))
        if isImage then iconObj.ImageColor3 = c else iconObj.TextColor3 = c end
        tab.Frame.Size = UDim2.fromOffset(bs, bs)
    end, 8, 0.7)
    local hm = Motor(0, function(t)
        hov = t
        hoverBg.BackgroundTransparency = 1 - 0.9 * t * (1 - math.clamp(act, 0, 1))
    end, 12)
    table.insert(ThemeCallbacks, function() am.apply(am.x); hm.apply(hm.x) end)
    tab._setActive = function(v) am.Set(v and 1 or 0) end
    AddSignal(tab.Frame.MouseEnter, function()
        hm.Set(1)
        Tip.Show(tab.Frame, tab.Name, W.Body)
    end)
    AddSignal(tab.Frame.MouseLeave, function()
        hm.Set(0)
        Tip.Hide()
    end)
    AddSignal(tab.Frame.MouseButton1Click, function() W:SelectTab(tab) end)

    tab.Page = New("ScrollingFrame", {
        Name = tab.Name, Size = UDim2.fromScale(1, 1), Visible = false, ScrollBarThickness = 2, ScrollBarImageTransparency = 0.4,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Parent = W.Containers,
        ThemeTag = { ScrollBarImageColor3 = "Accent" },
    }, { List(8), Pad(2, 2, 8, 12) })
    tab.Content = tab.Page

    local baseAddSection = Container.AddSection
    function tab:AddSection(title)
        local sec = baseAddSection(self, title)
        table.insert(self._sections, sec)
        return sec
    end

    W.Tabs[index] = tab
    if index == 1 then W:SelectTab(tab) end
    return tab
end

function Window:SelectTab(t)
    local tab = type(t) == "number" and self.Tabs[t] or t
    if not tab or self.SelectedTab == tab then return end
    self:CloseOverlays()
    local prev = self.SelectedTab
    if prev then
        prev.Selected = false
        prev.Page.Visible = false
        prev._setActive(false)
    end
    self.SelectedTab = tab
    tab.Selected = true
    tab._setActive(true)
    self.TabTitle.Text = tab.Name
    tab.Page.Visible = true
    self:_ApplySearch()
    self._pageMotor.Set(18, true)
    self._pageMotor.Set(0)
end

-- ==========================================
-- DESTROY
-- ==========================================
local UnloadCallbacks = {}
function Library:OnUnload(fn) table.insert(UnloadCallbacks, fn) end

function Library:Destroy()
    if Library.Unloaded then return end
    Library.Unloaded = true
    for _, fn in ipairs(UnloadCallbacks) do pcall(fn) end
    local W = Library.Window
    if W and W.Gui then W.Gui:Destroy() end
    if BlurFx then
        BlurFx:Destroy()
        BlurFx = nil
    end
    for _, c in ipairs(Signals) do pcall(function() c:Disconnect() end) end
    Signals = {}
    Motors = {}
    if MotorConn then MotorConn:Disconnect() MotorConn = nil end
    Library.Window = nil
    Library.NotifHolder = nil
    Library.Options = {}
    if genv.PrismUI == Library then genv.PrismUI = nil end
end

-- ==========================================
-- INTERFACE MANAGER (theme / trong suốt / blur / aurora / phím ẩn hiện)
-- ==========================================
local InterfaceManager = {
    Folder = "PrismUI",
    Settings = { Theme = "Aurora", Transparency = 8, Blur = false, Ambient = true, MenuKeybind = "RightShift" },
}

function InterfaceManager:SetLibrary(lib) self.Library = lib or Library end
function InterfaceManager:SetFolder(folder)
    self.Folder = folder
    if hasFS and FS.isfolder and FS.makefolder and not FS.isfolder(folder) then pcall(FS.makefolder, folder) end
    self:LoadSettings()
end
function InterfaceManager:SaveSettings()
    if not hasFS then return end
    pcall(function()
        if FS.isfolder and FS.makefolder and not FS.isfolder(self.Folder) then FS.makefolder(self.Folder) end
        FS.write(self.Folder .. "/interface.json", HttpService:JSONEncode(self.Settings))
    end)
end
function InterfaceManager:LoadSettings()
    if not hasFS then return end
    local path = self.Folder .. "/interface.json"
    if FS.isfile(path) then
        local ok, data = pcall(function() return HttpService:JSONDecode(FS.read(path)) end)
        if ok and type(data) == "table" then
            for k, v in pairs(data) do self.Settings[k] = v end
        end
    end
end
function InterfaceManager:BuildInterfaceSection(tab)
    local lib = self.Library or Library
    local s = self.Settings
    self:LoadSettings()
    lib:SetTheme(s.Theme)
    lib:SetAlpha((s.Transparency or 8) / 100)
    lib:SetBlur(s.Blur)
    lib:SetAmbient(s.Ambient)
    local key = Enum.KeyCode[s.MenuKeybind]
    if key then lib.MinimizeKey = key end

    local section = tab:AddSection("Giao diện")
    section:AddDropdown("InterfaceTheme", {
        Title = "Theme", Description = "Đổi bộ màu độc quyền", Values = lib.Themes, Default = s.Theme,
        Callback = function(v) lib:SetTheme(v); s.Theme = v; self:SaveSettings() end,
    })
    section:AddSlider("InterfaceAlpha", {
        Title = "Độ trong suốt", Description = "Làm nền cửa sổ trong hơn", Min = 0, Max = 70, Default = s.Transparency or 8, Suffix = "%",
        Callback = function(v) lib:SetAlpha(v / 100); s.Transparency = v; self:SaveSettings() end,
    })
    section:AddToggle("InterfaceBlur", {
        Title = "Làm mờ nền game", Description = "Hiệu ứng blur phía sau menu", Default = s.Blur,
        Callback = function(v) lib:SetBlur(v); s.Blur = v; self:SaveSettings() end,
    })
    section:AddToggle("InterfaceAmbient", {
        Title = "Hiệu ứng Aurora", Description = "Ánh sáng nền trôi và viền gradient chuyển động", Default = s.Ambient,
        Callback = function(v) lib:SetAmbient(v); s.Ambient = v; self:SaveSettings() end,
    })
    section:AddKeybind("MenuKeybind", {
        Title = "Phím ẩn/hiện menu", Default = s.MenuKeybind, Mode = "Always", ModeSelector = false,
        ChangedCallback = function(v)
            local k = Enum.KeyCode[v]
            if k then lib.MinimizeKey = k end
            s.MenuKeybind = v
            self:SaveSettings()
        end,
    })
    return section
end

-- ==========================================
-- SAVE MANAGER (config / autoload)
-- ==========================================
local SaveManager = { Folder = "PrismUI", Ignore = {} }

SaveManager.Parser = {
    Toggle = {
        Save = function(idx, o) return { type = "Toggle", idx = idx, value = o.Value } end,
        Load = function(idx, d) local o = Library.Options[idx]; if o then o:SetValue(d.value) end end,
    },
    Slider = {
        Save = function(idx, o) return { type = "Slider", idx = idx, value = tostring(o.Value) } end,
        Load = function(idx, d) local o = Library.Options[idx]; if o then o:SetValue(tonumber(d.value)) end end,
    },
    Dropdown = {
        Save = function(idx, o) return { type = "Dropdown", idx = idx, value = o.Value, multi = o.Multi } end,
        Load = function(idx, d) local o = Library.Options[idx]; if o then o:SetValue(d.value) end end,
    },
    Colorpicker = {
        Save = function(idx, o) return { type = "Colorpicker", idx = idx, value = toHex(o.Value), transparency = o.Transparency } end,
        Load = function(idx, d)
            local o = Library.Options[idx]
            local c = fromHex(d.value)
            if o and c then o:SetValueRGB(c, d.transparency) end
        end,
    },
    Keybind = {
        Save = function(idx, o) return { type = "Keybind", idx = idx, mode = o.Mode, key = o.Value } end,
        Load = function(idx, d) local o = Library.Options[idx]; if o then o:SetValue(d.key, d.mode) end end,
    },
    Input = {
        Save = function(idx, o) return { type = "Input", idx = idx, text = o.Value } end,
        Load = function(idx, d) local o = Library.Options[idx]; if o and type(d.text) == "string" then o:SetValue(d.text) end end,
    },
}

function SaveManager:SetLibrary(lib) self.Library = lib or Library end
function SaveManager:SetIgnoreIndexes(list)
    for _, k in ipairs(list) do self.Ignore[k] = true end
end
function SaveManager:IgnoreThemeSettings()
    self:SetIgnoreIndexes({ "InterfaceTheme", "InterfaceAlpha", "InterfaceBlur", "InterfaceAmbient", "MenuKeybind" })
end
function SaveManager:SetFolder(folder)
    self.Folder = folder
    if hasFS and FS.isfolder and FS.makefolder then
        pcall(function()
            if not FS.isfolder(folder) then FS.makefolder(folder) end
            if not FS.isfolder(folder .. "/configs") then FS.makefolder(folder .. "/configs") end
        end)
    end
end
function SaveManager:_Path(name) return self.Folder .. "/configs/" .. name .. ".json" end

function SaveManager:Save(name)
    if not hasFS then return false, "Executor không hỗ trợ ghi file" end
    if not name or tostring(name):gsub(" ", "") == "" then return false, "Tên cấu hình trống" end
    local data = { objects = {} }
    for idx, o in pairs(Library.Options) do
        local parser = self.Parser[o.Type]
        if parser and not self.Ignore[idx] then table.insert(data.objects, parser.Save(idx, o)) end
    end
    local ok, enc = pcall(HttpService.JSONEncode, HttpService, data)
    if not ok then return false, "Lỗi mã hoá JSON" end
    local ok2, err = pcall(function() FS.write(self:_Path(name), enc) end)
    if not ok2 then return false, tostring(err) end
    return true
end

function SaveManager:Load(name)
    if not hasFS then return false, "Executor không hỗ trợ đọc file" end
    if not name then return false, "Chưa chọn cấu hình" end
    local path = self:_Path(name)
    if not FS.isfile(path) then return false, "Không tìm thấy file cấu hình" end
    local ok, data = pcall(function() return HttpService:JSONDecode(FS.read(path)) end)
    if not ok or type(data) ~= "table" then return false, "File cấu hình bị lỗi" end
    for _, opt in ipairs(data.objects or {}) do
        local parser = self.Parser[opt.type]
        if parser and not self.Ignore[opt.idx] then pcall(parser.Load, opt.idx, opt) end
    end
    return true
end

function SaveManager:Delete(name)
    if not hasFS or not FS.delete then return false, "Executor không hỗ trợ xoá file" end
    local path = self:_Path(name)
    if not FS.isfile(path) then return false, "Không tìm thấy cấu hình" end
    local ok, err = pcall(FS.delete, path)
    if ok then return true end
    return false, tostring(err)
end

function SaveManager:RefreshConfigList()
    local out = {}
    if hasFS and FS.list and FS.isfolder and FS.isfolder(self.Folder .. "/configs") then
        local ok, files = pcall(FS.list, self.Folder .. "/configs")
        if ok then
            for _, f in ipairs(files) do
                local n = tostring(f):match("([^/\\]+)%.json$")
                if n then table.insert(out, n) end
            end
        end
    end
    table.sort(out)
    return out
end

function SaveManager:LoadAutoloadConfig()
    if not hasFS then return end
    local path = self.Folder .. "/configs/autoload.txt"
    if FS.isfile(path) then
        local name = FS.read(path)
        local ok, err = self:Load(name)
        if ok then
            Library:Notify({ Title = "Autoload", Content = string.format("Đã tự động tải cấu hình %q", name), Duration = 4, Type = "Success" })
        else
            Library:Notify({ Title = "Autoload", Content = "Không tải được: " .. tostring(err), Duration = 6, Type = "Error" })
        end
    end
end

function SaveManager:BuildConfigSection(tab)
    local section = tab:AddSection("Cấu hình")
    local function note(msg, kind)
        Library:Notify({ Title = "Cấu hình", Content = msg, Duration = 4, Type = kind })
    end
    section:AddInput("SaveManager_ConfigName", { Title = "Tên cấu hình", Placeholder = "vd: legit" })
    section:AddDropdown("SaveManager_ConfigList", { Title = "Danh sách cấu hình", Values = self:RefreshConfigList(), AllowNull = true })

    section:AddButton({ Title = "Tạo & lưu cấu hình", Style = "Primary", Callback = function()
        local name = Library.Options.SaveManager_ConfigName.Value
        local ok, err = self:Save(name)
        if ok then
            note(string.format("Đã lưu %q", name), "Success")
            Library.Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
            Library.Options.SaveManager_ConfigList:SetValue(name)
        else
            note(tostring(err), "Error")
        end
    end })
    section:AddButton({ Title = "Tải cấu hình", Callback = function()
        local name = Library.Options.SaveManager_ConfigList.Value
        local ok, err = self:Load(name)
        if ok then note(string.format("Đã tải %q", name), "Success") else note(tostring(err), "Error") end
    end })
    section:AddButton({ Title = "Ghi đè cấu hình đang chọn", Callback = function()
        local name = Library.Options.SaveManager_ConfigList.Value
        local ok, err = self:Save(name)
        if ok then note(string.format("Đã ghi đè %q", name), "Success") else note(tostring(err), "Error") end
    end })
    section:AddButton({ Title = "Xoá cấu hình đang chọn", Callback = function()
        local name = Library.Options.SaveManager_ConfigList.Value
        if not name then note("Chưa chọn cấu hình", "Warning") return end
        Library.Window:Dialog({
            Title = "Xoá cấu hình?", Content = string.format("%q sẽ bị xoá vĩnh viễn.", name),
            Buttons = { { Title = Library.Strings.Cancel }, { Title = "Xoá", Primary = true, Callback = function()
                local ok, err = self:Delete(name)
                if ok then
                    note("Đã xoá " .. name, "Success")
                    Library.Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
                else
                    note(tostring(err), "Error")
                end
            end } },
        })
    end })
    section:AddButton({ Title = "Làm mới danh sách", Callback = function()
        Library.Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
    end })
    local autoLabel = section:AddLabel("Autoload hiện tại: chưa đặt")
    if hasFS and FS.isfile(self.Folder .. "/configs/autoload.txt") then
        autoLabel:SetText("Autoload hiện tại: " .. FS.read(self.Folder .. "/configs/autoload.txt"))
    end
    section:AddButton({ Title = "Đặt làm autoload", Callback = function()
        local name = Library.Options.SaveManager_ConfigList.Value
        if not name or not hasFS then note("Chưa chọn cấu hình", "Warning") return end
        FS.write(self.Folder .. "/configs/autoload.txt", name)
        autoLabel:SetText("Autoload hiện tại: " .. name)
        note(string.format("Đã đặt %q làm autoload", name), "Success")
    end })
    if not hasFS then section:AddLabel("⚠ Executor không hỗ trợ ghi/đọc file nên config sẽ không hoạt động.") end
    self:SetIgnoreIndexes({ "SaveManager_ConfigList", "SaveManager_ConfigName" })
    return section
end

Library.SaveManager = SaveManager
Library.InterfaceManager = InterfaceManager

return Library
