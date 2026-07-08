-- 新联盟据点_详情弹层（占位，可接 NewWorldNeuralNetController 数据）



local NewWorldNeuralDetails = class("NewWorldNeuralDetails",
    function()
        return PopupBaseView:create()
    end
)
NewWorldNeuralDetails.__index = NewWorldNeuralDetails

local NewWorldNeuralControllerModule = require("game.NewWorldNeural.NewWorldNeuralController")
local NeuralController = NewWorldNeuralControllerModule.getInstance()
local OpState = NewWorldNeuralControllerModule.OpState
local FieldKey = NewWorldNeuralControllerModule.FieldKey

--- 与 newWorldNeuralTile 一致：状态标签颜色
local function getOpStateLabelColorC3b(opState)
    local s = tonumber(opState)
    if s == OpState.OpenUnclaimed or s == OpState.OccupiedContesting or s == OpState.OccupiedPostShield then
        return utils.c3bFromColorKey("D52B2B")
    end
    return utils.c3bFromColorKey("BCBCBC")
end

local function getLocalOpStateDisplayLangId(opState)
    if tonumber(opState) == OpState.OccupiedContesting then
        return "53169906"
    end
    return NewWorldNeuralControllerModule.getOpStateDisplayLangId(opState)
end

local function getCityInfoProperty(cityInfo, key)
    if not cityInfo then
        return ""
    end
    if cityInfo.getProperty then
        return cityInfo:getProperty(key) or ""
    end
    return cityInfo[key] or ""
end

local ALLIANCE_FLAG_DISPLAY_SIZE = 40

local function normalizePngName(name)
    name = tostring(name or "")
    if name ~= "" and not string.find(name, "%.png$") then
        name = name .. ".png"
    end
    return name
end
--allianceAbbr
function NewWorldNeuralDetails:create(param)
    CCLoadSprite:call("loadDynamicResourceByName", "NeutralOp_face")
    local view = NewWorldNeuralDetails.new()
    Drequire("game.NewWorldNeural.NewWorldNeuralDetails_ui"):create(view, 0)
    if view:initView(param) then
        return view
    end
end

function NewWorldNeuralDetails:setRootContentVisible(visible)
    local root = self.ui and (self.ui.nodeccb or self.ui.m_pLayer1)
    if root and not tolua.isnull(root) then
        root:setVisible(visible)
    end
end

--- 与 newWorldNeuralTile:createBuildingView 一致：luaxml_neutralOp.pic 换图
function NewWorldNeuralDetails:applySpritePicFromConfig()
    local spr = self.ui.m_pSpritePic
    if not spr or not self.config then
        return
    end
    local pic = self.config.pic
    if not pic or pic == "" then
        return
    end
    CCLoadSprite:call("loadDynamicResourceByName", "NeutralOp_face")
    local fileName = pic
    if not string.find(fileName, "%.png$") then
        fileName = fileName .. ".png"
    end
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(fileName)
    if frame then
        spr:setSpriteFrame(frame)
        return
    end
    local sf = CCLoadSprite:call("getSF", fileName)
    if sf then
        spr:setSpriteFrame(sf)
    end
end

function NewWorldNeuralDetails:setAllianceDisplay(abbr, name, flagName, showFlag)
    local labelAb = self.ui and self.ui.m_pLabelAbName
    if not labelAb or tolua.isnull(labelAb) then
        return
    end
    abbr = tostring(abbr or "")
    name = tostring(name or "")
    local displayName = getLang("53169828")
    if abbr ~= "" and name ~= "" then
        displayName = "[" .. abbr .. "]" .. name
    elseif name ~= "" then
        displayName = name
    elseif abbr ~= "" then
        displayName = "[" .. abbr .. "]"
    end
    labelAb:setString(displayName)

    local flagNode = labelAb:getParent()
    if flagNode and flagNode.getChildByTag and flagNode:getChildByTag(10001) then
        flagNode:removeChildByTag(10001)
    end
    flagName = normalizePngName(flagName)
    if not flagNode or not showFlag then
        labelAb:setPositionX(10)
        return
    end
    if flagName == "" then
        flagName = "Allance_flay.png"
    end
    local flag = AllianceFlagPar:call("create", flagName)
    flag = tolua.cast(flag, "cc.Node")
    if flag then
        local occTittle = self.ui.m_pLabelOccTittle
        local occX = (occTittle and not tolua.isnull(occTittle)) and occTittle:getPositionX() or 0
        local labelY = labelAb:getPositionY()
        local flagSize = flag:getContentSize()
        local fw = (flagSize and flagSize.width and flagSize.width > 0) and flagSize.width or ALLIANCE_FLAG_DISPLAY_SIZE
        local fh = (flagSize and flagSize.height and flagSize.height > 0) and flagSize.height or ALLIANCE_FLAG_DISPLAY_SIZE
        local scale = math.min(ALLIANCE_FLAG_DISPLAY_SIZE / fw, ALLIANCE_FLAG_DISPLAY_SIZE / fh)
        local flagW = fw * scale
        flag:setTag(10001)
        flag:setScale(scale)
        flag:setPosition(occX + flagW * 0.5, labelY - 1)
        flagNode:addChild(flag)
        labelAb:setPositionX(occX + flagW + 2)
    end
end

function NewWorldNeuralDetails:applyAllianceInfo()
    
     
     local allianceId = getCityInfoProperty(self.m_cityInfo, "allianceId")
     if allianceId == "" then
        self:setAllianceDisplay("", "", "", false)
        return
     end
 
    local abbr = getCityInfoProperty(self.m_cityInfo, "allianceAbbr")
    local name = getCityInfoProperty(self.m_cityInfo, "allianceName")
    local flagName = getCityInfoProperty(self.m_cityInfo, "pic")
     
    
    local hasAlliance = allianceId ~= ""
    self:setAllianceDisplay(abbr, name, flagName, hasAlliance)
    -- if allianceId ~= "" and (abbr == "" or name == "" or flagName == "") then
    --     self:requestAllianceInfoById(allianceId)
    -- end
end

function NewWorldNeuralDetails:requestAllianceInfoById(allianceId)
    if self._requestedAllianceId == allianceId then
        return
    end
    self._requestedAllianceId = allianceId
    local GetAllianceListCommand = Drequire("game.command.GetAllianceListCommand")
    local callback = function(data)
        if not data or not data.list then
            return
        end
        for _, info in pairs(data.list) do
            if tostring(info.uid or "") == tostring(allianceId) then
                self:setAllianceDisplay(info.abbr, info.alliancename, info.icon, true)
                return
            end
        end
    end
    local cmd = GetAllianceListCommand.create("", allianceId, 1, 1, callback)
    cmd:send()
end

function NewWorldNeuralDetails:cacheDefaultStateTimeLayout()
    local st = self.ui.m_pLabelState
    local tm = self.ui.m_pLabelTime
    if not st or tolua.isnull(st) or not tm or tolua.isnull(tm) then
        return
    end
    self._defaultStatePos = ccp(st:getPosition())
    self._defaultStateAnchor = ccp(st:getAnchorPoint())
    self._defaultTimePos = ccp(tm:getPosition())
end

--- m_pLabelTime 展示条件与定时器一致：非「可争夺」且 endTime > 0；不展示时 m_pLabelState 保持 CCB 的 x、仅 y 取状态行与时间行 y 的中点
function NewWorldNeuralDetails:applyStateTimeLayout()
    local st = self.ui.m_pLabelState
    local tm = self.ui.m_pLabelTime
    if not st or tolua.isnull(st) or not tm or tolua.isnull(tm) then
        return
    end
    if not self._defaultStatePos then
        self:cacheDefaultStateTimeLayout()
    end
    if not self._defaultStatePos then
        return
    end
    local t = tonumber(self.endTime) or 0
    local showTime = (self.m_opState ~= OpState.OpenUnclaimed) and (t > 0)
    if showTime then
        tm:setVisible(true)
        st:setAnchorPoint(self._defaultStateAnchor)
        st:setPosition(self._defaultStatePos)
        tm:setPosition(self._defaultTimePos)
        tm:setString(CC_SECTOA(t))
    else
        tm:setVisible(false)
        st:setAnchorPoint(self._defaultStateAnchor)
        local yState = self._defaultStatePos.y
        local yTime = self._defaultTimePos.y
        local cy = (yState + yTime) * 0.5
        st:setPosition(self._defaultStatePos.x, cy)
    end
end

function NewWorldNeuralDetails:initView(param)
    self:setRootContentVisible(false)
    if self.ui and self.ui.m_pNode14 then
        self.ui.m_pNode14:setVisible(false)
    end

    self.m_param = (param and param.luaMap) or param or {}
    self.m_cityInfo = param and param.cityInfo

    self.m_opState = tonumber(self.m_param[FieldKey.opState])
    local opConfigId = self.m_param[FieldKey.opConfigId]
    self.config = NeuralController:getBuildInfo(opConfigId)

    if self.ui.m_titleTxt and not tolua.isnull(self.ui.m_titleTxt) then
        self.ui.m_titleTxt:setString(getLang("53169826"))
    end
    if self.ui.m_pLabelOccTittle and not tolua.isnull(self.ui.m_pLabelOccTittle) then
        self.ui.m_pLabelOccTittle:setString(getLang("53169827"))
    end
    self:applyAllianceInfo()
    if self.config and self.config.name then
        if self.ui.m_pLabelName and not tolua.isnull(self.ui.m_pLabelName) then
            self.ui.m_pLabelName:setString(getLang(self.config.name))
        end
    end
    self:applySpritePicFromConfig()

    if self.m_opState ~= OpState.OpenUnclaimed then
        local et = tonumber(self.m_param[FieldKey.et])
        self.endTime = et and (et - getTimeStamp()) or 0
    else
        self.endTime = 0
    end

    self:cacheDefaultStateTimeLayout()

    local langId = getLocalOpStateDisplayLangId(self.m_opState)
    if self.ui.m_pLabelState and not tolua.isnull(self.ui.m_pLabelState) then
        self.ui.m_pLabelState:setString(getLang(langId))
        local c3b = getOpStateLabelColorC3b(self.m_opState)
        if c3b then
            self.ui.m_pLabelState:setColor(c3b)
        end
    end

    if self.m_opState ~= OpState.OpenUnclaimed and (tonumber(self.endTime) or 0) > 0 then
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
    end

    self:applyStateTimeLayout()

    performWithDelay(self, function()
        self:refreshDesUI()
        self:setRootContentVisible(true)
    end, 0)

    return true
end

--- 第 9 段依赖 requestMultiRewardData，返回后发 MSG_GET_MULTY_REWARD_DETAIL_BACK，与 AbyssWarRulesView 一致在回调里重刷
function NewWorldNeuralDetails:refreshDesUI()
    if self.config and self.config.des and tostring(self.config.des) ~= "" then
        self:setDes(self.config.des)
    end
end

--- des："|" 分隔 9 段多语言 / 第 9 段为逗号 reward id
--- 与 MixedLayoutDesCtl.getMixeViewByMixId + AbyssWarRulesView:refreshUI 同一套：item 内 posY 累加、标题 setPosition(0,-posY-10) 其它 (0,-posY)，再 layer + item 置 (w/2,posY)；子块 x 用 -w/2 与 createText 的 -viewSize.width/2 对齐
function NewWorldNeuralDetails:setDes(des)
    if not des or des == "" or not self.ui.m_pNode14 then
        return
    end
    local strArr = string.split(des, "|")
    CCLoadSprite:call("loadDynamicResourceByName", "NeutralOp_face")

    self.ui.m_pNode14:setVisible(true)
    self.ui.m_pNode14:removeAllChildren()

    -- 以 m_pNode14 为槽；若 CCB 里宽度过小（常见占位 50），文案/富文本会不显示，用父节点宽或兜底宽作为实际可视与排版宽度
    local function resolveScrollViewRect()
        local w, h = 0, 0
        local host = self.ui.m_pNode14
        if host and host.getContentSize then
            local cs = host:getContentSize()
            if cs then
                w, h = cs.width, cs.height
            end
        end
        if w < 1 or h < 1 then
            w, h = 630, 420
        elseif w < 120 then
            if host.getParent and host:getParent().getContentSize then
                local p = host:getParent()
                local cs = p:getContentSize()
                if cs and cs.width and cs.width > w then
                    w = math.min(cs.width, 800)
                end
            end
            if w < 120 then
                w = 630
            end
        end
        if h < 50 then
            h = 420
        end
        return w, h
    end

    local viewW, viewH = resolveScrollViewRect()
    self.viewSize = cc.size(viewW, viewH)
    self.ui.m_pNode14:setContentSize(self.viewSize)

    -- 段与段之间 Y 向间距，避免多行/富文本与上下块测高偏紧时重叠
    local DES_BLOCK_GAP = 14
    -- 正文/次标题/富文本左右留白，与条内居中的标题区分，视觉左对齐
    local TEXT_H_MARGIN = 10

    --- 1,4,7 标题+底图：与可视宽度一致，文字在条内水平居中
    local function createTitleRow(langId, w)
        local text = getLang(langId)
        local label = cc.Label:createWithSystemFont(text, "Helvetica", 18, cc.size(0, 0))
        label:setColor(cc.c3b(0xB6, 0x9E, 0x77))
        label:setAnchorPoint(0.5, 0.5)
        local lh = label:getContentSize().height
        local bg = CCLoadSprite:call("createSprite", "neutral_judian_biaotidi.png")
        bg:setAnchorPoint(0.5, 0.5)
        local bw, bh = bg:getContentSize().width, bg:getContentSize().height
        local targetW = w
        if bw > 0 then
            bg:setScaleX(targetW / bw)
        end
        local rowH = math.max(lh + 16, bh * (bg:getScaleY() or 1))
        local wrap = cc.Node:create()
        wrap:setContentSize(w, rowH)
        label:setPosition(w * 0.5, rowH * 0.5)
        bg:setPosition(w * 0.5, rowH * 0.5)
        wrap:addChild(bg, 0)
        wrap:addChild(label, 1)
        return wrap, rowH
    end

    --- 2,5 次标题 左对齐（全宽行内从 TEXT_H_MARGIN 起排，与富文本同左缘）
    local function createSubTitleRow(langId, w, strIndex)
        local textW = math.max(1, w - 2 * TEXT_H_MARGIN)
        local lab = cc.Label:createWithSystemFont(getLang(langId), "Helvetica", 18, cc.size(textW, 0))
        local c = (strIndex == 2) and cc.c3b(0x12, 0xC3, 0x26) or cc.c3b(0xBC, 0xBC, 0xBC)
        lab:setColor(c)
        lab:setAnchorPoint(0, 1)
        local lh = lab:getContentSize().height
        local wrap = cc.Node:create()
        wrap:setContentSize(w, lh)
        lab:setPosition(TEXT_H_MARGIN, lh)
        wrap:addChild(lab)
        return wrap, lh
    end

    --- 3,6,8 富文本：收窄排版宽度 + false,false 为左对齐；整行仍占 w 以便与上面对齐
    local function createRichRow(langId, w)
        local contentW = math.max(1, w - 2 * TEXT_H_MARGIN)
        local raw = getLang(langId)
        -- 第4、5参：水平不居中、不右对齐 => 左对齐（与 utilityFunc / RacingBattleLogCell 等一致）
        local rich = IFHyperlinkText:call("create", raw, cc.size(contentW, 0), false, false)
        if not rich then
            return nil, 0
        end
        rich:setAnchorPoint(0, 1)
        local wrap = cc.Node:create()
        wrap:addChild(rich)
        rich:setPosition(0, 0)
        local h = rich:getContentSize().height
        if h < 1 and rich.getBoundingBox then
            h = rich:getBoundingBox().height
        end
        h = math.max(1, h)
        wrap:setContentSize(w, h)
        rich:setPosition(TEXT_H_MARGIN, h)
        return wrap, h
    end

    -- 与 utils.tryReqMuiltReward / game.utils.reqMultiReward：getCachedRewardData 每次一个 id；requestMultiRewardData 传待拉取的 id 数组（字符串，与 C++ 回包 tostring 一致）
    local function parseRewardIdList(rewardInput)
        local out = {}
        if rewardInput == nil then
            return out
        end
        if type(rewardInput) == "table" then
            for _, p in ipairs(rewardInput) do
                local s = tostring(p):gsub("^%s+", ""):gsub("%s+$", "")
                if s ~= "" and tonumber(s) then
                    table.insertUnique(out, s)
                end
            end
            return out
        end
        for _, p in ipairs(string.split(tostring(rewardInput), ",")) do
            local s = p:gsub("^%s+", ""):gsub("%s+$", "")
            if s ~= "" and tonumber(s) then
                table.insertUnique(out, s)
            end
        end
        return out
    end

    --- 9 拉取+网格摆放
    local function createRewardFromIds(rewardInput, w)
        local idList = parseRewardIdList(rewardInput)
        if #idList == 0 then
            return nil, 0
        end
        local allData, pending = {}, {}
        for _, id in ipairs(idList) do
            local rwd = GlobalData:call("getCachedRewardData", id)
            local rwdData = arrayToLuaTable(rwd)
            if #rwdData == 0 then
                table.insert(pending, id)
            else
                for _, reward in ipairs(rwdData) do
                    table.insert(allData, reward)
                end
            end
        end
        if #pending > 0 then
            GlobalData:call("shared"):call("requestMultiRewardData", pending)
        end
        if #allData == 0 then
            return nil, 0
        end
        local itemSize = cc.size(90, 90)
        local line = 5
        local node = cc.Node:create()
        local layerSize = cc.size(itemSize.width * line, itemSize.height * math.ceil(#allData / 5))
        node:setContentSize(layerSize)
        node:setAnchorPoint(cc.p(0.5, 0))
        local cellMod = "game.FestivalActivities.FestivalActivitiesRewardCell"
        for i, v in ipairs(allData) do
            local item = Drequire(cellMod).create()
            item:refreshCell(v)
            node:addChild(item)
            item:setAnchorPoint(cc.p(0, 0))
            item:setPosition(cc.p(
                (i - 1) % line * itemSize.width,
                layerSize.height - math.floor((i - 1) / line) * itemSize.height - itemSize.height
            ))
        end
        local h = node:getContentSize().height
        local wrap = cc.Node:create()
        wrap:setContentSize(w, h)
        node:setPosition(w * 0.5, 0)
        node:setAnchorPoint(0.5, 0)
        wrap:addChild(node)
        return wrap, h
    end

    local hasFirstControlled = tonumber(self.m_param.hasFirstControlled)

    -- MixedLayoutDesCtl.getMixeViewByMixId 同款累加，并在每段前加 DES_BLOCK_GAP 拉开 Y 向距离
    local item = cc.Node:create()
    local posY = 0
    for i = 1, #strArr do
        -- 非首次占领时隐藏第 8、9 段
        if hasFirstControlled == 1 and (i == 7 or i == 8 or i == 9) then
        else
        local id = strArr[i]
        if not id or tostring(id) == "" then
        elseif i == 1 or i == 4 or i == 7 then
            local n, h = createTitleRow(id, viewW)
            if n and h and h > 0 then
                if posY > 0 then
                    posY = posY + DES_BLOCK_GAP
                end
                posY = posY + h
                item:addChild(n)
                n:setPosition(-viewW * 0.5, -posY - 10)
            end
        elseif i == 2 or i == 5 then
            local n, h = createSubTitleRow(id, viewW, i)
            if n and h and h > 0 then
                if posY > 0 then
                    posY = posY + DES_BLOCK_GAP
                end
                posY = posY + h
                item:addChild(n)
                n:setPosition(-viewW * 0.5, -posY)
            end
        elseif i == 3 or i == 6 or i == 8 then
            local n, h = createRichRow(id, viewW)
            if n and h and h > 0 then
                if posY > 0 then
                    posY = posY + DES_BLOCK_GAP
                end
                posY = posY + h
                item:addChild(n)
                n:setPosition(-viewW * 0.5, -posY)
            end
        elseif i == 9 then
            local n, h = createRewardFromIds(id, viewW)
            if n and h and h > 0 then
                if posY > 0 then
                    posY = posY + DES_BLOCK_GAP
                end
                posY = posY + h
                item:addChild(n)
                n:setPosition(-viewW * 0.5, -posY)
            end
        end
        end -- end of hasFirstControlled check
    end

    if posY <= 0 then
        return
    end

    -- AbyssWarRulesView:refreshUI
    local layer = cc.Layer:create()
    layer:addChild(item)
    layer:setContentSize(cc.size(viewW, posY))
    item:setPosition(cc.p(viewW * 0.5, posY))

    local scroll = cc.ScrollView:create()
    scroll:setViewSize(self.viewSize)
    scroll:setScale(1.0)
    -- 标准 CCNode 子节点 (0,0) 在父 m_pNode14 左下；用 anchor 去平移会把自己挪到负坐标，整区被裁掉，文本不显示
    scroll:setPosition(cc.p(0, 0))
    scroll:setAnchorPoint(cc.p(0, 0))
    scroll:ignoreAnchorPointForPosition(true)
    scroll:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scroll:setClippingToBounds(true)
    -- 与 multiRewardScroll 等一致：Bounce 开启；false 时 setContentOffset 会强夹 min/max，异常尺寸下可能拖不动
    scroll:setBounceable(true)
    scroll:setTouchEnabled(true)
    self.ui.m_pNode14:addChild(scroll, 20)
    scroll:addChild(layer)
    scroll:setContentSize(layer:getContentSize())
    if viewH then
        local toHeight = layer:getContentSize().height
        scroll:setContentOffset(cc.p(0, viewH - toHeight))
    end
    if scroll.updateInset then
        scroll:updateInset()
    end
end
function NewWorldNeuralDetails:updateTime(dt)
    if self.m_opState == OpState.OpenUnclaimed then
        self:closeSchedule()
        self:applyStateTimeLayout()
        return
    end
    local t = tonumber(self.endTime) or 0
    if t > 0 then
        self.endTime = t - 1
    end
    if (tonumber(self.endTime) or 0) <= 0 then
        self:closeSchedule()
    end
    self:applyStateTimeLayout()
end

function NewWorldNeuralDetails:onEnter()
    registerScriptObserver(self, self.refreshDesUI, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function NewWorldNeuralDetails:closeSchedule()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        self.v_scheduleId = nil
    end
end

function NewWorldNeuralDetails:onExit()
    self:closeSchedule()
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function NewWorldNeuralDetails:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function NewWorldNeuralDetails:onBackCommon()
    self:playClickSound()
    self:call("closeSelf")
end
function NewWorldNeuralDetails:onInfoClick()
    self:playClickSound()
    local params = {}
    params.title = getLang("53119871")
    params.info = getLang("53169829")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end 
return NewWorldNeuralDetails
