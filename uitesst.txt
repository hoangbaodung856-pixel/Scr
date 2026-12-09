local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

local genv = (typeof(getgenv) == "function" and getgenv()) or _G
if genv.RenXUI and type(genv.RenXUI.Destroy) == "function" then
    pcall(function() genv.RenXUI:Destroy() end)
end

local Library = {
    Version = "11.0",
    Options = {},
    Unloaded = false,
    Window = nil,
    Theme = "Aurora",
    Alpha = 0.08,
    Blur = false,
    Ambient = true,
    Performance = false,
    PerformanceSetting = "Auto",
    Compact = false,
    MinimizeKey = Enum.KeyCode.RightShift,
    DialogOpen = false,
    Strings = {
        Close = "Đóng giao diện", CloseConfirm = "Bạn có chắc muốn đóng giao diện không?",
        Yes = "Đóng", No = "Ở lại", Done = "Xong", Cancel = "Hủy", Search = "Tìm...", SearchAll = "Tìm chức năng...",
    },
}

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

local FS = {
    write = writefile, read = readfile, isfile = isfile, isfolder = isfolder,
    makefolder = makefolder, list = listfiles, delete = delfile,
}
local hasFS = FS.write ~= nil and FS.read ~= nil and FS.isfile ~= nil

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

local FAMILY = Font.fromEnum(Enum.Font.Montserrat).Family
local F_REG = Font.new(FAMILY, Enum.FontWeight.Regular)
local F_MED = Font.new(FAMILY, Enum.FontWeight.Medium)
local F_SEMI = Font.new(FAMILY, Enum.FontWeight.SemiBold)
local F_BOLD = Font.new(FAMILY, Enum.FontWeight.Bold)

local Registry = setmetatable({}, { __mode = "k" })
local PerfHide = setmetatable({}, { __mode = "k" })
local ThemeFns = {}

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
local function SizeLimit(minX, maxX)
    return New("UISizeConstraint", { MinSize = Vector2.new(minX or 0, 0), MaxSize = Vector2.new(maxX or 100000, 100000) })
end
local function perf(inst)
    PerfHide[inst] = true
    if Library.Performance then inst.Visible = false end
    return inst
end

local function Tween(inst, time, props, style)
    local tw = TweenService:Create(inst, TweenInfo.new(time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function isPointer(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end
local function lastWasTouch() return UserInputService.LastInputType == Enum.UserInputType.Touch end

local function inside(gui, pos)
    local p, s = gui.AbsolutePosition, gui.AbsoluteSize
    return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
end

local function toHex(c)
    return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local function fromHex(s)
    if type(s) ~= "string" then return nil end
    s = s:gsub("[#%s]", "")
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

local Stats = { conns = 0, motors = 0, themeFns = 0, scopes = 0 }

local Active, ActiveN, MotorConn = {}, 0, nil
local mexp, msin, mcos, msqrt, mabs = math.exp, math.sin, math.cos, math.sqrt, math.abs

local function stepMotors(dt)
    if dt > 0.05 then dt = 0.05 end
    local i = 1
    while i <= ActiveN do
        local m = Active[i]
        if m.dead then
            Active[i] = Active[ActiveN]
            Active[ActiveN] = nil
            ActiveN = ActiveN - 1
            m.on = false
        else
            local w, z = m.w, m.z
            local d, v = m.x - m.g, m.v
            local nd, nv
            if z >= 1 then
                local e = mexp(-w * dt)
                local c2 = v + w * d
                nd = (d + c2 * dt) * e
                nv = (c2 - w * (d + c2 * dt)) * e
            else
                local a = z * w
                local b = w * msqrt(1 - z * z)
                local e = mexp(-a * dt)
                local cs, sn = mcos(b * dt), msin(b * dt)
                local B = (v + a * d) / b
                nd = e * (d * cs + B * sn)
                nv = e * ((-a * d + b * B) * cs + (-a * B - b * d) * sn)
            end
            if mabs(nd) < 1e-3 and mabs(nv) < 1e-3 then
                m.x, m.v = m.g, 0
                Active[i] = Active[ActiveN]
                Active[ActiveN] = nil
                ActiveN = ActiveN - 1
                m.on = false
                m.apply(m.x)
            else
                m.x, m.v = m.g + nd, nv
                m.apply(m.x)
                i = i + 1
            end
        end
    end
    if ActiveN == 0 and MotorConn then
        MotorConn:Disconnect()
        MotorConn = nil
    end
end

local function Motor(initial, apply, freq, damping)
    local m = { x = initial, v = 0, g = initial, w = (freq or 6) * 2 * math.pi, z = math.min(damping or 1, 1), apply = apply, on = false, dead = false }
    function m.Set(goal, instant)
        if m.dead then return end
        m.g = goal
        if instant or Library.Performance then
            m.x, m.v = goal, 0
            apply(goal)
        elseif not m.on then
            m.on = true
            ActiveN = ActiveN + 1
            Active[ActiveN] = m
            if not MotorConn then MotorConn = RunService.Heartbeat:Connect(stepMotors) end
        end
    end
    function m.Kill() m.dead = true end
    apply(initial)
    return m
end

local function SpringMotor(initial, inst, prop, freq, damping)
    local m = Motor(initial, function(v) inst[prop] = v end, freq, damping)
    return m.Set, m
end

local AllScopes = {}
local Scope = {}
Scope.__index = Scope

local function NewScope()
    local s = setmetatable({ conns = {}, motors = {}, fns = {}, cleanups = {}, dead = false }, Scope)
    AllScopes[s] = true
    Stats.scopes = Stats.scopes + 1
    return s
end

function Scope:Connect(signal, fn)
    if self.dead then return nil end
    local c = signal:Connect(fn)
    self.conns[#self.conns + 1] = c
    Stats.conns = Stats.conns + 1
    return c
end

function Scope:Motor(initial, apply, freq, damping)
    local m = Motor(initial, apply, freq, damping)
    self.motors[#self.motors + 1] = m
    Stats.motors = Stats.motors + 1
    return m
end

function Scope:OnTheme(fn)
    if self.dead then return end
    ThemeFns[fn] = true
    Stats.themeFns = Stats.themeFns + 1
    self.fns[#self.fns + 1] = fn
    fn()
end

function Scope:Cleanup(fn)
    self.cleanups[#self.cleanups + 1] = fn
end

function Scope:Destroy()
    if self.dead then return end
    self.dead = true
    for i = 1, #self.cleanups do pcall(self.cleanups[i]) end
    for i = 1, #self.conns do
        local c = self.conns[i]
        pcall(function() c:Disconnect() end)
    end
    Stats.conns = Stats.conns - #self.conns
    for i = 1, #self.motors do self.motors[i].Kill() end
    Stats.motors = Stats.motors - #self.motors
    for i = 1, #self.fns do
        local fn = self.fns[i]
        if ThemeFns[fn] then
            ThemeFns[fn] = nil
            Stats.themeFns = Stats.themeFns - 1
        end
    end
    self.conns, self.motors, self.fns, self.cleanups = {}, {}, {}, {}
    if AllScopes[self] then
        AllScopes[self] = nil
        Stats.scopes = Stats.scopes - 1
    end
end

local function PointerDrag(scope, obj, onBegin, onMove, onEnd, canStart)
    local active, dragInput, c1, c2 = false, nil, nil, nil
    local function stop()
        if not active then return end
        active = false
        if c1 then c1:Disconnect() c1 = nil end
        if c2 then c2:Disconnect() c2 = nil end
        if onEnd then onEnd() end
    end
    scope:Connect(obj.InputBegan, function(input)
        if active or not isPointer(input) then return end
        if canStart and not canStart() then return end
        active, dragInput = true, input
        c1 = UserInputService.InputChanged:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseMovement or i == dragInput then onMove(i.Position) end
        end)
        c2 = UserInputService.InputEnded:Connect(function(i)
            if i == dragInput or (i.UserInputType == Enum.UserInputType.MouseButton1 and dragInput.UserInputType == Enum.UserInputType.MouseButton1) then
                stop()
            end
        end)
        if onBegin then onBegin(input.Position) end
    end)
    scope:Cleanup(function() stop() end)
end

local function DragValue(scope, obj, onUpdate, onEnd, canStart)
    local scroller
    PointerDrag(scope, obj, function(pos)
        scroller = obj:FindFirstAncestorWhichIsA("ScrollingFrame")
        if scroller then scroller.ScrollingEnabled = false end
        onUpdate(pos, true)
    end, function(pos)
        onUpdate(pos, false)
    end, function()
        if scroller then scroller.ScrollingEnabled = true end
        if onEnd then onEnd() end
    end, canStart)
end

local Hub = { conns = {}, keybinds = {}, outside = {} }

local function HubStart()
    if #Hub.conns > 0 then return end
    Hub.conns[1] = UserInputService.InputBegan:Connect(function(input, gp)
        local W = Library.Window
        if not W then return end
        for E in pairs(Hub.keybinds) do E:_OnBegan(input, gp) end
        if isPointer(input) then
            for _, fn in pairs(Hub.outside) do fn(input.Position) end
        end
        if gp or W._listening then return end
        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Library.MinimizeKey then W:Toggle() end
    end)
    Hub.conns[2] = UserInputService.InputEnded:Connect(function(input)
        for E in pairs(Hub.keybinds) do E:_OnEnded(input) end
    end)
end

local function HubStop()
    for _, c in ipairs(Hub.conns) do pcall(function() c:Disconnect() end) end
    Hub.conns, Hub.keybinds, Hub.outside = {}, {}, {}
end

function Library:UpdateTheme()
    for inst, tag in pairs(Registry) do
        for prop, key in pairs(tag) do
            pcall(function() inst[prop] = Theme[key] end)
        end
    end
    for fn in pairs(ThemeFns) do pcall(fn) end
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
    Library.Alpha = math.clamp(tonumber(a) or 0, 0, 0.7)
    if Library.Window then Library.Window.Body.BackgroundTransparency = Library.Alpha end
    for fn in pairs(ThemeFns) do pcall(fn) end
end

local BlurFx = nil
local function applyBlur()
    local W = Library.Window
    local on = Library.Blur and not Library.Performance and W ~= nil and not W.Hidden and not Library.Unloaded
    if on and not BlurFx then
        BlurFx = Instance.new("BlurEffect")
        BlurFx.Name = "RenXBlur"
        BlurFx.Size = 0
        BlurFx.Parent = Lighting
    end
    if BlurFx then Tween(BlurFx, 0.3, { Size = on and 14 or 0 }) end
end
function Library:SetBlur(on)
    Library.Blur = on == true
    applyBlur()
end

function Library:SetAmbient(on)
    Library.Ambient = on == true
    if Library.Window then Library.Window:_UpdateAmbient() end
end

function Library:SetPerformanceMode(on)
    on = on == true
    Library.PerformanceSetting = on
    if Library.Performance == on then return end
    Library.Performance = on
    for inst in pairs(PerfHide) do
        pcall(function() inst.Visible = not on end)
    end
    if Library.Window then Library.Window:_ApplyPerf() end
    applyBlur()
end

local lastErr, lastErrAt = nil, 0
function Library.SafeCallback(fn, ...)
    if not fn then return end
    local ok, err = xpcall(fn, function(e) return { msg = tostring(e), trace = debug.traceback("", 2) } end, ...)
    if not ok then
        warn("[RenXUI] Callback error: " .. err.msg .. err.trace)
        local now = os.clock()
        if err.msg ~= lastErr or now - lastErrAt > 3 then
            lastErr, lastErrAt = err.msg, now
            local _, i = err.msg:find(":%d+: ")
            Library:Notify({ Title = "Callback error", Content = i and err.msg:sub(i + 1) or err.msg, Duration = 6, Type = "Error" })
        end
    end
end
local SafeCallback = Library.SafeCallback

function Library:GetStats()
    local n = 0
    for _ in pairs(Library.Options) do n = n + 1 end
    local reg = 0
    for _ in pairs(Registry) do reg = reg + 1 end
    return {
        Connections = Stats.conns, Motors = Stats.motors, ThemeFns = Stats.themeFns, Scopes = Stats.scopes,
        ActiveMotors = ActiveN, Options = n, ThemedInstances = reg,
    }
end

local Tip = {}
function Tip.Create(parent)
    Tip.Frame = New("Frame", { Visible = false, ZIndex = 80, AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 28), Parent = parent, ThemeTag = { BackgroundColor3 = "Surface2" } }, {
        Corner(8), Stroke("Stroke", 0.2), Pad(10, 0, 10, 0),
    })
    Tip.Label = Label({ Text = "", TextSize = 12, FontFace = F_SEMI, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 28), Parent = Tip.Frame })
end
function Tip.Show(btn, text, root)
    if not Tip.Frame or not UserInputService.MouseEnabled or lastWasTouch() then return end
    Tip.Label.Text = text
    local p = btn.AbsolutePosition - root.AbsolutePosition
    Tip.Frame.Position = UDim2.fromOffset(p.X + btn.AbsoluteSize.X + 10, p.Y + btn.AbsoluteSize.Y / 2 - 14)
    Tip.Frame.Visible = true
end
function Tip.Hide() if Tip.Frame then Tip.Frame.Visible = false end end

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

function Container:_Track(obj)
    self._children = self._children or {}
    self._children[#self._children + 1] = obj
end

function Container:_Untrack(obj)
    local ch = self._children
    if not ch then return end
    local i = table.find(ch, obj)
    if i then table.remove(ch, i) end
end

function Container:_DestroyChildren()
    local ch = self._children
    if not ch then return end
    for i = #ch, 1, -1 do
        local c = ch[i]
        pcall(function() c:Destroy() end)
    end
    self._children = {}
end

local function NewElement(container, title, desc, cfg)
    cfg = cfg or {}
    local S = NewScope()
    local E = { Container = container, S = S, _listeners = {}, _active = false, Disabled = false }
    E.Frame = New("TextButton", {
        Name = "Card", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = container:_Order(), Parent = container.Content,
    }, { Corner(12), New("UISizeConstraint", { MinSize = Vector2.new(0, Library.Compact and 52 or 46) }) })
    E.Scale = New("UIScale", { Parent = E.Frame })
    E.Stroke = New("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1, Parent = E.Frame })
    perf(New("Frame", { Name = "Sheen", Size = UDim2.fromScale(1, 1), Parent = E.Frame }, {
        Corner(12),
        New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.94), NumberSequenceKeypoint.new(1, 1) }) }),
    }))
    E.Notch = New("Frame", {
        Size = UDim2.fromOffset(3, 20), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 5, 0.5, 0),
        BackgroundTransparency = 1, Parent = E.Frame, ThemeTag = { BackgroundColor3 = "Accent" },
    }, { Corner(2) })

    E.LabelHolder = New("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, -(cfg.reserve or 0), 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = E.Frame,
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

    local hover = S:Motor(0, function(t)
        E.Frame.BackgroundColor3 = Theme.Surface:Lerp(Theme.Surface2, t)
        E.Frame.BackgroundTransparency = cardBase()
        E.Stroke.Color = Theme.Stroke:Lerp(Theme.Accent, t * 0.8)
        E.Stroke.Transparency = 0.45 - 0.35 * t
        E.Notch.BackgroundTransparency = 1 - 0.9 * math.max(t, E._active and 1 or 0)
    end, 9)
    local press = S:Motor(1, function(s) E.Scale.Scale = s end, 12)
    if cfg.hover then
        S:Connect(E.Frame.MouseEnter, function()
            if not E.Disabled and not lastWasTouch() then hover.Set(1) end
        end)
        S:Connect(E.Frame.MouseLeave, function() hover.Set(0); press.Set(1) end)
        S:Connect(E.Frame.MouseButton1Down, function()
            if not E.Disabled then press.Set(0.985) end
        end)
        S:Connect(E.Frame.MouseButton1Up, function()
            press.Set(1)
            if lastWasTouch() then hover.Set(0) end
        end)
    end
    S:OnTheme(function() hover.apply(hover.x) end)

    function E:_SetActive(v)
        self._active = v
        hover.apply(hover.x)
    end

    function E:_Reserve(frame)
        local function upd()
            if self._destroyed then return end
            local w = frame.AbsoluteSize.X
            if w > 0 then self.LabelHolder.Size = UDim2.new(1, -(w + 26), 0, 0) end
        end
        S:Connect(frame:GetPropertyChangedSignal("AbsoluteSize"), upd)
        task.defer(upd)
    end

    local tab = container.Tab
    local item = { Frame = E.Frame, Name = tostring(title or ""), Hidden = false }
    E._item = item
    if tab then table.insert(tab._all, item) end
    container:_Track(E)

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
    function E:SetDisabled(v)
        v = v == true
        self.Disabled = v
        if v and not self._veil then
            self._veil = New("Frame", {
                Name = "Veil", Size = UDim2.fromScale(1, 1), ZIndex = 5, Active = true, BackgroundTransparency = 0.5,
                Parent = self.Frame, ThemeTag = { BackgroundColor3 = "Bg" },
            }, { Corner(12) })
        end
        if self._veil then self._veil.Visible = v end
        if v then hover.Set(0); press.Set(1) end
    end
    function E:Destroy()
        if self._destroyed then return end
        self._destroyed = true
        if self.Idx and Library.Options[self.Idx] == self then Library.Options[self.Idx] = nil end
        if self._onDestroy then pcall(self._onDestroy) end
        self.S:Destroy()
        self.Container:_Untrack(self)
        if tab then
            local i = table.find(tab._all, item)
            if i then table.remove(tab._all, i) end
        end
        self._listeners = {}
        self.Callback = nil
        self.Frame:Destroy()
    end
    function E:OnChanged(fn)
        self._listeners[#self._listeners + 1] = fn
        return self
    end
    function E:_Fire(...)
        if self._destroyed then return end
        SafeCallback(self.Callback, ...)
        local ls = self._listeners
        for i = 1, #ls do SafeCallback(ls[i], ...) end
        local hook = Library._onOptionChanged
        if hook then hook(self) end
    end
    return E
end

local function finish(E, idx, opts)
    opts = opts or {}
    E.GetValue = function(self) return self.Value end
    E.Get = E.GetValue
    E.Set = function(self, ...) return self:SetValue(...) end
    if opts.Disabled then E:SetDisabled(true) end
    if opts.Visible == false then E:SetVisible(false) end
    if idx then
        local prev = Library.Options[idx]
        if prev and prev ~= E and not prev._destroyed then
            warn("[RenXUI] Trùng Flag/Idx '" .. tostring(idx) .. "' — phần tử cũ bị thay thế.")
        end
        E.Idx = idx
        Library.Options[idx] = E
    end
    return E
end

local function chip(parent, w, h)
    return New("Frame", { Size = UDim2.fromOffset(w, h), Parent = parent, ThemeTag = { BackgroundColor3 = "Surface2" } }, { Corner(9), Stroke("Stroke", 0.35) })
end

function Container:AddSection(title)
    local sec = setmetatable({ Window = self.Window, Page = self.Page, Tab = self.Tab, _order = 0, S = NewScope() }, Container)
    sec.Parent = self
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
    local lineHolder = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 0), Size = UDim2.fromScale(1, 1), Parent = sec.Header })
    New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 2), Size = UDim2.new(1, -(30 + #tostring(title or "") * 8), 0, 1), Parent = lineHolder,
    }, { New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.4) }), ThemeTag = { Color = "AccentGradient" } }) })
    sec.Content = sec.Frame
    self:_Track(sec)
    function sec:SetTitle(t) self.HeaderLabel.Text = string.upper(tostring(t)) end
    function sec:SetVisible(v) self.Frame.Visible = v end
    function sec:Destroy()
        if self._destroyed then return end
        self._destroyed = true
        self:_DestroyChildren()
        self.S:Destroy()
        self.Parent:_Untrack(self)
        if self.Tab then
            local i = table.find(self.Tab._sections, self)
            if i then table.remove(self.Tab._sections, i) end
        end
        self.Frame:Destroy()
    end
    if self.Tab then table.insert(self.Tab._sections, sec) end
    return sec
end

function Container:AddParagraph(opts)
    opts = opts or {}
    local E = NewElement(self, opts.Title or "", opts.Content or "", { reserve = 0, hover = false })
    E.Type = "Paragraph"
    E._active = true
    E.Notch.BackgroundTransparency = 0.1
    E.Notch.Size = UDim2.fromOffset(3, 28)
    function E:SetContent(t) self:SetDesc(t) end
    return finish(E, nil, opts)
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
    local obj = { Instance = f, Type = "Label", Container = self }
    function obj:SetText(t) lbl.Text = tostring(t) end
    function obj:SetVisible(v) f.Visible = v end
    function obj:Destroy()
        if self._destroyed then return end
        self._destroyed = true
        self.Container:_Untrack(self)
        f:Destroy()
    end
    self:_Track(obj)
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
    local obj = { Instance = f, Type = "Divider", Container = self }
    function obj:SetVisible(v) f.Visible = v end
    function obj:Destroy()
        if self._destroyed then return end
        self._destroyed = true
        self.Container:_Untrack(self)
        f:Destroy()
    end
    self:_Track(obj)
    return obj
end

function Container:AddButton(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Button", opts.Description, { reserve = 56, hover = true })
    local S = E.S
    E.Type, E.Callback = "Button", opts.Callback
    local style = opts.Style
    local primary = style == "Primary" or style == "Danger"
    local orb = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(30, 30), Parent = E.Frame,
        ThemeTag = { BackgroundColor3 = "Surface2" },
    }, { Corner(15), Stroke("Stroke", primary and 1 or 0.4) })
    local fillO
    if style == "Danger" then
        fillO = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, Parent = orb, ThemeTag = { BackgroundColor3 = "Error" } }, { Corner(15) })
    else
        fillO = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = primary and 0 or 1, Parent = orb }, { Corner(15), Grad("AccentGradient", 45) })
    end
    local arrow = New("ImageLabel", {
        Image = Library:GetIcon(opts.Icon) or Library:GetIcon("chevron-right") or "", Size = UDim2.fromOffset(16, 16),
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = orb,
    })
    local flash = S:Motor(0, function(t)
        fillO.BackgroundTransparency = primary and 0 or (1 - t)
        arrow.ImageColor3 = Theme.SubText:Lerp(WHITE, math.max(t, primary and 1 or 0))
    end, 10)
    S:OnTheme(function() flash.apply(flash.x) end)
    E:_Reserve(orb)
    S:Connect(E.Frame.MouseEnter, function() if not E.Disabled and not lastWasTouch() then flash.Set(1) end end)
    S:Connect(E.Frame.MouseLeave, function() flash.Set(0) end)
    S:Connect(E.Frame.MouseButton1Click, function()
        if E.Disabled then return end
        E:_SetActive(true)
        task.delay(0.18, function() if not E._destroyed then E:_SetActive(false) end end)
        E:_Fire()
    end)
    function E:Fire() if not self.Disabled then self:_Fire() end end
    function E:SetValue() self:Fire() end
    return finish(E, idx, opts)
end

function Container:AddToggle(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Toggle", opts.Description, { reserve = 76, hover = true })
    local S = E.S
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
    m = S:Motor(E.Value and 1 or 0, apply, 7, 0.62)
    local pm = S:Motor(0, function(v) pressW = v; apply(m.x) end, 14)
    S:OnTheme(function() apply(m.x) end)
    E:_SetActive(E.Value)
    E:_Reserve(track)

    function E:SetValue(v, silent)
        v = v == true
        local changed = v ~= self.Value
        self.Value = v
        m.Set(v and 1 or 0)
        self:_SetActive(v)
        if changed and not silent then self:_Fire(v) end
    end
    S:Connect(E.Frame.MouseButton1Down, function() if not E.Disabled then pm.Set(5) end end)
    S:Connect(E.Frame.MouseButton1Up, function() pm.Set(0) end)
    S:Connect(E.Frame.MouseLeave, function() pm.Set(0) end)
    S:Connect(E.Frame.MouseButton1Click, function()
        if not E.Disabled then E:SetValue(not E.Value) end
    end)
    return finish(E, idx, opts)
end

function Container:AddSlider(a, b)
    local idx, opts = parseArgs(a, b)
    local min, max = tonumber(opts.Min) or 0, tonumber(opts.Max) or 100
    if max < min then min, max = max, min end
    local rounding = opts.Rounding or 0
    local inc = opts.Increment
    local suffix, prefix = opts.Suffix or "", opts.Prefix or ""
    local E = NewElement(self, opts.Title or "Slider", opts.Description, { reserve = 240, hover = true })
    local S = E.S
    E.Type, E.Callback, E.Min, E.Max, E.Rounding = "Slider", opts.Callback, min, max, rounding

    local function fix(v)
        v = math.clamp(v, min, max)
        if inc and inc > 0 then v = min + math.floor((v - min) / inc + 0.5) * inc end
        return Library.Round(math.clamp(v, min, max), rounding)
    end
    E.Value = fix(tonumber(opts.Default) or min)

    local right = New("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.new(0.46, 0, 0, 30), Parent = E.Frame,
    }, { SizeLimit(Library.Compact and 170 or 180, 280) })
    local valBox = New("TextBox", {
        Size = UDim2.fromOffset(58, 28), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
        TextSize = 12, FontFace = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center, Parent = right,
        ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Accent" },
    }, { Corner(9), Stroke("Stroke", 0.35) })
    local hit = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -66, 0, 30), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Parent = right })
    local rail = New("Frame", {
        Size = UDim2.new(1, -14, 0, 8), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = hit,
        ThemeTag = { BackgroundColor3 = "Surface2" },
    }, { Corner(4), Stroke("Stroke", 0.4) })
    local fill = New("Frame", { Size = UDim2.fromScale(0, 1), Parent = rail }, { Corner(4), Grad("AccentGradient", 0) })
    local knob = New("Frame", { Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5), Parent = rail }, { Corner(9) })
    local knobRing = New("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 3, Parent = knob })

    local function frac(v) if max == min then return 0 end return (v - min) / (max - min) end
    local fm = S:Motor(frac(E.Value), function(f)
        fill.Size = UDim2.fromScale(f, 1)
        knob.Position = UDim2.fromScale(f, 0.5)
    end, 14)
    local gm = S:Motor(0, function(g)
        knob.Size = UDim2.fromOffset(18 + 6 * g, 18 + 6 * g)
        knobRing.Transparency = 0.5 - 0.5 * g
        knobRing.Color = Theme.Accent
    end, 12)
    S:OnTheme(function() gm.apply(gm.x) end)
    valBox.Text = prefix .. tostring(E.Value) .. suffix
    E:_Reserve(right)

    function E:SetValue(v, silent)
        v = tonumber(v)
        if not v or v ~= v then return end
        v = fix(v)
        local changed = v ~= self.Value
        self.Value = v
        valBox.Text = prefix .. tostring(v) .. suffix
        fm.Set(frac(v))
        if changed and not silent then self:_Fire(v) end
    end

    DragValue(S, hit, function(pos, first)
        if first then gm.Set(1) end
        local f = math.clamp((pos.X - rail.AbsolutePosition.X) / math.max(rail.AbsoluteSize.X, 1), 0, 1)
        E:SetValue(min + (max - min) * f)
    end, function() gm.Set(0) end, function() return not E.Disabled end)
    S:Connect(valBox.Focused, function() valBox.Text = tostring(E.Value) end)
    S:Connect(valBox.FocusLost, function()
        local n = tonumber(valBox.Text)
        if n and not E.Disabled then E:SetValue(n) end
        valBox.Text = prefix .. tostring(E.Value) .. suffix
    end)
    return finish(E, idx, opts)
end

function Container:AddInput(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Input", opts.Description, { reserve = 190, hover = true })
    local S = E.S
    E.Type, E.Callback, E.Value = "Input", opts.Callback, tostring(opts.Default or "")
    E.Numeric, E.Finished, E.Validate = opts.Numeric == true, opts.Finished == true, opts.Validate
    local maxLen = tonumber(opts.MaxLength)

    local field = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.new(0.4, 0, 0, 32), Parent = E.Frame,
        ThemeTag = { BackgroundColor3 = "Surface2" },
    }, { Corner(10), SizeLimit(130, 210) })
    local fStroke = Stroke("Stroke", 0.3)
    fStroke.Parent = field
    local tb = New("TextBox", {
        Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, Text = E.Value, PlaceholderText = opts.Placeholder or "",
        ClipsDescendants = true, ClearTextOnFocus = opts.ClearTextOnFocus == true, Parent = field,
        ThemeTag = { TextColor3 = "Text", PlaceholderColor3 = "SubText" },
    })
    local focus = S:Motor(0, function(t)
        fStroke.Color = Theme.Stroke:Lerp(Theme.Accent, t)
        fStroke.Transparency = 0.3 - 0.3 * t
        fStroke.Thickness = 1 + t
    end, 10)
    local bad = S:Motor(0, function(t)
        if t > 0.01 then fStroke.Color = Theme.Stroke:Lerp(Theme.Error, t) end
    end, 12)
    S:OnTheme(function() focus.apply(focus.x) end)
    E:_Reserve(field)

    local setting = false
    local function accept(v)
        if E.Validate then
            local ok, res = pcall(E.Validate, v)
            if not ok or res == false then
                bad.Set(1, true)
                bad.Set(0)
                return false
            end
        end
        return true
    end
    function E:SetValue(v, silent)
        v = tostring(v == nil and "" or v)
        if maxLen then v = v:sub(1, maxLen) end
        setting = true
        tb.Text = v
        setting = false
        self.Value = v
        if not silent then self:_Fire(v) end
    end
    S:Connect(tb:GetPropertyChangedSignal("Text"), function()
        if setting then return end
        if E.Disabled then
            setting = true
            tb.Text = E.Value
            setting = false
            return
        end
        local t = tb.Text
        if E.Numeric then
            local cleaned = t:gsub("[^%d%.%-]", "")
            if cleaned ~= t then t = cleaned end
        end
        if maxLen and #t > maxLen then t = t:sub(1, maxLen) end
        if t ~= tb.Text then
            setting = true
            tb.Text = t
            setting = false
        end
        if accept(t) then
            E.Value = t
            if not E.Finished then E:_Fire(t) end
        end
    end)
    S:Connect(tb.Focused, function() focus.Set(1) end)
    S:Connect(tb.FocusLost, function(enter)
        focus.Set(0)
        if E.Finished and enter and not E.Disabled then E:_Fire(E.Value) end
    end)
    return finish(E, idx, opts)
end

function Container:AddDropdown(a, b)
    local idx, opts = parseArgs(a, b)
    local multi = opts.Multi == true
    local values = {}
    for _, v in ipairs(opts.Values or {}) do values[#values + 1] = tostring(v) end

    local E = NewElement(self, opts.Title or "Dropdown", opts.Description, { reserve = 200, hover = true })
    local S = E.S
    E.Type, E.Callback, E.Multi, E.Values, E.AllowNull = "Dropdown", opts.Callback, multi, values, opts.AllowNull == true
    E.Value = multi and {} or nil
    local maxVisible = math.max(2, tonumber(opts.MaxVisible) or 6)
    local placeholder = opts.Placeholder or "—"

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

    local box = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.new(0.4, 0, 0, 32), Parent = E.Frame,
        ThemeTag = { BackgroundColor3 = "Surface2" },
    }, { Corner(9), Stroke("Stroke", 0.35), SizeLimit(130, 210) })
    local shown = Label({
        Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(12, 0), TextSize = 12, FontFace = F_MED,
        TextTruncate = Enum.TextTruncate.AtEnd, Parent = box,
    })
    local chev = New("ImageLabel", {
        Image = Library:GetIcon("chevron-down") or "", Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(1, -16, 0.5, 0), Parent = box, ThemeTag = { ImageColor3 = "Accent" },
    })
    E:_Reserve(box)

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
    local optScope = NewScope()
    local isOpen = false
    local token = 0
    local canvasConn = nil

    local function isSel(v)
        if multi then return E.Value[v] == true end
        return E.Value == v
    end
    local function refreshDisplay()
        if multi then
            local out = {}
            for i = 1, #values do
                if E.Value[values[i]] then out[#out + 1] = values[i] end
            end
            shown.Text = #out > 0 and table.concat(out, ", ") or placeholder
        else
            shown.Text = E.Value or placeholder
        end
    end
    local function paintAll() for v, o in pairs(buttons) do o.setSel(isSel(v)) end end
    local function visibleCount()
        local n = 0
        for _, o in pairs(buttons) do if o.Btn.Visible then n = n + 1 end end
        return n
    end
    local function holderHeight() return math.max(math.min(visibleCount(), maxVisible) * 37 + 12 + searchH, 52) end

    local function closeList()
        if not isOpen then return end
        isOpen = false
        token = token + 1
        local my = token
        Hub.outside[E] = nil
        if canvasConn then canvasConn:Disconnect() canvasConn = nil end
        Tween(chev, 0.25, { Rotation = 0 })
        Tween(holder, 0.18, { Size = UDim2.fromOffset(holder.Size.X.Offset, 0) })
        task.delay(0.2, function() if my == token and holder.Parent then holder.Visible = false end end)
    end
    local function openList()
        if E.Disabled then return end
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
        Hub.outside[E] = function(pos)
            if not inside(holder, pos) and not inside(E.Frame, pos) then closeList() end
        end
        canvasConn = self.Page:GetPropertyChangedSignal("CanvasPosition"):Connect(closeList)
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
        optScope:Destroy()
        optScope = NewScope()
        for _, o in pairs(buttons) do o.Btn:Destroy() end
        buttons = {}
        for i = 1, #values do
            local v = values[i]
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
            local hov = 0
            local sm = optScope:Motor(0, function(t)
                markFill.BackgroundTransparency = 1 - t
                tick.ImageTransparency = 1 - t
                btn.BackgroundTransparency = 1 - (0.12 * t + 0.07 * hov)
                lbl.TextColor3 = Theme.Text:Lerp(Theme.Accent, t * 0.8)
            end, 10)
            optScope:OnTheme(function() sm.apply(sm.x) end)
            local o = { Btn = btn }
            function o.setSel(s) sm.Set(s and 1 or 0) end
            optScope:Connect(btn.MouseEnter, function() if not lastWasTouch() then hov = 1; sm.apply(sm.x) end end)
            optScope:Connect(btn.MouseLeave, function() hov = 0; sm.apply(sm.x) end)
            optScope:Connect(btn.MouseButton1Click, function() choose(v) end)
            buttons[v] = o
            sm.Set(isSel(v) and 1 or 0, true)
        end
        refreshDisplay()
    end
    build()

    if search then
        S:Connect(search:GetPropertyChangedSignal("Text"), function()
            local q = search.Text:lower()
            for v, o in pairs(buttons) do o.Btn.Visible = q == "" or v:lower():find(q, 1, true) ~= nil end
            if isOpen then Tween(holder, 0.15, { Size = UDim2.fromOffset(holder.Size.X.Offset, holderHeight()) }) end
        end)
    end
    S:Connect(E.Frame.MouseButton1Click, function()
        if isOpen then closeList() else openList() end
    end)

    function E:GetActiveValues()
        if multi then
            local out = {}
            for i = 1, #values do if self.Value[values[i]] then out[#out + 1] = values[i] end end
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
        for _, v in ipairs(newValues or {}) do values[#values + 1] = tostring(v) end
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
        closeList()
        W._closers[E] = nil
        Hub.outside[E] = nil
        if canvasConn then canvasConn:Disconnect() canvasConn = nil end
        optScope:Destroy()
        holder:Destroy()
    end
    return finish(E, idx, opts)
end
Container.AddMultiDropdown = function(self, a, b)
    local idx, opts = parseArgs(a, b)
    opts.Multi = true
    if idx then return self:AddDropdown(idx, opts) end
    return self:AddDropdown(opts)
end

local KeyModes = { "Toggle", "Hold", "Always" }

local function inputKeyName(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then return input.KeyCode.Name end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then return "MouseRight" end
    if input.UserInputType == Enum.UserInputType.MouseButton3 then return "MouseMiddle" end
    return nil
end

local function validKeyName(k)
    if type(k) ~= "string" then return false end
    if k == "None" or k == "MouseRight" or k == "MouseMiddle" then return true end
    return Enum.KeyCode[k] ~= nil
end

function Container:AddKeybind(a, b)
    local idx, opts = parseArgs(a, b)
    local showMode = opts.ModeSelector ~= false
    local E = NewElement(self, opts.Title or "Keybind", opts.Description, { reserve = showMode and 214 or 150, hover = true })
    local S = E.S
    local def = opts.Default
    if typeof(def) == "EnumItem" then def = def.Name end
    if not validKeyName(def) then def = "None" end
    E.Type, E.Callback, E.ChangedCallback = "Keybind", opts.Callback, opts.ChangedCallback
    E.Value = def
    E.Mode = table.find(KeyModes, opts.Mode) and opts.Mode or "Toggle"
    E.Toggled = false
    E._clicks = {}
    local blacklist = {}
    for _, k in ipairs(opts.Blacklist or {}) do blacklist[typeof(k) == "EnumItem" and k.Name or tostring(k)] = true end
    local allowMouse = opts.AllowMouse ~= false

    local right = New("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.new(0, 0, 0, 32), AutomaticSize = Enum.AutomaticSize.X, Parent = E.Frame,
    }, { List(8, { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Right }) })
    local modeBtn = New("TextButton", {
        Size = UDim2.new(0, 0, 0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 0.8, TextSize = 10,
        FontFace = F_BOLD, LayoutOrder = 1, Visible = showMode, Parent = right,
        ThemeTag = { TextColor3 = "Accent", BackgroundColor3 = "Accent" },
    }, { Corner(11), Pad(10, 0, 10, 0) })
    local cap = New("TextButton", {
        Size = UDim2.new(0, 0, 0, 32), AutomaticSize = Enum.AutomaticSize.X, TextSize = 12, FontFace = F_BOLD, LayoutOrder = 2, Parent = right,
        ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Text" },
    }, { Corner(9), Stroke("Stroke", 0.2), Pad(14, 0, 14, 3), New("UISizeConstraint", { MinSize = Vector2.new(56, 0) }) })
    local lip = New("Frame", { Size = UDim2.new(1, 0, 0, 3), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Parent = cap, ThemeTag = { BackgroundColor3 = "Stroke" } }, { Corner(2) })
    E:_Reserve(right)

    local listening = false
    local glow = S:Motor(0, function(t)
        lip.BackgroundColor3 = Theme.Stroke:Lerp(Theme.Accent, t)
        cap.TextColor3 = Theme.Text:Lerp(Theme.Accent, t)
    end, 10)
    S:OnTheme(function() glow.apply(glow.x) end)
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
        self._clicks[#self._clicks + 1] = fn
        return self
    end
    function E:SetValue(key, mode, silent)
        if typeof(key) == "EnumItem" then key = key.Name end
        if key == nil then key = "None" end
        if not validKeyName(key) then return end
        self.Value = key
        if mode and table.find(KeyModes, mode) then self.Mode = mode end
        self.Toggled = false
        render()
        if not silent then
            SafeCallback(self.ChangedCallback, self.Value)
            for i = 1, #self._listeners do SafeCallback(self._listeners[i], self.Value) end
            local hook = Library._onOptionChanged
            if hook then hook(self) end
        end
    end
    local function press(state)
        SafeCallback(E.Callback, state)
        for i = 1, #E._clicks do SafeCallback(E._clicks[i], state) end
    end

    function E:_OnBegan(input, gp)
        if self._destroyed then return end
        if listening then
            local name = inputKeyName(input)
            if name and (allowMouse or input.UserInputType == Enum.UserInputType.Keyboard) then
                listening = false
                task.defer(function() if Library.Window then Library.Window._listening = false end end)
                if name == "Escape" then render()
                elseif name == "Backspace" then self:SetValue("None")
                elseif blacklist[name] then render()
                else self:SetValue(name) end
            end
            return
        end
        if gp or self.Disabled or self.Value == "None" then return end
        if inputKeyName(input) == self.Value then
            if self.Mode == "Toggle" then
                self.Toggled = not self.Toggled
                press(self.Toggled)
            elseif self.Mode == "Hold" then
                self.Toggled = true
                press(true)
            else
                press(true)
            end
        end
    end
    function E:_OnEnded(input)
        if self._destroyed then return end
        if self.Mode == "Hold" and self.Toggled and inputKeyName(input) == self.Value then
            self.Toggled = false
            press(false)
        end
    end
    Hub.keybinds[E] = true
    S:Cleanup(function() Hub.keybinds[E] = nil end)

    S:Connect(cap.MouseButton1Click, function()
        if listening or E.Disabled then return end
        listening = true
        Library.Window._listening = true
        render()
    end)
    S:Connect(modeBtn.MouseButton1Click, function()
        if E.Disabled then return end
        local i = table.find(KeyModes, E.Mode) or 1
        E.Mode = KeyModes[(i % #KeyModes) + 1]
        E.Toggled = false
        render()
        SafeCallback(E.ChangedCallback, E.Value)
    end)
    E._onDestroy = function()
        if listening and Library.Window then Library.Window._listening = false end
    end
    return finish(E, idx, opts)
end

function Library:_CreateDialog(title, width)
    local W = Library.Window
    assert(W, "Cần CreateWindow trước")
    local d = { Count = 0, _btns = {}, S = NewScope() }
    local S = d.S
    d.Tint = New("TextButton", { Name = "DialogTint", Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 1, ZIndex = 60, Parent = W.Body })
    local tint = S:Motor(1, function(t) d.Tint.BackgroundTransparency = t end, 8)
    local scale = New("UIScale", { Scale = 0.9 })
    local sm = S:Motor(0.9, function(s) scale.Scale = s end, 8, 0.7)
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
        if primary then
            btn.TextTransparency = 1
            New("TextLabel", {
                Text = tostring(text), TextSize = 13, FontFace = F_SEMI, TextColor3 = WHITE, Size = UDim2.fromScale(1, 1),
                TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2, Parent = btn,
            })
        end
        local hm = S:Motor(0, function(t)
            if not primary then fill.BackgroundTransparency = 1 - 0.18 * t else fill.BackgroundTransparency = 0.12 * t end
        end, 12)
        S:Connect(btn.MouseEnter, function() if not lastWasTouch() then hm.Set(1) end end)
        S:Connect(btn.MouseLeave, function() hm.Set(0) end)
        S:Connect(btn.MouseButton1Click, function() if callback then callback() end end)
        self._btns[#self._btns + 1] = btn
        for i = 1, #self._btns do
            self._btns[i].Size = UDim2.new(1 / self.Count, -(8 * (self.Count - 1)) / self.Count, 1, 0)
        end
        return btn
    end
    function d:Open()
        Library.DialogOpen = true
        tint.Set(0.45)
        sm.Set(1)
    end
    function d:Close()
        if self._closed then return end
        self._closed = true
        Library.DialogOpen = false
        tint.Set(1)
        sm.Set(0.9)
        task.delay(0.25, function()
            S:Destroy()
            if self.Tint then self.Tint:Destroy() end
        end)
    end
    return d
end

local DefaultPresets = {
    C(255, 255, 255), C(248, 91, 91), C(251, 146, 60), C(251, 191, 36), C(52, 211, 153), C(45, 212, 191),
    C(59, 130, 246), C(129, 140, 248), C(167, 139, 250), C(244, 114, 182), C(15, 23, 42), C(148, 163, 184),
}

function Container:AddColorpicker(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Colorpicker", opts.Description, { reserve = 74, hover = true })
    local S = E.S
    E.Type, E.Callback = "Colorpicker", opts.Callback
    E.Value = typeof(opts.Default) == "Color3" and opts.Default or C(45, 212, 191)
    E.HasTransparency = opts.Transparency ~= nil
    E.Transparency = math.clamp(tonumber(opts.Transparency) or 0, 0, 1)
    local presets = {}
    for _, c in ipairs(opts.Presets or DefaultPresets) do
        if typeof(c) == "Color3" then presets[#presets + 1] = c end
    end

    local ring = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(34, 34), Parent = E.Frame,
        ThemeTag = { BackgroundColor3 = "Surface2" },
    }, { Corner(17), Stroke("Stroke", 0.2) })
    local swatch = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(24, 24),
        BackgroundColor3 = E.Value, BackgroundTransparency = E.Transparency, Parent = ring,
    }, { Corner(12) })
    E:_Reserve(ring)

    function E:SetValueRGB(c, t, silent)
        if typeof(c) ~= "Color3" then return end
        self.Value = c
        if t ~= nil then self.Transparency = math.clamp(tonumber(t) or 0, 0, 1) end
        swatch.BackgroundColor3 = c
        swatch.BackgroundTransparency = self.Transparency
        if not silent then self:_Fire(c, self.Transparency) end
    end
    function E:SetValue(v, t, silent)
        if typeof(v) == "table" then v = Color3.fromHSV(v[1] or 0, v[2] or 0, v[3] or 1) end
        if typeof(v) == "Color3" then self:SetValueRGB(v, t, silent) end
    end

    local function openPicker()
        if Library.DialogOpen or E.Disabled then return end
        local d = Library:_CreateDialog(opts.Title or "Colorpicker", 340)
        local PS = NewScope()
        local startColor, startTrans = E.Value, E.Transparency
        local h, s, v = E.Value:ToHSV()
        local trans = E.Transparency
        local yHue, yTrans = 160, 192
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

        local pre = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, yPre), Size = UDim2.new(1, 0, 0, 24), Parent = holder }, {
            List(5, { FillDirection = Enum.FillDirection.Horizontal }),
        })
        for i = 1, math.min(#presets, 12) do
            local pc = presets[i]
            local dot = New("TextButton", { Size = UDim2.fromOffset(19, 19), BackgroundColor3 = pc, LayoutOrder = i, Parent = pre }, { Corner(10), Stroke("Stroke", 0.2) })
            PS:Connect(dot.MouseButton1Click, function()
                h, s, v = pc:ToHSV()
                render()
            end)
        end

        DragValue(PS, map, function(p)
            s = math.clamp((p.X - map.AbsolutePosition.X) / math.max(map.AbsoluteSize.X, 1), 0, 1)
            v = 1 - math.clamp((p.Y - map.AbsolutePosition.Y) / math.max(map.AbsoluteSize.Y, 1), 0, 1)
            render()
        end)
        DragValue(PS, hueBar, function(p)
            h = math.clamp((p.X - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 1)
            render()
        end)
        if transBar then
            DragValue(PS, transBar, function(p)
                trans = math.clamp((p.X - transBar.AbsolutePosition.X) / math.max(transBar.AbsoluteSize.X, 1), 0, 1)
                render()
            end)
        end
        PS:Connect(hexBox.FocusLost, function()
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
        PS:Connect(rBox.FocusLost, rgbChanged)
        PS:Connect(gBox.FocusLost, rgbChanged)
        PS:Connect(bBox.FocusLost, rgbChanged)

        local function finishPicker()
            PS:Destroy()
            d:Close()
        end
        d:Button(Library.Strings.Cancel, function()
            E:SetValueRGB(startColor, startTrans)
            finishPicker()
        end)
        d:Button(Library.Strings.Done, finishPicker, true)
        render()
        d:Open()
    end
    S:Connect(E.Frame.MouseButton1Click, openPicker)
    return finish(E, idx, opts)
end
Container.AddColorPicker = Container.AddColorpicker
Container.AddTextbox = Container.AddInput

function Container:AddProgressBar(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Progress", opts.Description, { reserve = 200, hover = false })
    local S = E.S
    E.Type, E.Value = "ProgressBar", math.clamp(tonumber(opts.Default) or 0, 0, 100)
    local right = New("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.new(0.4, 0, 0, 24), Parent = E.Frame,
    }, { SizeLimit(120, 240) })
    local pct = Label({
        Text = "", TextSize = 12, FontFace = F_BOLD, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(44, 20), Parent = right, ThemeTag = { TextColor3 = "Accent" },
    })
    local rail = New("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, -52, 0, 10), Parent = right,
        ThemeTag = { BackgroundColor3 = "Surface2" },
    }, { Corner(5), Stroke("Stroke", 0.4) })
    local fill = New("Frame", { Size = UDim2.fromScale(0, 1), Parent = rail }, { Corner(5), Grad("AccentGradient", 0) })
    local pm = S:Motor(E.Value, function(p)
        fill.Size = UDim2.fromScale(math.clamp(p / 100, 0, 1), 1)
        pct.Text = math.floor(p + 0.5) .. "%"
    end, 6)
    E:_Reserve(right)
    function E:SetValue(v)
        self.Value = math.clamp(tonumber(v) or 0, 0, 100)
        pm.Set(self.Value)
    end
    return finish(E, idx, opts)
end

local Notifs = {}

function Library:Notify(cfg)
    local holder = Library.NotifHolder
    if not holder or Library.Unloaded then return end
    cfg = cfg or {}
    local kind = cfg.Type or "Info"
    local colorKey = ({ Info = "Accent", Success = "Success", Warning = "Warning", Error = "Error" })[kind] or "Accent"
    local iconName = ({ Info = "info", Success = "check", Warning = "alert-triangle", Error = "x" })[kind] or "info"

    if #Notifs >= 5 then
        local oldest = table.remove(Notifs, 1)
        if oldest then oldest() end
    end

    local S = NewScope()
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

    local slide = S:Motor(360, function(x) inner.Position = UDim2.fromOffset(x, 0) end, 5, 0.75)
    slide.Set(0)
    local closed = false
    local function close()
        if closed then return end
        closed = true
        local i = table.find(Notifs, close)
        if i then table.remove(Notifs, i) end
        slide.Set(360)
        task.delay(0.45, function()
            S:Destroy()
            outer:Destroy()
        end)
    end
    Notifs[#Notifs + 1] = close
    S:Connect(closeBtn.MouseButton1Click, close)
    if cfg.Duration then
        Tween(fill, cfg.Duration, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
        task.delay(cfg.Duration, close)
    else
        bar.Visible = false
    end
    return { Close = close }
end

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

local function lowQualityDevice()
    local ok, q = pcall(function()
        return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
    end)
    return ok and type(q) == "number" and q >= 1 and q <= 3
end

function Library:CreateWindow(cfg)
    cfg = cfg or {}
    assert(cfg.Title, "Window - Missing Title")
    if Library.Window then
        warn("[RenXUI] Chỉ được tạo 1 window. Gọi Library:Destroy() trước khi tạo lại.")
        return Library.Window
    end

    Library.Unloaded = false
    HubStart()
    Library.MinimizeKey = cfg.MinimizeKey or Library.MinimizeKey
    Library:SetTheme(cfg.Theme or "Aurora", true)
    if cfg.Transparency ~= nil then Library.Alpha = math.clamp(tonumber(cfg.Transparency) or 0, 0, 0.7) end
    if cfg.Ambient ~= nil then Library.Ambient = cfg.Ambient == true end
    local perfCfg = cfg.PerformanceMode
    if perfCfg == nil then perfCfg = "Auto" end
    Library.PerformanceSetting = perfCfg
    Library.Performance = perfCfg == true or (perfCfg == "Auto" and lowQualityDevice())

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
    local old = parentGui:FindFirstChild("RenXUI")
    if old then old:Destroy() end
    local gui = New("ScreenGui", { Name = "RenXUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999, Parent = parentGui })

    local W = setmetatable({
        Gui = gui, Tabs = {}, TabCount = 0, Size = size, Minimized = false, Maximized = false, Hidden = false,
        _closers = {}, _listening = false, _searchText = "", S = NewScope(), _cfg = cfg, _hasSub = cfg.SubTitle ~= nil,
    }, Window)
    local S = W.S

    W.Root = New("Frame", {
        Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromOffset(size.X, size.Y),
        Position = UDim2.new(0.5, -size.X / 2, 0.5, -size.Y / 2), Parent = gui,
    })
    local root = W.Root
    W._shadows = {}
    for _, L in ipairs({ { 4, 0.84 }, { 10, 0.91 }, { 18, 0.95 }, { 28, 0.97 } }) do
        W._shadows[#W._shadows + 1] = New("Frame", {
            Size = UDim2.new(1, L[1] * 2, 1, L[1] * 2), Position = UDim2.new(0, -L[1], 0, -L[1] + 8),
            BackgroundColor3 = BLACK, BackgroundTransparency = L[2], Parent = root,
        }, { Corner(20 + L[1]) })
    end

    W.Body = New("Frame", {
        Name = "Body", Size = UDim2.fromScale(1, 1), ClipsDescendants = true, BackgroundTransparency = Library.Alpha, Parent = root,
    }, { Corner(20), Grad("BgGradient", 135) })
    local body = W.Body
    W._rimGrad = New("UIGradient", { Rotation = 45, ThemeTag = { Color = "AccentGradient" } })
    New("UIStroke", { Thickness = 1.5, Transparency = 0.25, Color = WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = body }, { W._rimGrad })

    W._blob1 = blob(body, "Accent", 340)
    W._blob2 = blob(body, "Accent2", 380)
    W._blob1.Position = UDim2.fromScale(0.12, 0.18)
    W._blob2.Position = UDim2.fromScale(0.88, 0.85)

W.Header = New("Frame", { Name = "Header", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, headH), Parent = body })
    local logo = New("Frame", { Size = UDim2.fromOffset(32, 32), Position = UDim2.new(0, 14, 0.5, -16), Parent = W.Header }, { Corner(10), Grad("AccentGradient", 45) })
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
        Size = UDim2.new(1, -176, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd, Parent = W.Header,
    })
    W.SubTitleLabel = Label({
        Text = cfg.SubTitle or "", TextSize = 10, Position = UDim2.new(0, 56, 0, 27), Size = UDim2.new(1, -176, 0, 14),
        TextTruncate = Enum.TextTruncate.AtEnd, Visible = cfg.SubTitle ~= nil, Parent = W.Header, ThemeTag = { TextColor3 = "SubText" },
    })
    New("Frame", { Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), Parent = W.Header }, {
        New("UIGradient", {
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.45), NumberSequenceKeypoint.new(1, 1) }),
            ThemeTag = { Color = "AccentGradient" },
        }),
    })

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
        local hm = S:Motor(0, function(t)
            btn.BackgroundTransparency = 1 - 0.85 * t
            img.ImageColor3 = Theme.SubText:Lerp(danger and Theme.Error or Theme.Accent, t)
        end, 12)
        S:OnTheme(function() hm.apply(hm.x) end)
        S:Connect(btn.MouseEnter, function() if not lastWasTouch() then hm.Set(1) end end)
        S:Connect(btn.MouseLeave, function() hm.Set(0) end)
        S:Connect(btn.MouseButton1Click, function() hm.Set(0); cb() end)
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

W.Dock = New("Frame", {
        Name = "Dock", Position = UDim2.fromOffset(10, headH + 8), Size = UDim2.new(0, railW, 1, -(headH + 18)), Parent = body,
        BackgroundTransparency = 0.2, ThemeTag = { BackgroundColor3 = "Surface" },
    }, { Corner(18), Stroke("Stroke", 0.35) })
    W.Rail = New("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = W.Dock,
    }, { List(8, { HorizontalAlignment = Enum.HorizontalAlignment.Center }), Pad(0, 8, 0, 8) })

W._cx = railW + 24
    W.TabTitle = Label({
        Text = "", TextSize = Library.Compact and 18 or 22, FontFace = F_BOLD, Position = UDim2.fromOffset(W._cx, headH + 8),
        Size = UDim2.new(1, -(W._cx + 190), 0, 34), TextTruncate = Enum.TextTruncate.AtEnd, Parent = body,
    })
    W._searchWrap = New("Frame", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, headH + 10), Size = UDim2.fromOffset(150, 30), Parent = body,
        ThemeTag = { BackgroundColor3 = "Surface2" },
    }, { Corner(15), Stroke("Stroke", 0.35) })
    New("ImageLabel", {
        Image = Library:GetIcon("search") or "", Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 11, 0.5, 0), Parent = W._searchWrap, ThemeTag = { ImageColor3 = "SubText" },
    })
    local searchBox = New("TextBox", {
        Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(31, 0), BackgroundTransparency = 1, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, PlaceholderText = Library.Strings.SearchAll, Parent = W._searchWrap,
        ThemeTag = { TextColor3 = "Text", PlaceholderColor3 = "SubText" },
    })
    S:Connect(searchBox:GetPropertyChangedSignal("Text"), function()
        W._searchText = searchBox.Text
        W:_ApplySearch()
    end)
    W.Containers = New("Frame", {
        Name = "Containers", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(W._cx, headH + 48),
        Size = UDim2.new(1, -(W._cx + 14), 1, -(headH + 58)), Parent = body,
    })
    W._pageMotor = S:Motor(0, function(y)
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

    local nw = math.min(330, vp.X - 20)
    Library.NotifHolder = New("Frame", {
        Name = "Notifications", BackgroundTransparency = 1, Size = UDim2.new(0, nw, 1, -20),
        Position = UDim2.new(1, -(nw + 10), 0, 10), Parent = gui,
    }, { List(8, { VerticalAlignment = Enum.VerticalAlignment.Bottom }) })

do
        local dStart, startPos
        PointerDrag(S, W.Header, function(pos)
            dStart, startPos = pos, root.Position
        end, function(pos)
            local delta = pos - dStart
            root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end, function()
            W:CloseOverlays()
            W:_StateChanged()
        end, function() return not W.Maximized end)
    end

do
        local rStart, startSize
        PointerDrag(S, W.Grip, function(pos)
            rStart, startSize = pos, W.Size
        end, function(pos)
            local d = pos - rStart
            local v = gui.AbsoluteSize
            local w = math.clamp(startSize.X + d.X, minV.X, math.max(minV.X, v.X - 16))
            local h = math.clamp(startSize.Y + d.Y, minV.Y, math.max(minV.Y, v.Y - 16))
            W.Size = Vector2.new(w, h)
            root.Size = UDim2.fromOffset(w, h)
            W:_Layout()
        end, function()
            W:CloseOverlays()
            W:_StateChanged()
        end, function() return not W.Minimized and not W.Maximized end)
    end

S:Connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function() W:_Fit() end)

    W:_Layout()
    W:_ApplyPerf()
    Library.Window = W
    genv.RenXUI = Library
    applyBlur()

if perfCfg == "Auto" and not Library.Performance then
        task.delay(2.5, function()
            if Library.Unloaded or Library.Window ~= W then return end
            local acc, n = 0, 0
            local conn
            conn = RunService.Heartbeat:Connect(function(dt)
                acc, n = acc + dt, n + 1
                if n >= 90 or W.Destroyed then
                    conn:Disconnect()
                    if not W.Destroyed and Library.PerformanceSetting == "Auto" and n > 0 and (acc / n) > 1 / 36 then
                        Library:SetPerformanceMode(true)
                        Library.PerformanceSetting = "Auto"
                        Library:Notify({ Title = "Performance Mode", Content = "Thiết bị hơi yếu nên đã tự giảm hiệu ứng để mượt hơn.", Duration = 5, Type = "Info" })
                    end
                end
            end)
        end)
    end
    return W
end

function Window:_Layout()
    local w = self.Size.X
    local sw = math.clamp(math.floor(w * 0.27), 104, 180)
    self._searchWrap.Size = UDim2.fromOffset(sw, 30)
    self.TabTitle.Size = UDim2.new(1, -(self._cx + sw + 30), 0, 34)
    self.SubTitleLabel.Visible = self._hasSub and w >= 480
end

function Window:_Fit()
    if self.Destroyed then return end
    local vp = self.Gui.AbsoluteSize
    if vp.X < 50 or vp.Y < 50 then return end
    if self.Maximized then
        self.Size = Vector2.new(vp.X - 16, vp.Y - 16)
        self.Root.Size = UDim2.fromOffset(self.Size.X, self.Size.Y)
        self.Root.Position = UDim2.fromOffset(8, 8)
    else
        local minX, minY = math.min(380, vp.X - 16), math.min(260, vp.Y - 16)
        local w = math.clamp(self.Size.X, minX, math.max(minX, vp.X - 16))
        local h = math.clamp(self.Size.Y, minY, math.max(minY, vp.Y - 16))
        self.Size = Vector2.new(w, h)
        local rh = self.Minimized and self.Header.AbsoluteSize.Y or h
        local p = self.Root.Position
        local x = p.X.Scale * vp.X + p.X.Offset
        local y = p.Y.Scale * vp.Y + p.Y.Offset
        x = math.clamp(x, 8, math.max(8, vp.X - w - 8))
        y = math.clamp(y, 8, math.max(8, vp.Y - rh - 8))
        self.Root.Size = UDim2.fromOffset(w, rh)
        self.Root.Position = UDim2.fromOffset(x, y)
    end
    self:_Layout()
end

function Window:_StateChanged()
    local cb = self.OnStateChanged
    if cb then pcall(cb, self) end
end

function Window:_ApplyPerf()
    local p = Library.Performance
    for i = 1, #self._shadows do self._shadows[i].Visible = not p or i == 1 end
    self:_UpdateAmbient()
end

function Window:_UpdateAmbient()
    local fx = Library.Ambient and not Library.Performance
    self._blob1.Visible, self._blob2.Visible = fx, fx
    local want = fx and not self.Hidden and not self.Minimized and not self.Destroyed
    if want and not self._ambConn then
        local acc = 0
        local b1, b2, rim = self._blob1, self._blob2, self._rimGrad
        self._ambConn = RunService.Heartbeat:Connect(function(dt)
            acc = acc + dt
            if acc < 0.04 then return end
            acc = 0
            local t = os.clock()
            b1.Position = UDim2.new(0.12 + 0.1 * math.sin(t * 0.35), 0, 0.18 + 0.12 * math.cos(t * 0.27), 0)
            b2.Position = UDim2.new(0.88 + 0.08 * math.cos(t * 0.31), 0, 0.85 + 0.1 * math.sin(t * 0.23), 0)
            rim.Rotation = (t * 28) % 360
        end)
    elseif not want and self._ambConn then
        self._ambConn:Disconnect()
        self._ambConn = nil
        if not fx then self._rimGrad.Rotation = 45 end
    end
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
    self:_UpdateAmbient()
    applyBlur()
end

function Window:SetTitle(t) self.TitleLabel.Text = tostring(t) end
function Window:SetSubTitle(t)
    self._hasSub = (t or "") ~= ""
    self.SubTitleLabel.Text = tostring(t or "")
    self:_Layout()
end

function Window:_ApplySearch()
    local tab = self.SelectedTab
    if not tab then return end
    local q = self._searchText:lower()
    local all = tab._all
    for i = 1, #all do
        local item = all[i]
        if item.Frame and item.Frame.Parent then
            item.Frame.Visible = (q == "" or item.Name:lower():find(q, 1, true) ~= nil) and not item.Hidden
        end
    end
    local secs = tab._sections
    for i = 1, #secs do
        local sec = secs[i]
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
            if self.Minimized and not self.Destroyed then
                self.Dock.Visible, self.TabTitle.Visible, self.Containers.Visible, self._searchWrap.Visible = false, false, false, false
            end
        end)
    else
        self.Dock.Visible, self.TabTitle.Visible, self.Containers.Visible, self._searchWrap.Visible = true, true, true, true
        self.Grip.Visible = not self.Maximized
        Tween(self.Root, 0.3, { Size = UDim2.fromOffset(self.Size.X, self.Size.Y) })
    end
    self:_UpdateAmbient()
    self:_StateChanged()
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
    self:_Layout()
    self:_StateChanged()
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

function Window:GetState()
    local vp = self.Gui.AbsoluteSize
    local size, pos = self.Size, self.Root.Position
    if self.Maximized and self._restore then size, pos = self._restore.size, self._restore.pos end
    return {
        x = pos.X.Scale * vp.X + pos.X.Offset, y = pos.Y.Scale * vp.Y + pos.Y.Offset,
        w = size.X, h = size.Y, max = self.Maximized, tab = self.SelectedTab and self.SelectedTab.Name or nil,
    }
end

function Window:SetState(st)
    if type(st) ~= "table" then return false end
    local function num(v) if type(v) == "number" and v == v and math.abs(v) < 100000 then return v end return nil end
    local w, h, x, y = num(st.w), num(st.h), num(st.x), num(st.y)
    if self.Maximized then self:Maximize(false) end
    if w and h then self.Size = Vector2.new(w, h) end
    if x and y then self.Root.Position = UDim2.fromOffset(x, y) end
    self.Root.Size = UDim2.fromOffset(self.Size.X, self.Size.Y)
    self:_Fit()
    if type(st.tab) == "string" then
        for _, t in ipairs(self.Tabs) do
            if t.Name == st.tab then self:SelectTab(t) break end
        end
    end
    if st.max == true then self:Maximize(true) end
    return true
end

function Window:GetTab(name)
    for _, t in ipairs(self.Tabs) do
        if t.Name == name then return t end
    end
    return nil
end

function Window:AddTab(cfg)
    if type(cfg) == "string" then cfg = { Title = cfg } end
    cfg = cfg or {}
    local W = self
    W.TabCount = W.TabCount + 1
    local index = #W.Tabs + 1
    local tab = setmetatable({
        Window = W, Index = index, Name = cfg.Title or "Tab", _order = 0, Selected = false, _all = {}, _sections = {}, _children = {}, S = NewScope(),
    }, Container)
    tab.Tab = tab
    local S = tab.S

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
    local act = 0
    local am = S:Motor(0, function(t)
        act = t
        local c01 = math.clamp(t, 0, 1)
        activeBg.BackgroundTransparency = 1 - c01
        glow.Transparency = 1 - 0.6 * c01
        glow.Color = Theme.Accent2
        local c = Theme.SubText:Lerp(WHITE, c01)
        if isImage then iconObj.ImageColor3 = c else iconObj.TextColor3 = c end
    end, 8, 0.7)
    local hm = S:Motor(0, function(t)
        hoverBg.BackgroundTransparency = 1 - 0.9 * t * (1 - math.clamp(act, 0, 1))
    end, 12)
    S:OnTheme(function() am.apply(am.x); hm.apply(hm.x) end)
    tab._setActive = function(v) am.Set(v and 1 or 0) end
    S:Connect(tab.Frame.MouseEnter, function()
        if lastWasTouch() then return end
        hm.Set(1)
        Tip.Show(tab.Frame, tab.Name, W.Body)
    end)
    S:Connect(tab.Frame.MouseLeave, function()
        hm.Set(0)
        Tip.Hide()
    end)
    S:Connect(tab.Frame.MouseButton1Click, function() W:SelectTab(tab) end)

    tab.Page = New("ScrollingFrame", {
        Name = tab.Name, Size = UDim2.fromScale(1, 1), Visible = false, ScrollBarThickness = Library.Compact and 3 or 2, ScrollBarImageTransparency = 0.4,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Parent = W.Containers,
        ThemeTag = { ScrollBarImageColor3 = "Accent" },
    }, { List(8), Pad(2, 2, 8, 12) })
    tab.Content = tab.Page

    function tab:Destroy()
        if self._destroyed then return end
        self._destroyed = true
        W:CloseOverlays()
        self:_DestroyChildren()
        self.S:Destroy()
        local was = W.SelectedTab == self
        local i = table.find(W.Tabs, self)
        if i then table.remove(W.Tabs, i) end
        for k, t in ipairs(W.Tabs) do
            t.Index = k
            t.Frame.LayoutOrder = k
        end
        self.Page:Destroy()
        self.Frame:Destroy()
        if was then
            W.SelectedTab = nil
            if #W.Tabs > 0 then W:SelectTab(W.Tabs[math.min(i or 1, #W.Tabs)]) else W.TabTitle.Text = "" end
        end
    end

    W.Tabs[index] = tab
    if index == 1 then W:SelectTab(tab) end
    return tab
end

function Window:SelectTab(t)
    local tab = type(t) == "number" and self.Tabs[t] or t
    if not tab or tab._destroyed or self.SelectedTab == tab then return end
    self:CloseOverlays()
    local prev = self.SelectedTab
    if prev and not prev._destroyed then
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
    self:_StateChanged()
end

local UnloadCallbacks = {}
function Library:OnUnload(fn) UnloadCallbacks[#UnloadCallbacks + 1] = fn end

function Library:Destroy()
    if Library.Unloaded then return end
    Library.Unloaded = true
    for _, fn in ipairs(UnloadCallbacks) do pcall(fn) end
    UnloadCallbacks = {}
    Library._onOptionChanged = nil

    local W = Library.Window
    if W then
        W.Destroyed = true
        if W._ambConn then W._ambConn:Disconnect() W._ambConn = nil end
        for _, tab in ipairs(table.clone(W.Tabs)) do pcall(function() tab:Destroy() end) end
        if W.Gui then W.Gui:Destroy() end
    end
    for s in pairs(AllScopes) do pcall(function() s:Destroy() end) end
    AllScopes = {}
    HubStop()

    if BlurFx then
        BlurFx:Destroy()
        BlurFx = nil
    end
    for _, close in ipairs(table.clone(Notifs)) do pcall(close) end
    Notifs = {}
    for i = 1, ActiveN do Active[i] = nil end
    ActiveN = 0
    if MotorConn then MotorConn:Disconnect() MotorConn = nil end
    ThemeFns = {}
    Registry = setmetatable({}, { __mode = "k" })
    PerfHide = setmetatable({}, { __mode = "k" })
    Stats.conns, Stats.motors, Stats.themeFns, Stats.scopes = 0, 0, 0, 0
    Tip.Frame, Tip.Label = nil, nil

    Library.Window = nil
    Library.NotifHolder = nil
    Library.Options = {}
    Library.DialogOpen = false
    if genv.RenXUI == Library then genv.RenXUI = nil end
end

local InterfaceManager = {
    Folder = "RenXUI",
    Settings = { Theme = "Aurora", Transparency = 8, Blur = false, Ambient = true, Performance = "Auto", MenuKeybind = "RightShift", Window = nil },
    RestoreWindow = true,
}

function InterfaceManager:SetLibrary(lib) self.Library = lib or Library end

function InterfaceManager:SetFolder(folder)
    self.Folder = folder
    if hasFS and FS.isfolder and FS.makefolder and not FS.isfolder(folder) then pcall(FS.makefolder, folder) end
    self:LoadSettings()
end

function InterfaceManager:Sanitize(data)
    local s, out = data, {}
    if type(s) ~= "table" then return out end
    if type(s.Theme) == "string" and Library.ThemeData[s.Theme] then out.Theme = s.Theme end
    if type(s.Transparency) == "number" and s.Transparency == s.Transparency then out.Transparency = math.clamp(s.Transparency, 0, 70) end
    if type(s.Blur) == "boolean" then out.Blur = s.Blur end
    if type(s.Ambient) == "boolean" then out.Ambient = s.Ambient end
    if s.Performance == "Auto" or type(s.Performance) == "boolean" then out.Performance = s.Performance end
    if type(s.MenuKeybind) == "string" and Enum.KeyCode[s.MenuKeybind] then out.MenuKeybind = s.MenuKeybind end
    if type(s.Window) == "table" then
        local w, ok = s.Window, true
        for _, k in ipairs({ "x", "y", "w", "h" }) do
            if type(w[k]) ~= "number" or w[k] ~= w[k] or math.abs(w[k]) > 100000 then ok = false end
        end
        if ok then out.Window = { x = w.x, y = w.y, w = w.w, h = w.h, max = w.max == true, tab = type(w.tab) == "string" and w.tab or nil } end
    end
    return out
end

function InterfaceManager:_Write()
    if not hasFS then return end
    pcall(function()
        if FS.isfolder and FS.makefolder and not FS.isfolder(self.Folder) then FS.makefolder(self.Folder) end
        FS.write(self.Folder .. "/interface.json", HttpService:JSONEncode(self.Settings))
    end)
end

function InterfaceManager:SaveSettings()
    self._token = (self._token or 0) + 1
    local my = self._token
    task.delay(0.6, function()
        if my == self._token and not Library.Unloaded then self:_Write() end
    end)
end

function InterfaceManager:LoadSettings()
    if not hasFS then return end
    local path = self.Folder .. "/interface.json"
    if not FS.isfile(path) then return end
    local ok, data = pcall(function() return HttpService:JSONDecode(FS.read(path)) end)
    if not ok then
        warn("[RenXUI] interface.json bị lỗi, dùng cài đặt mặc định.")
        return
    end
    for k, v in pairs(self:Sanitize(data)) do self.Settings[k] = v end
end

function InterfaceManager:BuildInterfaceSection(tab)
    local lib = self.Library or Library
    local s = self.Settings
    self:LoadSettings()
    lib:SetTheme(s.Theme)
    lib:SetAlpha((s.Transparency or 8) / 100)
    lib:SetBlur(s.Blur)
    lib:SetAmbient(s.Ambient)
    if s.Performance ~= nil and lib.PerformanceSetting ~= "Auto" or s.Performance == true then
        lib:SetPerformanceMode(s.Performance == true)
    end
    local key = Enum.KeyCode[s.MenuKeybind]
    if key then lib.MinimizeKey = key end

    local W = lib.Window
    if W then
        if self.RestoreWindow and s.Window then W:SetState(s.Window) end
        W.OnStateChanged = function(win)
            s.Window = win:GetState()
            self:SaveSettings()
        end
    end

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
    section:AddToggle("InterfacePerformance", {
        Title = "Performance Mode", Description = "Tắt hiệu ứng nặng, phù hợp máy yếu", Default = lib.Performance,
        Callback = function(v) lib:SetPerformanceMode(v); s.Performance = v; self:SaveSettings() end,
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

local SaveManager = { Folder = "RenXUI", Ignore = {}, _loading = false }

SaveManager.Parser = {
    Toggle = {
        Save = function(idx, o) return { type = "Toggle", idx = idx, value = o.Value } end,
        Check = function(o, d) return type(d.value) == "boolean" end,
        Load = function(idx, d) Library.Options[idx]:SetValue(d.value) end,
    },
    Slider = {
        Save = function(idx, o) return { type = "Slider", idx = idx, value = tostring(o.Value) } end,
        Check = function(o, d)
            local n = tonumber(d.value)
            return n ~= nil and n == n and math.abs(n) < 1e12
        end,
        Load = function(idx, d) Library.Options[idx]:SetValue(tonumber(d.value)) end,
    },
    Dropdown = {
        Save = function(idx, o) return { type = "Dropdown", idx = idx, value = o.Value, multi = o.Multi } end,
        Check = function(o, d)
            if o.Multi then
                if type(d.value) ~= "table" then return false end
                for k, v in pairs(d.value) do
                    if type(k) ~= "string" and type(k) ~= "number" then return false end
                    if type(v) ~= "boolean" and type(v) ~= "string" then return false end
                end
                return true
            end
            return d.value == nil or (type(d.value) == "string" and table.find(o.Values, d.value) ~= nil)
        end,
        Load = function(idx, d) Library.Options[idx]:SetValue(d.value) end,
    },
    Colorpicker = {
        Save = function(idx, o) return { type = "Colorpicker", idx = idx, value = toHex(o.Value), transparency = o.Transparency } end,
        Check = function(o, d)
            return fromHex(d.value) ~= nil and (d.transparency == nil or (type(d.transparency) == "number" and d.transparency == d.transparency))
        end,
        Load = function(idx, d) Library.Options[idx]:SetValueRGB(fromHex(d.value), d.transparency) end,
    },
    Keybind = {
        Save = function(idx, o) return { type = "Keybind", idx = idx, mode = o.Mode, key = o.Value } end,
        Check = function(o, d) return validKeyName(d.key) and (d.mode == nil or table.find(KeyModes, d.mode) ~= nil) end,
        Load = function(idx, d) Library.Options[idx]:SetValue(d.key, d.mode) end,
    },
    Input = {
        Save = function(idx, o) return { type = "Input", idx = idx, text = o.Value } end,
        Check = function(o, d) return type(d.text) == "string" and #d.text <= 2000 end,
        Load = function(idx, d) Library.Options[idx]:SetValue(d.text) end,
    },
}

function SaveManager:SetLibrary(lib) self.Library = lib or Library end
function SaveManager:SetIgnoreIndexes(list)
    for _, k in ipairs(list) do self.Ignore[k] = true end
end
function SaveManager:IgnoreThemeSettings()
    self:SetIgnoreIndexes({ "InterfaceTheme", "InterfaceAlpha", "InterfaceBlur", "InterfaceAmbient", "InterfacePerformance", "MenuKeybind" })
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

function SaveManager:_Safe(name)
    if type(name) ~= "string" then return nil end
    name = name:gsub("[^%w%-%_ ]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" or name == "autoload" then return nil end
    return name:sub(1, 40)
end
function SaveManager:_Path(name) return self.Folder .. "/configs/" .. name .. ".json" end

function SaveManager:Serialize()
    local objects = {}
    for idx, o in pairs(Library.Options) do
        local parser = self.Parser[o.Type]
        if parser and not self.Ignore[idx] and not o._destroyed then
            local ok, rec = pcall(parser.Save, idx, o)
            if ok and rec then objects[#objects + 1] = rec end
        end
    end
    table.sort(objects, function(a, b) return tostring(a.idx) < tostring(b.idx) end)
    return { version = 2, library = "RenXUI", objects = objects }
end

function SaveManager:Validate(data)
    if type(data) ~= "table" then return false, "Dữ liệu cấu hình không hợp lệ" end
    if type(data.objects) ~= "table" then return false, "Thiếu danh sách objects" end
    if data.version ~= nil and type(data.version) ~= "number" then return false, "Trường version không hợp lệ" end
    return true
end

function SaveManager:Deserialize(data)
    local ok, err = self:Validate(data)
    if not ok then return false, err end
    local rep = { loaded = 0, skipped = 0, errors = {} }
    self._loading = true
    for _, rec in ipairs(data.objects) do
        local o = type(rec) == "table" and rec.idx ~= nil and Library.Options[rec.idx] or nil
        local parser = type(rec) == "table" and self.Parser[rec.type] or nil
        if not o or not parser or self.Ignore[rec.idx] then
            rep.skipped = rep.skipped + 1
        elseif o.Type ~= rec.type then
            rep.skipped = rep.skipped + 1
            rep.errors[#rep.errors + 1] = tostring(rec.idx) .. ": loại không khớp"
        else
            local cok, valid = pcall(parser.Check, o, rec)
            if not cok or not valid then
                rep.skipped = rep.skipped + 1
                rep.errors[#rep.errors + 1] = tostring(rec.idx) .. ": dữ liệu không hợp lệ"
            else
                local lok, lerr = pcall(parser.Load, rec.idx, rec)
                if lok then
                    rep.loaded = rep.loaded + 1
                else
                    rep.skipped = rep.skipped + 1
                    rep.errors[#rep.errors + 1] = tostring(rec.idx) .. ": " .. tostring(lerr)
                end
            end
        end
    end
    self._loading = false
    return true, rep
end

function SaveManager:Save(name)
    if not hasFS then return false, "Executor không hỗ trợ ghi file" end
    local safe = self:_Safe(name)
    if not safe then return false, "Tên cấu hình không hợp lệ" end
    local ok, enc = pcall(HttpService.JSONEncode, HttpService, self:Serialize())
    if not ok then return false, "Lỗi mã hoá JSON" end
    local path = self:_Path(safe)
    local ok2, err = pcall(function()
        if FS.isfile(path) then
            local oldData = FS.read(path)
            if type(oldData) == "string" and #oldData > 2 then FS.write(path .. ".bak", oldData) end
        end
        FS.write(path, enc)
    end)
    if not ok2 then return false, tostring(err) end
    return true
end

function SaveManager:_Read(path)
    if not FS.isfile(path) then return nil, "Không tìm thấy file" end
    local ok, data = pcall(function() return HttpService:JSONDecode(FS.read(path)) end)
    if not ok then return nil, "File bị lỗi JSON" end
    local vok, verr = self:Validate(data)
    if not vok then return nil, verr end
    return data
end

function SaveManager:Load(name)
    if not hasFS then return false, "Executor không hỗ trợ đọc file" end
    local safe = self:_Safe(name)
    if not safe then return false, "Chưa chọn cấu hình hợp lệ" end
    local path = self:_Path(safe)
    local data, err = self:_Read(path)
    local usedBackup = false
    if not data and FS.isfile(path .. ".bak") then
        data = self:_Read(path .. ".bak")
        usedBackup = data ~= nil
    end
    if not data then return false, err end
    local ok, rep = self:Deserialize(data)
    if not ok then return false, rep end
    rep.backup = usedBackup
    return true, rep
end

function SaveManager:Delete(name)
    if not hasFS or not FS.delete then return false, "Executor không hỗ trợ xoá file" end
    local safe = self:_Safe(name)
    if not safe then return false, "Tên không hợp lệ" end
    local path = self:_Path(safe)
    if not FS.isfile(path) then return false, "Không tìm thấy cấu hình" end
    local ok, err = pcall(FS.delete, path)
    if pcall(function() if FS.isfile(path .. ".bak") then FS.delete(path .. ".bak") end end) then end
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
                if n then out[#out + 1] = n end
            end
        end
    end
    table.sort(out)
    return out
end

function SaveManager:SetAutoSave(name)
    local safe = name and self:_Safe(name) or nil
    self.AutoSaveName = safe
    if not safe then
        if Library._onOptionChanged == self._hook then Library._onOptionChanged = nil end
        return
    end
    self._hook = function(E)
        if self._loading or not E.Idx or self.Ignore[E.Idx] or not self.AutoSaveName then return end
        self._saveToken = (self._saveToken or 0) + 1
        local my = self._saveToken
        task.delay(1.2, function()
            if my == self._saveToken and self.AutoSaveName and not Library.Unloaded then self:Save(self.AutoSaveName) end
        end)
    end
    Library._onOptionChanged = self._hook
end

function SaveManager:LoadAutoloadConfig()
    if not hasFS then return end
    local path = self.Folder .. "/configs/autoload.txt"
    if not FS.isfile(path) then return end
    local name = FS.read(path)
    local ok, rep = self:Load(name)
    if ok then
        local msg = string.format("Đã tự động tải %q (%d mục", name, rep.loaded)
        if rep.skipped > 0 then msg = msg .. string.format(", bỏ qua %d", rep.skipped) end
        msg = msg .. ")"
        Library:Notify({ Title = "Autoload", Content = msg, Duration = 4, Type = rep.skipped > 0 and "Warning" or "Success" })
    else
        Library:Notify({ Title = "Autoload", Content = "Không tải được: " .. tostring(rep), Duration = 6, Type = "Error" })
    end
end

function SaveManager:BuildConfigSection(tab)
    local section = tab:AddSection("Cấu hình")
    local function note(msg, kind)
        Library:Notify({ Title = "Cấu hình", Content = msg, Duration = 4, Type = kind })
    end
    local function reportLoad(name, ok, rep)
        if not ok then note(tostring(rep), "Error") return end
        local msg = string.format("Đã tải %q: %d mục", name, rep.loaded)
        if rep.skipped > 0 then msg = msg .. string.format(", bỏ qua %d", rep.skipped) end
        if rep.backup then msg = msg .. " (dùng bản sao lưu)" end
        note(msg, rep.skipped > 0 and "Warning" or "Success")
    end
    section:AddInput("SaveManager_ConfigName", { Title = "Tên cấu hình", Placeholder = "vd: legit", MaxLength = 40 })
    section:AddDropdown("SaveManager_ConfigList", { Title = "Danh sách cấu hình", Values = self:RefreshConfigList(), AllowNull = true })

    section:AddButton({ Title = "Tạo & lưu cấu hình", Style = "Primary", Callback = function()
        local name = Library.Options.SaveManager_ConfigName.Value
        local ok, err = self:Save(name)
        if ok then
            local safe = self:_Safe(name)
            note(string.format("Đã lưu %q", safe), "Success")
            Library.Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
            Library.Options.SaveManager_ConfigList:SetValue(safe)
        else
            note(tostring(err), "Error")
        end
    end })
    section:AddButton({ Title = "Tải cấu hình", Callback = function()
        local name = Library.Options.SaveManager_ConfigList.Value
        local ok, rep = self:Load(name)
        reportLoad(tostring(name), ok, rep)
    end })
    section:AddButton({ Title = "Ghi đè cấu hình đang chọn", Callback = function()
        local name = Library.Options.SaveManager_ConfigList.Value
        local ok, err = self:Save(name)
        if ok then note(string.format("Đã ghi đè %q", name), "Success") else note(tostring(err), "Error") end
    end })
    section:AddButton({ Title = "Xoá cấu hình đang chọn", Style = "Danger", Callback = function()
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
    section:AddToggle("SaveManager_AutoSave", {
        Title = "Tự động lưu", Description = "Lưu vào cấu hình đang chọn khi có thay đổi",
        Callback = function(v)
            local name = Library.Options.SaveManager_ConfigList.Value
            if v and not name then
                note("Hãy chọn một cấu hình trước", "Warning")
                Library.Options.SaveManager_AutoSave:SetValue(false, true)
                return
            end
            self:SetAutoSave(v and name or nil)
        end,
    })
    if not hasFS then section:AddLabel("⚠ Executor không hỗ trợ ghi/đọc file nên config sẽ không hoạt động.") end
    self:SetIgnoreIndexes({ "SaveManager_ConfigList", "SaveManager_ConfigName", "SaveManager_AutoSave" })
    return section
end

function Library:SelfTest(count)
    local W = Library.Window
    local report = { passed = 0, failed = 0, errors = {}, before = nil, after = nil }
    if not W then
        report.failed = 1
        report.errors[1] = "Chưa có window"
        return report
    end
    count = math.clamp(tonumber(count) or 20, 1, 100)
    local function step(name, fn)
        local ok, err = pcall(fn)
        if ok then report.passed = report.passed + 1
        else
            report.failed = report.failed + 1
            report.errors[#report.errors + 1] = name .. ": " .. tostring(err)
        end
    end
    local function expect(cond, msg) if not cond then error(msg or "assert failed", 2) end end

    local prevTab = W.SelectedTab
    local prevTheme, prevAlpha, prevPerf = Library.Theme, Library.Alpha, Library.Performance
    local savedAuto = Library._onOptionChanged
    Library._onOptionChanged = nil
    local tab
    step("tạo tab", function() tab = W:AddTab({ Title = "SelfTest", Icon = "bug" }) end)
    if not tab then
        report.errors[#report.errors + 1] = "Dừng sớm vì không tạo được tab"
        Library._onOptionChanged = savedAuto
        return report
    end
    report.before = Library:GetStats()

    step("tạo hàng loạt component", function()
        for i = 1, count do
            local sec = tab:AddSection("S" .. i)
            sec:AddToggle("__t" .. i, { Title = "Toggle " .. i, Default = i % 2 == 0, Description = "mô tả" })
            sec:AddSlider("__s" .. i, { Title = "Slider " .. i, Min = 0, Max = 10, Default = 3, Rounding = 1 })
            sec:AddDropdown("__d" .. i, { Title = "Dropdown " .. i, Values = { "A", "B", "C" }, Default = 1 })
            sec:AddDropdown("__m" .. i, { Title = "Multi " .. i, Values = { "A", "B", "C", "D", "E", "F", "G", "H", "I", "J" }, Multi = true, Default = { "A" } })
            sec:AddInput("__i" .. i, { Title = "Input " .. i, Default = "x", MaxLength = 5 })
            sec:AddKeybind("__k" .. i, { Title = "Key " .. i, Default = "F" })
            sec:AddColorpicker("__c" .. i, { Title = "Color " .. i, Default = C(10, 20, 30), Transparency = 0.2 })
            sec:AddButton({ Title = "Button " .. i, Callback = function() end })
            sec:AddParagraph({ Title = "P" .. i, Content = "nội dung" })
            sec:AddLabel("label " .. i)
            sec:AddDivider()
            sec:AddProgressBar("__p" .. i, { Title = "Progress " .. i, Default = 20 })
        end
    end)

    step("đọc/ghi giá trị", function()
        local o = Library.Options
        o.__t1:SetValue(true); expect(o.__t1.Value == true, "toggle")
        o.__s1:SetValue(99); expect(o.__s1.Value == 10, "slider clamp")
        o.__s1:SetValue(2.34); expect(o.__s1.Value == 2.3, "slider rounding")
        o.__d1:SetValue("B"); expect(o.__d1.Value == "B", "dropdown")
        o.__d1:SetValue("ZZZ"); expect(o.__d1.Value == "B", "dropdown giá trị sai phải bị bỏ qua")
        o.__m1:SetValue({ "B", "C", "ZZZ" }); expect(o.__m1.Value.B and o.__m1.Value.C and not o.__m1.Value.ZZZ, "multi dropdown")
        o.__i1:SetValue("1234567"); expect(#o.__i1.Value == 5, "input MaxLength")
        o.__p1:SetValue(150); expect(o.__p1.Value == 100, "progress clamp")
        o.__d1:SetValues({ "X", "Y" }); expect(o.__d1.Value == nil, "dropdown đổi Values phải bỏ lựa chọn cũ")
    end)

    step("keybind", function()
        local k = Library.Options.__k1
        k:SetValue("G", "Hold"); expect(k.Value == "G" and k.Mode == "Hold", "đặt phím")
        k:SetValue("KhongTonTai"); expect(k.Value == "G", "phím sai phải bị bỏ qua")
        k:SetValue(Enum.KeyCode.H); expect(k.Value == "H", "nhận EnumItem")
        k:SetValue(nil); expect(k.Value == "None", "xoá phím")
    end)

    step("colorpicker", function()
        local c = Library.Options.__c1
        c:SetValueRGB(C(255, 0, 0), 0.5); expect(c.Value == C(255, 0, 0) and c.Transparency == 0.5, "set rgb")
        c:SetValue({ 0, 0, 1 }); expect(c.Value == C(255, 255, 255), "set hsv table")
        c:SetValueRGB("không phải màu"); expect(c.Value == C(255, 255, 255), "giá trị sai phải bị bỏ qua")
    end)

    step("disabled / visible", function()
        local t = Library.Options.__t2
        t:SetDisabled(true); expect(t.Disabled, "disabled")
        t:SetDisabled(false); expect(not t.Disabled, "enabled")
        t:SetVisible(false); t:SetVisible(true)
    end)

    step("theme", function()
        for _, name in ipairs(Library.Themes) do
            expect(Library:SetTheme(name), "SetTheme " .. name)
        end
        expect(not Library:SetTheme("khong-co"), "theme sai phải trả về false")
        Library:SetTheme(prevTheme)
    end)

    step("alpha", function()
        Library:SetAlpha(0); expect(W.Body.BackgroundTransparency == 0, "alpha 0")
        Library:SetAlpha(0.3); expect(math.abs(W.Body.BackgroundTransparency - 0.3) < 1e-6, "alpha 0.3")
        Library:SetAlpha(5); expect(W.Body.BackgroundTransparency <= 0.7, "alpha kẹp tối đa")
        Library:SetAlpha(prevAlpha)
    end)

    step("performance mode", function()
        Library:SetPerformanceMode(true); expect(Library.Performance, "bật")
        Library.Options.__t1:SetValue(false)
        Library:SetPerformanceMode(false); expect(not Library.Performance, "tắt")
        Library.PerformanceSetting = prevPerf
    end)

    step("callback lỗi không làm sập", function()
        local t = tab:AddToggle("__err", { Title = "err", Callback = function() error("lỗi cố ý") end })
        t:SetValue(true)
        t:Destroy()
    end)

    step("config round-trip + dữ liệu hỏng", function()
        local o = Library.Options
        o.__t3:SetValue(true); o.__s3:SetValue(7); o.__i3:SetValue("abc"); o.__c3:SetValueRGB(C(1, 2, 3), 0.1)
        local data = SaveManager:Serialize()
        expect(#data.objects > 0, "serialize rỗng")
        local json = HttpService:JSONEncode(data)
        local back = HttpService:JSONDecode(json)
        o.__t3:SetValue(false); o.__s3:SetValue(1); o.__i3:SetValue("zzz"); o.__c3:SetValueRGB(C(9, 9, 9), 0)
        local ok, rep = SaveManager:Deserialize(back)
        expect(ok and rep.loaded > 0, "deserialize")
        expect(o.__t3.Value == true and o.__s3.Value == 7 and o.__i3.Value == "abc", "khôi phục giá trị")
        local bad = { version = 2, objects = {
            { type = "Toggle", idx = "__t4", value = "không phải bool" },
            { type = "Slider", idx = "__s4", value = "abc" },
            { type = "Keybind", idx = "__k4", key = "KhongTonTai" },
            { type = "Dropdown", idx = "__d4", value = "ZZZ" },
            { type = "Colorpicker", idx = "__c4", value = "xyz" },
            { type = "Input", idx = "__i4", text = 123 },
            { type = "Toggle", idx = "__khong_ton_tai", value = true },
            "rác",
        } }
        local ok2, rep2 = SaveManager:Deserialize(bad)
        expect(ok2 and rep2.loaded == 0 and rep2.skipped == 8, "mục hỏng phải bị bỏ qua hết")
        local ok3 = SaveManager:Deserialize("rác")
        expect(ok3 == false, "dữ liệu không phải bảng phải bị từ chối")
        expect(InterfaceManager:Sanitize({ Theme = "x", Transparency = 9999, Window = { x = "a" } }).Theme == nil, "sanitize theme")
    end)

    step("dọn dẹp / rò rỉ", function()
        tab:Destroy()
        for k in pairs(Library.Options) do
            expect(tostring(k):sub(1, 2) ~= "__", "Options còn sót: " .. tostring(k))
        end
        local after = Library:GetStats()
        report.after = after
        expect(after.Connections == report.before.Connections - (report.before.Connections - after.Connections), "")

        local base = report.before
        expect(after.Connections <= base.Connections, string.format("Connections tăng: %d -> %d", base.Connections, after.Connections))
        expect(after.Motors <= base.Motors, string.format("Motors tăng: %d -> %d", base.Motors, after.Motors))
        expect(after.ThemeFns <= base.ThemeFns, string.format("ThemeFns tăng: %d -> %d", base.ThemeFns, after.ThemeFns))
        expect(after.Scopes <= base.Scopes, string.format("Scopes tăng: %d -> %d", base.Scopes, after.Scopes))
    end)

    if prevTab and not prevTab._destroyed then W:SelectTab(prevTab) end
    Library._onOptionChanged = savedAuto
    local summary = string.format("SelfTest: %d đạt, %d lỗi", report.passed, report.failed)
    print("[RenXUI] " .. summary)
    for _, e in ipairs(report.errors) do warn("[RenXUI][SelfTest] " .. e) end
    Library:Notify({
        Title = "SelfTest", Content = summary, SubContent = report.errors[1], Duration = 6,
        Type = report.failed == 0 and "Success" or "Error",
    })
    return report
end

Library.SaveManager = SaveManager
Library.InterfaceManager = InterfaceManager

return Library
