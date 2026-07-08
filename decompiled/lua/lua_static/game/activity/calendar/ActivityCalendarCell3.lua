local ActivityCalendarCell3 = class("ActivityCalendarCell3", cc.Layer)

local unitWidth
local unitHeight

local ConsecField = utils.toNumberEnum({
    {"StartIdx",1},
    {"Duration"},
    {"StartDateDesc"},
    {"EndDateDesc"},
    {"IsNowOpen"}
})

function ActivityCalendarCell3:create(width, height)
    local size_cfg = ActivityCalendarCtrlInst:getUISize()
    unitWidth = size_cfg.unitWidth
    unitHeight = size_cfg.unitHeight
    local cell = ActivityCalendarCell3.new(width, height)

    self.m_bgOffy = 7
    -- self.m_colorOrder = ActivityCalendarCtrlInst:getColorByIdOrder()
    cell:init()
    return cell
end

function ActivityCalendarCell3:ctor(width, height)
    self.width = width
    self.height = height

    self.m_nodePool = {}
    self.m_inUse = {}
end

function ActivityCalendarCell3:init()
    registerTouchHandler(self)
    registerNodeEventHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function ActivityCalendarCell3:getColorById( id )
    local res = self.m_colorTbl
    if not res then
        res = { 
                "calendary_green_di_0001.png",
                "calendary_blue_di_0001.png",
                "calendary_red_di_0001.png",
                "calendary_grey_di_001.png",
            }
        self.m_colorTbl = res

    end
    return res[math.numInRange(id,1,#res)]
end

--[[
    获取最长一段连续天数 活动
    res = {
            {   [1]=开始天idx,
                [2]=持续天数,
                [3]=开始天x月y日,
                [4]=结束天x月y日,
                [5]=现在是否开启标识
            }
        }
]]

function ActivityCalendarCell3:checkConsective( info )
    local res = {}
    local showDays = ActivityCalendarCtrlInst:getShowDays()

    local secondsPerDay = 86400
    local now = GlobalData:call("getTimeStamp")
    now = now - now % secondsPerDay

    local start = 0
    local len = 0

    local mark,prev_mark
    for i=1,showDays do
        local time = now + (i - 1) * secondsPerDay
        prev_mark = mark
        mark = os.date("!%m.%d", time)

        start = start + 1
        if info[i] ~= "-1" then
            if len == 0 then
                local t = {start}
                -- t[3] = mark
                t[ConsecField.StartDateDesc] = mark

                if i == 1 then
                    t[ConsecField.IsNowOpen] = true
                end
                table.insert(res,t)
            end
            len = len + 1
            if i == showDays then
                res[#res][ConsecField.Duration] = len
                res[#res][ConsecField.EndDateDesc] = info.endTimeStr or prev_mark
                -- prev_mark
            end
        else
            if len > 0 then
                res[#res][ConsecField.Duration] = len
                res[#res][ConsecField.EndDateDesc] = info.endTimeStr or prev_mark
                len = 0
            end
        end
    end
    return res
end

function ActivityCalendarCell3:getNodeFromPool( colorId )
    colorId = colorId or 1
    local n = table.remove(self.m_nodePool)

    local colorName = self:getColorById(colorId)
    local opaName = "calendary_black_di_001.png"

    local pics = {colorName,opaName}
    assert(pics[1] and pics[2])
    local lbs = {{20,cc.p(10,92)},{18,cc.p(35,46)}}

    if not n then
        n = cc.Node:create()
        self:addChild(n)
        local lineRoot = self:makeVerticalSplitLine(n)
        assert(lineRoot)
        n:setAnchorPoint(cc.p(0,0))
        n.m_elements = {}

        for i,v in ipairs(pics) do
            local tp = CCLoadSprite:call("createScale9Sprite", v)
            tp:setAnchorPoint(cc.p(0,0))

            if i == 2 then
                tp:setPosition(cc.p(0,78))
                -- tp:setScaleY(0.3)
                tp:setOpacity(51)
                -- tp:setVisible(false)
            else
                tp:setOpacity(178)
                tp:setPosition(cc.p(0,self.m_bgOffy))
            end
            n:addChild(tp)
            table.insert(n.m_elements,tp) -- 1,2
        end

        for _,v in ipairs(lbs) do
            local label = cc.LabelTTF:create('', "Helvetica", v[1])
            n:addChild(label)
            label:setAnchorPoint(cc.p(0,0.5))
            label:setPosition(v[2])

            table.insert(n.m_elements,label) -- 3,4
        end
        table.insert(n.m_elements,lineRoot) -- 5

    else
        local sprFrame = CCLoadSprite:loadResource(colorName)
        if sprFrame then
            n.m_elements[1]:setSpriteFrame(sprFrame)
        end
    end

    table.insert(self.m_inUse,n)
    n:retain()
    return n
end

function ActivityCalendarCell3:setNodePosX( n,px )
    local lineRoot = n.m_elements[5]
    n:setPositionX(px)
    lineRoot:setPositionX(-px)
end

function ActivityCalendarCell3:releaseToPool( node )
    table.insert(self.m_nodePool,node)
end

function ActivityCalendarCell3:makeVerticalSplitLine( n )
    local showDays = ActivityCalendarCtrlInst:getShowDays()
    local lineRoot = cc.Node:create()
    n:addChild(lineRoot)

    -- calendar_dise3.png
    local vlineRes = "calendar_dise1.png"
    -- "calendar_dise3.png"
    -- self:getColorById(4)
    for i=1,showDays-1 do
        local spr = CCLoadSprite:call("createScale9Sprite", vlineRes)
        if spr then
            spr:setContentSize(cc.size(10,60))
            spr:setScaleX(0.3)
            spr:setPosition(cc.p(i*unitWidth,60))
            lineRoot:addChild(spr)
        end
    end
    return lineRoot
end

function ActivityCalendarCell3:convetConsecsToPostionX( consecs )
    if not table.isNilOrEmpty(consecs) then
        local r = {}
        for _,v in ipairs(consecs) do
            local start,len = unpack(v)
            local sx = (start - 1)* unitWidth
            local ex = sx + len * unitWidth
            table.insert(r,{sx,ex})
        end
        self.m_consecPosition = r
    end
end

function ActivityCalendarCell3:refreshCell(info, idx)
    -- self:removeAllChildren()

    for i=1,#self.m_inUse do
        local n = table.remove(self.m_inUse)
        n:release()
        table.insert(self.m_nodePool,n)
    end


    self:setContentSize(cc.size(self.width, self.height))
    self.info = info
    self.actSp = {}
    self.selectSp = {}

    local colorId = tonumber(info.colour)
    -- self.m_colorOrder[math.numInRange(idx%3 + 1,1,3)]

    local consecs = self:checkConsective(info)
    self:convetConsecsToPostionX(consecs)

    for _,v in ipairs(consecs) do
        local start,len,st_mark,en_mark,openFlag = unpack(v)
        colorId = openFlag and colorId or 4
        local n = self:getNodeFromPool(colorId)

        local sp1,sp2,txt1,txt2 = unpack(n.m_elements)

        local px = (start - 1) * unitWidth
        -- sp1:setPositionX(px)
        -- sp2:setPositionX(px)
        -- n:setPositionX(px)
        self:setNodePosX(n,px)

        local length = len * unitWidth
        sp1:setContentSize(cc.size(length,unitHeight-self.m_bgOffy - 3))
        -- sp2:setContentSize(cc.size(length,27))
        sp2:setContentSize(cc.size(length,32))

        txt1:setString(string.lstrip(st_mark,'0') .."-".. string.lstrip(en_mark,'0'))
        
        --[[
            160659=进行中
            164070=暂未开启
        ]]
        local langId = openFlag and '160659' or '164070'
        if openFlag then
            local showTxt = v.invalid_info or getLang(langId)
            txt2:setString(showTxt)
        else
            txt2:setString(getLang(langId))
        end

    end


    -- for index, actId in ipairs(info or {}) do
    --     local bg = "calendar_dise2"
    --     if index % 2 == 0 then bg = "calendar_dise1" end
    --     local bg = CCLoadSprite:call("createScale9Sprite", bg .. ".png")
    --     bg:setContentSize(cc.size(unitWidth, unitHeight))
    --     bg:ignoreAnchorPointForPosition(false)
    --     bg:setAnchorPoint(ccp(0, 0))
    --     --bg:setBlendFunc(cc.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA))
    --     bg:setPositionX(unitWidth * (index - 1))
    --     if not isAndroid() then bg:setOpacity(178) end
    --     self:addChild(bg)
    --     table.insert(self.actSp, bg)
    -- end

    -- local now = GlobalData:call("getTimeStamp")
    -- local mark = os.date("!%a;%b;%d", now)

    -- if info.mark == mark then
    --     local bg = CCLoadSprite:call("createScale9Sprite", "calendar_dise3.png")
    --     -- local bg = CCLoadSprite:createSprite("calendar_dise3.png")
    --     -- bg:setScale(64, 8)
    --     bg:setContentSize(cc.size(self.width, self.height))
    --     bg:setBlendFunc(cc.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA))
    --     bg:ignoreAnchorPointForPosition(false)
    --     bg:setAnchorPoint(ccp(0, 0))
    --     self:addChild(bg)
    -- end

    -- for index, actId in ipairs(info or {}) do
    --     local sp = CCLoadSprite:call("createScale9Sprite", "BG_tongyongbaikuai.png")
    --     sp:setContentSize(cc.size(unitWidth - 54, unitHeight))
    --     sp:ignoreAnchorPointForPosition(false)
    --     sp:setColor(cc.c3b(255, 185, 62))
    --     sp:setOpacity(168)
    --     sp:setAnchorPoint(ccp(0, 0))
    --     sp:setPositionX(unitWidth * (index - 1) + 27)
    --     sp:setVisible(false)
    --     self:addChild(sp)
    --     table.insert(self.selectSp, sp)

    --     if actId ~= "-1" then
    --         local icon = "calendar_" .. actId
    --         if actId == "57000" then
    --             icon = "Ativity_iconLogo_1"
    --         elseif actId == "57337" then
    --             icon = "Ativity_iconLogo_16"
    --         elseif actId == "57338" then
    --             icon = "Ativity_iconLogo_17"
    --         elseif actId == "57002" then
    --             icon = "Ativity_iconLogo_3"
    --         elseif actId == "57155" then
    --             icon = "Ativity_iconLogo_18"
    --         elseif actId == "57386" then
    --             icon = "Ativity_iconLogo_12"
    --         end
    --         local iconSp = CCLoadSprite:createSprite(icon .. ".png")
    --         iconSp:setPosition(unitWidth * (index - 0.5), unitHeight / 2)
    --         CCCommonUtilsForLua:call("setSpriteMaxSize", iconSp, 68, true)
    --         self:addChild(iconSp)
    --     end
    -- end

    -- local line = CCLoadSprite:call("createScale9Sprite", "DEC_fengexian02.png")
    -- line:setContentSize(cc.size(self.width, 4))
    -- line:ignoreAnchorPointForPosition(false)
    -- line:setAnchorPoint(ccp(0, 0))
    -- line:setScaleY(0.8)
    -- line:setOpacity(68)
    -- self:addChild(line) 
    -- self:checkSelect()
end

function ActivityCalendarCell3:checkSelect()
    local show, idx = self.info.selectCb(self)
    for index, sp in ipairs(self.selectSp) do
        if index == idx + 1 then
            sp:setVisible(true)
        else
            sp:setVisible(false)
        end
    end
end

function ActivityCalendarCell3:onEnter()
    registerScriptObserver(self, self.checkSelect, "calendar.select")
end

function ActivityCalendarCell3:onExit()
    unregisterScriptObserver(self, "calendar.select")

    for _,v in ipairs(self.m_inUse) do
        v:release()
    end
end

function ActivityCalendarCell3:getDate()
    return self.info.date
end

function ActivityCalendarCell3:onTouchBegan(x, y)
    if isTouchInside(self, x, y) then 
        self.touchPoint = ccp(x, y)
        return true
    end
end

function ActivityCalendarCell3:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        return 
    end

    if table.isNilOrEmpty(self.m_consecPosition) then
        return
    end

    local p2 = self:convertToNodeSpace(cc.p(x,y))

    local inPos = false
    for _,v in ipairs(self.m_consecPosition) do
        if p2.x >= v[1] and p2.x <= v[2] then
            inPos = true
            break
        end
    end

    if not inPos then
        return
    end

    local actId = ActivityCalendarCtrlInst:findActId(self.info)
    ActivityCalendarCtrlInst:showActivityDetailView(actId)
end

return ActivityCalendarCell3