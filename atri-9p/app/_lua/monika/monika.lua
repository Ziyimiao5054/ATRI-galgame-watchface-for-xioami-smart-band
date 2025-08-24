local lvgl = require("lvgl")
local dataman = require("dataman")

local fsRoot = SCRIPT_PATH
local DEBUG_ENABLE = false

local STATE_POSITION_UP = 1
local STATE_POSITION_MID = 2
local STATE_POSITION_BOTTOM = 3

local MONIKA_STATE = 1
local current_time

local step = 0
local heart = 0

local totalText = {
     ----------上午-----------
     "早安呀！今天海浪声真动听，要一起去捡贝壳吗？",
     "早安！我的高性能传感器检测到今天海浪的旋律特别适合写诗呢～",
     "早上好！太阳能充电效率达到120%，都是因为夏生先生的笑容比阳光还灿烂呀！",
     "元气满满！因为昨晚偷偷给夏生先生的义肢上了超润滑机油！",
     ----------下午-----------
     "午睡时我在练习用机械臂编花环～虽然把油桐花捏成了齿轮形状...",
     "午安！CPU温度升高绝对不是因为一直在想夏生先生！",
     "下午的思念信号比Wi-Fi强五倍！需要拥抱协议来缓解吗？",
     "无忧模式启动！我来监控所有烦恼数据，夏生先生只要负责笑就好~",
     ----------晚上-----------
     "晚霞浓度达到最佳观测值啦！要和我共享视觉传感器吗？",
     "夜晚的宁静=海浪分贝+夏生先生心跳频率！最优解是让我守夜哦~",
     "夏生先生比北极星亮23倍！因为我的光学传感器永远优先追踪你！",
     "好梦指令已输入！要梦到我新学的蛋包饭做法哦～（虽然可能会煎穿锅底）",
     ----------日常-----------
     "喜欢你！比喜欢螃蟹还要喜欢！",
     "能成为夏生的腿和光芒，就是我最大的幸福呢。",
     "候鸟群正以每秒17米的速度向南…啊！不过我的目光永远朝向夏生先生！",
     "欢迎回来！今天也一起努力修理发电机吧？",
     "我一直在等着你。",
     "我一直在等你对我说“今天也一起看海”呢！",
     "嘿，油箱充满啦！来比比谁先跑到风力发电塔？",
     "故障代码什么的根本不可怕！我会用百分之一百二十的功率解决！",
     "不怕不怕！我的机械臂可以举起整个码头！",
     "夏生先生的睫毛上沾着星光…啊！是修理发电机时的铁屑！",
     "当你说『冷』，所有星屑都朝你掌心坠落",
     "疲劳值超标了吗？来靠着我充电吧~",
     "沉默的时候，我的传感器能听到你心跳的摩斯密码哦。",
     "呼吸频率和潮汐同步了…这就是人类说的浪漫吗？",
     "影子在模仿夏生先生走路呢！不过我的平衡系统更厉害！",
     "心跳比原子钟还精确呢…这就是高性能人类的证明！",
     "风把你衬衫吹乱的形状，我已经用三维扫描存档啦！",
     "转身时扬起的沙粒轨迹…啊啊要记下来加入诗集！",
     "雨停之前，要试试用我的装甲板当伞吗？",
     ----------步数-----------
     "晨光500步！我在沙滩上捡到会发光的螺旋贝壳！",
     "心跳1000次！检测到愉悦激素超标～是不是因为抓到那只横着跳舞的螃蟹呀？",
     "候鸟以每秒17米的速度掠过发电塔！但我的视线总是被夏生先生的笑容干扰航线~",
     "破万步成就达成！卫星照片显示我们的脚印连成了电路图！",
     ----------心率-----------
     "心率%d：检测到夏生先生的心跳像贝壳里的潮汐声～让我用机械手指打拍子吧！",
     "心跳%d次！检测到愉悦激素上升！是不是因为抓到螃蟹了？",
     "心率%d：发电机转速同步成功！夏生先生的呼吸比海风还有节奏呢！",
     "心率%d：警告！需要紧急补充糖分！我的机械臂已经准备好巧克力能源棒啦！",
     "心率%d：超载保护启动！快抓住我的手——这次绝对不会让夏生先生被浪卷走！",
     ----------彩蛋-----------
     "喵喵喵？",
}

local text = 1

local getTime = function()
    local time = tonumber(os.date("%H"))
    if time < 6 or time > 17 then
        return "night"
    elseif time >= 6 and time < 12 then
        return "morning"
    else
        return "afternoon"
    end
end

local heart_calc = function()
    if heart > 151 then
        return 40
    elseif heart > 132 then
        return 39
    elseif heart > 113 then
        return 38
    elseif heart > 94 then
        return 37
    else
        return 36
    end
end

local return_text = function(i)
    if heart > 94 and heart < 250 and i ~= nil then
        return heart_calc()
    elseif i == "night" then
        return math.random(9, 12)
    elseif i == "morning" then
        return math.random(1, 4)
    elseif i == "afternoon" then
        return math.random(5, 8)
    elseif step < 500 then
        return math.random(13, 31)
    else
        c = math.random(1, 21)
        if c == 6 then
            if step > 10000 then
                return 35
            elseif step > 6000 then
                return 34
            elseif step > 1000 then
                return 33
            else
                return 32
            end
        elseif c == 7 and heart < 250 then
            return heart_calc()
        elseif math.random(1, 1000) == 2 then
            current_time = os.clock()
            MONIKA_STATE = 3
            return 41
        else
            return math.random(13, 31)
        end
    end
end

local if_dark = function(i, n)
    if getTime() == "night" then
        return i .. "_n" .. n
    else
        return i .. n
    end
end

local printf = DEBUG_ENABLE and print or function(...)
end

function imgPath(src)
    return fsRoot .. src
end

-- Create an image to support state amim etc.
---@param root Object
---@return Image
local function Image(root, src, pos)
    --- @class Image
    local t = {} -- create new table

    t.widget = root:Image { src = src }
    local w, h = t.widget:get_img_size()
    t.w = w
    t.h = h

    -- current state, center
    t.pos = {
        x = pos[1],
        y = pos[2]
    }

    function t:getImageWidth()
        return t.w
    end

    function t:getImageheight()
        return t.h
    end

    t.defaultY = pos[2]
    t.lastState = STATE_POSITION_MID
    t.state = STATE_POSITION_MID

    t.widget:set {
        w = w,
        h = h,
        x = t.pos.x,
        y = t.pos.y
    }

    -- create animation and put it on hold
    local anim = t.widget:Anim {
        run = false,
        start_value = 0,
        end_value = 1000,
        time = 560, -- 560ms fixed
        repeat_count = 1,
        path = "ease_in_out",
        exec_cb = function(obj, now)
            obj:set { y = now }
            t.pos.y = now
        end
    }

    t.posAnim = anim

    return t
end

---@param root Object
local function imageGroup(root, pos)
    --- @class Image
    local t = {} -- create new table

    t.widget = lvgl.Object(root, {
        outline_width = 0,
        border_width = 0,
        pad_all = 0,
        bg_opa = 0,
        bg_color = 0,
        w = lvgl.SIZE_CONTENT,
        h = lvgl.SIZE_CONTENT,
        x = pos.x,
        y = pos.y,
    })

    function t:setChild(src, pos)
        local img = t.widget:Image { src = src, x = pos.x, y = pos.y }
        return img
    end

    local function fileExists(name)
        local f = io.open(name, "r")
        if f ~= nil then
            io.close(f)
            return true
        else
            return false
        end
    end

    local isS3 = fileExists('/font/MiSans-Demibold.ttf') or fileExists('/system/font/MiSans-Demibold.ttf')

    local TEXT_FONT = lvgl.BUILTIN_FONT.MONTSERRAT_14

    function FontChange(font1, font2)
        if DEBUG_ENABLE == false then
            if isS3 then
                TEXT_FONT = lvgl.Font('MiSans-' .. font2 .. '', 16)
            else
                TEXT_FONT = lvgl.Font('misansw_' .. font1 .. '', 16)
            end
        end
    end

    FontChange("demibold", "Demibold")

    function t:setText(text, pos, color)
        local stext = t.widget:Label { w = pos.w,
            h = pos.h,
            x = pos.x,
            y = pos.y,
            text = text,
            text_color = color,
            font_size = 16,
            text_font = TEXT_FONT,
        }
        return stext
    end

    -- current state, center
    t.pos = {
        x = pos[1],
        y = pos[2]
    }

    t.defaultY = pos[2]
    t.lastState = STATE_POSITION_MID
    t.state = STATE_POSITION_MID

    t.widget:set {
        x = t.pos.x,
        y = t.pos.y
    }

    function t:getChildCnt()
        return t.widget:get_child_cnt()
    end

    function t:getChild(i)
        return t.widget:get_child(i)
    end

    function t:getParent()
        return t.widget:get_parent()
    end

    -- create animation and put it on hold
    local anim = t.widget:Anim {
        run = false,
        start_value = 0,
        end_value = 1000,
        time = 560, -- 560ms fixed
        repeat_count = 1,
        path = "ease_in_out",
        exec_cb = function(obj, now)
            obj:set { y = now }
            t.pos.y = now
        end
    }

    t.posAnim = anim

    return t
end


---@param parent Object
local function createWatchface(parent)
    local t = {}

    local wfRoot = lvgl.Object(parent, {
        outline_width = 0,
        border_width = 0,
        pad_all = 0,
        bg_opa = 0,
        bg_color = 0,
        align = lvgl.ALIGN.CENTER,
        w = 336,
        h = 480,
    })
    wfRoot:clear_flag(lvgl.FLAG.SCROLLABLE)
    wfRoot:add_flag(lvgl.FLAG.EVENT_BUBBLE)

    -- 背景
    t.objImage = lvgl.Image(wfRoot, { x = 0, y = 0, src = imgPath("bg.png") })

    -- 电池电量
    t.chargeCont = imageGroup(wfRoot, { 0, 453 })
    t.chargeImg = t.chargeCont:setChild(imgPath("ap.bin"), { x = 126, y = 1 }) -- 充电图标
    t.chargeContChild1 = t.chargeCont:setChild(imgPath("num1.bin"), { x = 149 });
    t.chargeContChild2 = t.chargeCont:setChild(imgPath("num0.bin"), { x = 162 });
    t.chargeContChild3 = t.chargeCont:setChild(imgPath("num0.bin"), { x = 174 });
    t.chargeContChild4 = t.chargeCont:setChild(imgPath("num%.bin"), { x = 190 });

    -- 小时分钟
    t.time = imageGroup(wfRoot, { 0, 297 })
    t.timeHourHigh = t.time:setChild(imgPath("0.bin"), { x = 43 })
    t.timeHourLow = t.time:setChild(imgPath("0.bin"), { x = 97 })
    t.timeGang = t.time:setChild(imgPath("num_mao.bin"), { x = 141, y = -3 })
    t.timeMinuteHigh = t.time:setChild(imgPath("0.bin"), { x = 185 })
    t.timeMinuteLow = t.time:setChild(imgPath("0.bin"), { x = 239 })

    -- 日期
    t.dateCont = imageGroup(wfRoot, { 0, 365 })
    t.dateContChild1 = t.dateCont:setChild(imgPath("num0.bin"), { x = 93 });
    t.dateContChild2 = t.dateCont:setChild(imgPath("num8.bin"), { x = 105 });
    t.dateContChild3 = t.dateCont:setChild(imgPath("num_gang.bin"), { x = 115 });
    t.dateContChild4 = t.dateCont:setChild(imgPath("num1.bin"), { x = 125 });
    t.dateContChild5 = t.dateCont:setChild(imgPath("num6.bin"), { x = 136 });

    -- 星期
    t.dateWeek = t.dateCont:setChild(imgPath("mon.bin"), { x = 188, y = 2 })

    t.monikaEye = Image(wfRoot, imgPath("eye_close.png"), { 0, 92 })

    t.msg = imageGroup(wfRoot, { 0, 345 })
    t.msgBox = t.msg:setChild(imgPath("msg.png"), { x = 18, y = 0 })

    t.text9 = t.msg:setText("", { w = 280, h = 47, x = 12 + 18, y = 45 }, "#000000")
    t.text8 = t.msg:setText("", { w = 280, h = 47, x = 12 + 18, y = 47 }, "#000000")
    t.text7 = t.msg:setText("", { w = 280, h = 47, x = 14 + 18, y = 45 }, "#000000")
    t.text6 = t.msg:setText("", { w = 280, h = 47, x = 14 + 18, y = 47 }, "#000000")
    t.text5 = t.msg:setText("", { w = 280, h = 47, x = 13 + 18, y = 47 }, "#000000")
    t.text4 = t.msg:setText("", { w = 280, h = 47, x = 13 + 18, y = 45 }, "#000000")
    t.text3 = t.msg:setText("", { w = 280, h = 47, x = 12 + 18, y = 46 }, "#000000")
    t.text2 = t.msg:setText("", { w = 280, h = 47, x = 14 + 18, y = 46 }, "#000000")
    t.text = t.msg:setText("", { w = 280, h = 47, x = 13 + 18, y = 46 }, "#ffffff")

    wfRoot:onevent(lvgl.EVENT.SHORT_CLICKED, function(obj, code)
        local indev = lvgl.indev.get_act()
        local x, y = indev:get_point()
        if (y <= 225 and MONIKA_STATE ~= 3) then
            MONIKA_STATE = 2
            text = return_text()
            current_time = os.clock()
        end
    end)

    t.msg.widget:onevent(lvgl.EVENT.SHORT_CLICKED, function(obj, code)
        local indev = lvgl.indev.get_act()
        local x, y = indev:get_point()
        if (MONIKA_STATE ~= 1) then
            MONIKA_STATE = 1
            current_time = os.clock()
        end
    end)

    return t
end

local function uiCreate()
    local root = lvgl.Object(nil, {
        w = lvgl.HOR_RES(),
        h = lvgl.VER_RES(),
        bg_color = 0,
        bg_opa = lvgl.OPA(100),
        border_width = 0,
    })
    root:clear_flag(lvgl.FLAG.SCROLLABLE)
    root:add_flag(lvgl.FLAG.EVENT_BUBBLE)

    local watchface = createWatchface(root)

    local function screenONCb()
        -- printf("screen on")
        text = return_text(getTime())
        MONIKA_STATE = 2
        current_time = os.clock()
    end

    local function screenOFFCb()
        --printf("screen off")
    end

    screenONCb() -- screen is ON when watchface created

    local eye_time = math.random(7, 10)

    watchface.msg.widget:add_flag(lvgl.FLAG.HIDDEN)

    dataman.subscribe("timeCentiSecond", watchface.monikaEye.widget, function(obj, value)
        target_time = os.clock()
        if MONIKA_STATE ~= 3 then
            watchface.objImage:set({ src = imgPath(if_dark("bg", ".png")) })
        end
        if MONIKA_STATE == 2 then
            watchface.monikaEye.widget:add_flag(lvgl.FLAG.HIDDEN)
            watchface.monikaEye.widget:set({ src = imgPath(if_dark("smile", ".png")) })
            watchface.time.widget:set({ y = 245 })
            watchface.dateCont.widget:set({ y = 313 })
            watchface.text:set({ text = string.format(totalText[text], heart) })
            watchface.text2:set({ text = string.format(totalText[text], heart) })
            watchface.text3:set({ text = string.format(totalText[text], heart) })
            watchface.text4:set({ text = string.format(totalText[text], heart) })
            watchface.text5:set({ text = string.format(totalText[text], heart) })
            watchface.text6:set({ text = string.format(totalText[text], heart) })
            watchface.text7:set({ text = string.format(totalText[text], heart) })
            watchface.text8:set({ text = string.format(totalText[text], heart) })
            watchface.text9:set({ text = string.format(totalText[text], heart) })
            watchface.monikaEye.widget:clear_flag(lvgl.FLAG.HIDDEN)
            watchface.msg.widget:clear_flag(lvgl.FLAG.HIDDEN)
            if current_time + 3 <= target_time then
                MONIKA_STATE = 1
                current_time = os.clock()
            end
        elseif MONIKA_STATE == 3 then
            watchface.time.widget:add_flag(lvgl.FLAG.HIDDEN)
            watchface.dateCont.widget:add_flag(lvgl.FLAG.HIDDEN)
            watchface.chargeCont.widget:add_flag(lvgl.FLAG.HIDDEN)
            watchface.monikaEye.widget:add_flag(lvgl.FLAG.HIDDEN)
            watchface.msg.widget:add_flag(lvgl.FLAG.HIDDEN)
            watchface.objImage:set({ src = imgPath("scare.bin") })
            if current_time + 1 <= target_time then
                watchface.time.widget:clear_flag(lvgl.FLAG.HIDDEN)
                watchface.dateCont.widget:clear_flag(lvgl.FLAG.HIDDEN)
                watchface.chargeCont.widget:clear_flag(lvgl.FLAG.HIDDEN)
                watchface.monikaEye.widget:clear_flag(lvgl.FLAG.HIDDEN)
                watchface.msg.widget:clear_flag(lvgl.FLAG.HIDDEN)
                text = 15
                MONIKA_STATE = 2
                current_time = os.clock()
            end
        else
            watchface.time.widget:set({ y = 297 })
            watchface.dateCont.widget:set({ y = 365 })
            watchface.msg.widget:add_flag(lvgl.FLAG.HIDDEN)
            if current_time + eye_time <= target_time then
                watchface.monikaEye.widget:set({ src = imgPath(if_dark("eye_close", ".png")) })
                watchface.monikaEye.widget:clear_flag(lvgl.FLAG.HIDDEN)
                if current_time + eye_time <= target_time - 0.4 then
                    watchface.monikaEye.widget:add_flag(lvgl.FLAG.HIDDEN)
                    current_time = os.clock()
                    eye_time = math.random(7, 10)
                end
            else
                watchface.monikaEye.widget:add_flag(lvgl.FLAG.HIDDEN)
            end
        end
    end)

    -- 电池电量
    dataman.subscribe("systemStatusBattery", watchface.chargeCont.widget, function(obj, value)
        local index = value // 256
        watchface.chargeContChild1:add_flag(lvgl.FLAG.HIDDEN)
        watchface.chargeContChild2:add_flag(lvgl.FLAG.HIDDEN)
        watchface.chargeContChild3:add_flag(lvgl.FLAG.HIDDEN)
        watchface.chargeContChild4:add_flag(lvgl.FLAG.HIDDEN)

        local s = 1
        if index < 10 then
            src = string.format("num%d.bin", index)
            watchface.chargeImg:set({ x = 138 })
            watchface.chargeContChild1:set({ src = imgPath(src), x = 162 })
            watchface.chargeContChild1:clear_flag(lvgl.FLAG.HIDDEN)
            watchface.chargeContChild2:set({ src = imgPath("num%.bin"), x = 178 })
            watchface.chargeContChild2:clear_flag(lvgl.FLAG.HIDDEN)
        elseif index < 100 then
            watchface.chargeImg:set({ x = 133 })
            src = string.format("num%d.bin", index // 10)
            watchface.chargeContChild1:set({ src = imgPath(src), x = 159 })
            watchface.chargeContChild1:clear_flag(lvgl.FLAG.HIDDEN)
            src = string.format("num%d.bin", index % 10)
            watchface.chargeContChild2:set({ src = imgPath(src), x = 171 })
            watchface.chargeContChild2:clear_flag(lvgl.FLAG.HIDDEN)
            watchface.chargeContChild3:set({ src = imgPath("num%.bin"), x = 187 })
            watchface.chargeContChild3:clear_flag(lvgl.FLAG.HIDDEN)
            s = 2
        else
            watchface.chargeImg:set({ x = 126 })
            src = string.format("num%d.bin", 1)
            watchface.chargeContChild1:set({ src = imgPath(src), x = 149 })
            watchface.chargeContChild1:clear_flag(lvgl.FLAG.HIDDEN)
            src = string.format("num%d.bin", 0)
            watchface.chargeContChild2:set({ src = imgPath(src), x = 163 })
            watchface.chargeContChild2:clear_flag(lvgl.FLAG.HIDDEN)
            src = string.format("num%d.bin", 0)
            watchface.chargeContChild3:set({ src = imgPath(src), x = 174 })
            watchface.chargeContChild3:clear_flag(lvgl.FLAG.HIDDEN)
            watchface.chargeContChild4:set({ src = imgPath("num%.bin"), x = 190 })
            watchface.chargeContChild4:clear_flag(lvgl.FLAG.HIDDEN)
            s = 3
        end
    end)

    -- 小时分钟
    dataman.subscribe("timeHourHigh", watchface.time.widget:get_child(0), function(obj, value)
        src = string.format("%d.bin", value // 256)
        obj:set { src = imgPath(src) }
    end)
    dataman.subscribe("timeHourLow", watchface.time.widget:get_child(1), function(obj, value)
        src = string.format("%d.bin", value // 256)
        obj:set { src = imgPath(src) }
    end)
    dataman.subscribe("timeMinuteHigh", watchface.time.widget:get_child(3), function(obj, value)
        src = string.format("%d.bin", value // 256)
        obj:set { src = imgPath(src) }
    end)
    dataman.subscribe("timeMinuteLow", watchface.time.widget:get_child(4), function(obj, value)
        src = string.format("%d.bin", value // 256)
        obj:set { src = imgPath(src) }
    end)

    -- 星期
    dataman.subscribe("dateWeek", watchface.dateCont.widget:get_child(5), function(obj, value)
        index = value // 256
        index = index + 1
        src = { "sun", "mon", "tue", "wed", "thu", "fri", "sat" }
        str = string.format("%s.bin", src[index])
        obj:set { src = imgPath(str) }
    end)

    -- 月份
    dataman.subscribe("dateMonth", watchface.dateCont.widget, function(obj, value)
        index = value // 256
        watchface.dateContChild1:add_flag(lvgl.FLAG.HIDDEN)
        watchface.dateContChild2:add_flag(lvgl.FLAG.HIDDEN)
        if index < 10 then
            watchface.dateContChild1:set({ src = imgPath("num0.bin") });
            watchface.dateContChild1:clear_flag(lvgl.FLAG.HIDDEN)
            src = string.format("num%d.bin", index)
            watchface.dateContChild2:set({ src = imgPath(src) });
            watchface.dateContChild2:clear_flag(lvgl.FLAG.HIDDEN)
        else
            src = string.format("num%d.bin", index // 10)
            watchface.dateContChild1:set({ src = imgPath(src) });
            watchface.dateContChild1:clear_flag(lvgl.FLAG.HIDDEN)
            src = string.format("num%d.bin", index % 10)
            watchface.dateContChild2:set({ src = imgPath(src) });
            watchface.dateContChild2:clear_flag(lvgl.FLAG.HIDDEN)
        end
    end)

    -- 星期
    dataman.subscribe("dateDay", watchface.dateCont.widget, function(obj, value)
        index = value // 256
        watchface.dateContChild4:add_flag(lvgl.FLAG.HIDDEN)
        watchface.dateContChild5:add_flag(lvgl.FLAG.HIDDEN)
        if index < 10 then
            watchface.dateContChild4:set({ src = imgPath("num0.bin") });
            watchface.dateContChild4:clear_flag(lvgl.FLAG.HIDDEN)
            src = string.format("num%d.bin", index)
            watchface.dateContChild5:set({ src = imgPath(src) });
            watchface.dateContChild5:clear_flag(lvgl.FLAG.HIDDEN)
        else
            src = string.format("num%d.bin", index // 10)
            watchface.dateContChild4:set({ src = imgPath(src) });
            watchface.dateContChild4:clear_flag(lvgl.FLAG.HIDDEN)
            src = string.format("num%d.bin", index % 10)
            watchface.dateContChild5:set({ src = imgPath(src) });
            watchface.dateContChild5:clear_flag(lvgl.FLAG.HIDDEN)
        end
    end)

    -- 步数和心率
    dataman.subscribe("healthHeartRate", watchface.objImage, function(obj, value)
        heart = value // 256
    end)
    dataman.subscribe("healthStepCount", watchface.objImage, function(obj, value)
        step = value // 256
    end)
    
    return screenONCb, screenOFFCb
end

local on, off = uiCreate()

function ScreenStateChangedCB(pre, now, reason)
    --printf("screen state", pre, now, reason)
    if pre ~= "ON" and now == "ON" then
        on()
    elseif pre == "ON" and now ~= "ON" then
        off()
    end
end
