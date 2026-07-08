local WorldCupCompetitionOrdinary = class("WorldCupCompetitionOrdinary", function()
    return CCNode:create()
end)
local WorldCupCompetitionCtl = require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance()
local GroupBtnCell = class("GroupBtnCell", function()
	return cc.Layer:create()
end)

-- 区域内列表在 ScrollView 内滑动时，位移超过该阈值视为滚动，不当作点击
local GROUP_BTN_CELL_SCROLL_THRESHOLD = 22

local LEVEL_MAX_COUNT = 6 --等级数量 最多5个等级

--- YYYY-MM-DD 展示为 MM-DD，其它字符串原样返回
local function formatWorldCupScheduleDateLabel(name)
    if string.isNilOrEmpty(name) then
        return ""
    end
    local parts = string.split(tostring(name), "-")
    if #parts == 3 then
        return parts[2] .. "-" .. parts[3]
    end
    return tostring(name)
end

--- 同一比赛日分组唯一键（name + guessTime）
local function worldCupGroupKey(g)
    if not g then
        return ""
    end
    return tostring(g.name or "") .. "_" .. tostring(g.guessTime or "")
end

local function normalizeGroupTimeSec(v)
    local n = tonumber(v) or 0
    if n > 9999999999 then
        n = math.floor(n / 1000)
    end
    return n
end

local TOP_GROUP_TAB_COUNT = 4

--- 默认页签起点：优先「进行中」当日，否则第一个未开始日，否则末尾往前取
local function findDefaultGroupStartIndex(groupList)
    local now = getTimeStamp()
    for i = 1, #groupList do
        local g = groupList[i]
        local guessTime = normalizeGroupTimeSec(g.guessTime)
        local guessEndTime = normalizeGroupTimeSec(g.guessEndTime)
        if guessTime <= now and guessEndTime > now then
            return i
        end
    end
    for i = 1, #groupList do
        if normalizeGroupTimeSec(groupList[i].guessTime) > now then
            return i
        end
    end
    return math.max(1, #groupList - TOP_GROUP_TAB_COUNT + 1)
end

--- 从 startIdx 起连续取最多 count 条（已排序：当日 + 后续未开始场次）
local function buildTopGroupFromStartIndex(groupList, startIdx, count)
    local top = {}
    count = count or TOP_GROUP_TAB_COUNT
    startIdx = math.max(1, startIdx or 1)
    for j = 0, count - 1 do
        local g = groupList[startIdx + j]
        if g then
            top[#top + 1] = g
        end
    end
    return top
end

local function topGroupContainsKey(topList, key)
    for i = 1, #topList do
        if worldCupGroupKey(topList[i]) == key then
            return true
        end
    end
    return false
end

--- 扩展页签列表：排除顶部 4 个页签已展示的日期
local function buildExtendedGroupList(allList, topList)
    local out = {}
    for i = 1, #(allList or {}) do
        local g = allList[i]
        if g and not topGroupContainsKey(topList, worldCupGroupKey(g)) then
            out[#out + 1] = g
        end
    end
    return out
end

--- 扩展页签选中：新日期占第 1 页签；上一次扩展选中不再保留；第 2~4 为默认窗口最近 3 个比赛日
local function buildTopGroupAfterExtendedPick(allList, defaultStartIdx, picked)
    local top = {}
    if picked then
        top[#top + 1] = picked
    end
    for j = 0, TOP_GROUP_TAB_COUNT - 1 do
        if #top >= TOP_GROUP_TAB_COUNT then
            break
        end
        local g = allList[(defaultStartIdx or 1) + j]
        if g and not topGroupContainsKey(top, worldCupGroupKey(g)) then
            top[#top + 1] = g
        end
    end
    return top
end

function GroupBtnCell:create(idx,fun,data)
	local node = GroupBtnCell.new()
	if (node:initNode(idx,fun,data)) then
		return node
    end
    return nil
end

function GroupBtnCell:initNode(idx,fun,data)

    local ret = true;
    -- local proxy = cc.CCBProxy:create()
    -- self.node = CCBReaderLoad("GroupBtnCell.ccbi", proxy, self)
    -- self:addChild(self.node)
   -- self:setContentSize(CCSize(187.2, 60.8))    
    self.m_idx = idx
	self.m_fun = fun
  	local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

	local iconSpr = CCLoadSprite:call("createScale9Sprite","Common666_butten_lan2.png")
	CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, CCSize(187.2, 40), true)
	iconSpr:setAnchorPoint(cc.p(0,1))
	iconSpr:setScaleY(0.8)
	self:addChild(iconSpr)
    self.m_spr = iconSpr
  
	
	
	local itemNum = cc.Label:create()
	self:addChild(itemNum)
	itemNum:setSystemFontSize(18)

	itemNum:setString(formatWorldCupScheduleDateLabel(data.name or ""))
	itemNum:setAnchorPoint(0.5, 0.5)
	itemNum:setPosition(cc.p(90,-30))
	self.m_name = itemNum
    return ret
end

function GroupBtnCell:changeSprite(index)
	if self.m_idx == index then
		self.m_name:setColor(cc.c3b(251,235,187))
		self.m_spr:setSpriteFrame(CCLoadSprite:call("loadResource", "Common666_butten_cheng2.png"))
	else
		self.m_name:setColor(cc.c3b(190,192,195))
		self.m_spr:setSpriteFrame(CCLoadSprite:call("loadResource", "Common666_butten_lan2.png"))
	end
end


function GroupBtnCell:onEnter()
    
end

function GroupBtnCell:onExit()
    
end

function GroupBtnCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.m_dragCancelClick = false
    if isTouchInsideVis( self.m_spr, x, y) then
        return true
    end
    return false
end

function GroupBtnCell:onTouchMoved(x, y)
    if self.m_dragCancelClick then
        return
    end
    local dx = x - (self.touchx or x)
    local dy = y - (self.touchy or y)
    if dx * dx + dy * dy >= GROUP_BTN_CELL_SCROLL_THRESHOLD * GROUP_BTN_CELL_SCROLL_THRESHOLD then
        self.m_dragCancelClick = true
    end
end

function GroupBtnCell:onTouchEnded(x, y)
    if self.m_dragCancelClick then
        return
    end
    if isTouchInsideVis( self.m_spr, x, y)  then
        if self.m_fun then
			self.m_fun(self.m_idx)
		end
    end
end

local WorldCupCompetitionItem = class("WorldCupCompetitionItem", function() return CCLayer:create() end )
local MSG_MATCH_GUESS_INFO = "fifa2026WorldCupGuess.match"
-- 与 GroupBtnCell 一致：列表滑动时不触发竞猜选项点击
local WC_MATCH_ITEM_SCROLL_THRESHOLD = 22

function WorldCupCompetitionItem:create(data, idx)
    local node = WorldCupCompetitionItem.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionNItem_ui"):create(node)
    node:initNode(data, idx)
    return node
end

function WorldCupCompetitionItem:initNode(data, idx)
    self.m_state = ""
    self.m_matchId = ""
    self.m_itemIndex = idx or 1

    local touchLayer = cc.Layer:create()
    touchLayer:setContentSize(self:getContentSize())
    touchLayer:setAnchorPoint(ccp(0, 0))
    touchLayer:setPosition(ccp(0, 0))
    self:addChild(touchLayer, 999)

    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        elseif eventType == "ended" then
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

    self:refreshCell(data, idx)
end

function WorldCupCompetitionItem:refreshCell(data, idx)
    data = data or {}
    if table.isNilOrEmpty(data) then return end
    self.m_itemIndex = idx or self.m_itemIndex or 1
    self.m_state = "HOME"
    self.m_matchId = tostring(data.matchId or "")
    local total = (tonumber(data.HOME) or 0) + (tonumber(data.DRAW) or 0) + (tonumber(data.AWAY)or 0)
    local scale = 0
 
    if idx == 1 then
        self.ui.m_winLab:setString(getLang("53171905"))
        
        scale =  total > 0 and (tonumber(data.HOME) or 0)/total or 0
        
    elseif idx == 2 then
        self.ui.m_winLab:setString(getLang("53171906"))
        
        self.m_state = "DRAW"
        scale =  total > 0 and (tonumber(data.DRAW) or 0)/total or 0
        --self.ui.m_personLab:setString(tostring(scale*100).."%")
        
    elseif idx == 3 then
        self.ui.m_winLab:setString(getLang("53171907"))
        
        self.m_state = "AWAY"
        scale =  total > 0 and (tonumber(data.AWAY) or 0)/total or 0
        --self.ui.m_personLab:setString(tostring(scale*100).."%")
    end
 

    self.ui.m_personLab:setString(tostring(math.floor(scale*100)).."%")
    self.m_touchEnable = true
    self.ui.m_progressBg:setScaleX(scale)
    self.ui.m_labNode:setContentSize(cc.size(self.ui.m_personLab:getContentSize().width + self.ui.m_personLab1:getContentSize().width),10)
    self.ui.m_labNode:setPositionX(69)
    self.ui.m_personLab:setPositionX(self.ui.m_labNode:getContentSize().width/2)
    self.ui.m_personLab1:setPositionX(self.ui.m_labNode:getContentSize().width/2)
    self.ui.m_pointSp:setPositionX(10.5+134*scale)
    self.ui.m_pointSp:setVisible(scale > 0)
end

function WorldCupCompetitionItem:showSpine(scale )
    -- 动画
	local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local json = dpath .. "worldcup_jindutiao.json"
	local atlas = dpath .. "sk_WorldCupCompetition_jindutiao.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) and scale > 0 then
		self.m_jinduSpine = IFSkeletonAnimation:call("create", json, atlas)
		self.ui.m_spineNode:addChild(self.m_jinduSpine,65535)
		self.m_jinduSpine:setAnimation(0, "animation", true)
		self.m_jinduSpine:setPosition(ccp(134 * scale,0))
        self.m_jinduSpine:setScale(0.4)

		--self.m_jinduSpine:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
		--self.animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_EVENT)
	end
	
end


function WorldCupCompetitionItem:setTouchState(enable)
    self.m_touchEnable = enable
end

function WorldCupCompetitionItem:setSelect(state)
    if state == "" then
        self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("getSF",  "wwc_bg_07.png"))
    else
        self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("getSF",  "wwc_bg_09.png"))
    end
end

function WorldCupCompetitionItem:isTouchInside(x, y)
    local pos = self:getParent():convertToNodeSpace(ccp(x, y))
    local rect = cc.rect(self:getPositionX(), self:getPositionY(), self:getContentSize().width, self:getContentSize().height)
    return cc.rectContainsPoint(rect, pos)
end

function WorldCupCompetitionItem:onTouchBegan(x, y)
    self.m_touchBeganX = x
    self.m_touchBeganY = y
    self.m_dragCancelClick = false
    if self.m_touchEnable == false then
        return false
    end
    return self:isTouchInside(x, y)
end

function WorldCupCompetitionItem:onTouchMoved(x, y)
    if self.m_dragCancelClick then
        return
    end
    local dx = x - (self.m_touchBeganX or x)
    local dy = y - (self.m_touchBeganY or y)
    if dx * dx + dy * dy >= WC_MATCH_ITEM_SCROLL_THRESHOLD * WC_MATCH_ITEM_SCROLL_THRESHOLD then
        self.m_dragCancelClick = true
    end
end

function WorldCupCompetitionItem:onTouchEnded(x, y)
    if self.m_dragCancelClick then
        return
    end
    if not self:isTouchInside(x, y) then
        return
    end
    if self.m_ownerCell and self.m_ownerCell.onItemSelected then
        self.m_ownerCell:onItemSelected(self.m_itemIndex, self.m_state, self.m_matchId)
    end
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.m_state or "")), "state")
    dict:setObject(CCString:create(tostring(self.m_matchId or "")), "matchId")
    CCSafeNotificationCenter:postNotification(MSG_MATCH_GUESS_INFO, dict)
end

function WorldCupCompetitionItem:setOwnerCell(cell)
    self.m_ownerCell = cell
end


function WorldCupCompetitionItem:onEnter()
    registerScriptObserver(self, self.changeSelect, "WorldCupCompetitionItem:changeSelect")
   
end

function WorldCupCompetitionItem:onExit()
    unregisterScriptObserver(self, "WorldCupCompetitionItem:changeSelect")
   
end



local WorldCupCompetitionCell = class("WorldCupCompetitionCell", function() return CCLayer:create() end )

function WorldCupCompetitionCell:create(data, idx,enable)
    local node = WorldCupCompetitionCell.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionNCell_ui"):create(node)
    node:initNode(data, idx,enable)
    return node
end

function WorldCupCompetitionCell:initNode(data, idx,enable)
    self:refreshCell(data, idx,enable)
end


function WorldCupCompetitionCell:setOwnerView(owner)
    self.m_ownerView = owner
end

function WorldCupCompetitionCell:restoreSelectState(matchId)
    local selectedState = ""
    local owner = self.m_ownerView
    if owner then
        if not owner.m_isGuessed then
            local pending = owner.m_betSelectMap and owner.m_betSelectMap[tostring(matchId or "")]
            if pending then
                selectedState = tostring(pending)
            end
        end
        if selectedState == "" and owner.m_data and owner.m_data.myGuessObj then
            local v = owner.m_data.myGuessObj[matchId]
            if v and tostring(v) ~= "" then
                local arr = string.split(tostring(v), "|")
                selectedState = tostring(arr[1] or "")
            end
        end
    end
    self:applySelectState(selectedState, matchId)
end

function WorldCupCompetitionCell:setSelect(matchId,data)
    local selectedState = ""
    if data and tostring(data) ~= "" then
        local arr = string.split(tostring(data), "|")
        selectedState = tostring(arr[1] or "")
    end
    self:applySelectState(selectedState, matchId)
end

function WorldCupCompetitionCell:applySelectState(selectedState, matchId)
    self.m_selectedState = selectedState or ""
    self.m_selectedMatchId = tostring(matchId or self.m_selectedMatchId or "")
    for _, item in pairs(self.m_resultItemList or {}) do
        if item and not tolua.isnull(item) then
            local cur = (self.m_selectedState ~= "" and item.m_state == self.m_selectedState) and item.m_state or ""
            item:setSelect(cur)
        end
    end
end

function WorldCupCompetitionCell:onItemSelected(itemIndex, state, matchId)
    if self.m_selectedState == state and tostring(self.m_selectedMatchId or "") == tostring(matchId or "") then
        self:applySelectState("", matchId)
    else
        self:applySelectState(state, matchId)
    end
end

function WorldCupCompetitionCell:refreshCell(data, idx,enable)
    data = data or {}
    self.m_data = data
    self.m_idx = idx

    if table.isNilOrEmpty(data) then return end
    -- self.ui.m_abbreviationL:setString(getLang(data.homeCode or ""))
    -- self.ui.m_abbreviationR:setString(getLang(data.awayCode or ""))

    self.m_resultItemList = self.m_resultItemList or {}
    for i = 1, 3 do
        local item = self.m_resultItemList[i]
        if (not item) or tolua.isnull(item) then
            item = WorldCupCompetitionItem:create(data, i)
            item:setOwnerCell(self)
            item:setAnchorPoint(ccp(0,0))
            self.ui.m_bottomNode:addChild(item)
            self.m_resultItemList[i] = item
        else
            item:refreshCell(data, i)
            item:setOwnerCell(self)
        end
        if item then
            item:setTouchState(enable)
        end
    end

    local itemSize = self.m_resultItemList[1] and self.m_resultItemList[1]:getContentSize() or cc.size(0, 0)
    if not itemSize or itemSize.width <= 0 then
        itemSize = cc.size(190, 62)
    end

    local sidePadding = 35
    local baseY = 12
    for i = 1, 3 do
        local item = self.m_resultItemList[i]
        item:setAnchorPoint(ccp(0, 0))
        item:setPosition(ccp(sidePadding + (i - 1) * (itemSize.width + 30), baseY))
    end

    self:restoreSelectState(data.matchId)
    
    local nationL = WorldCupCompetitionCtl:getInstance().getTeamFlagFrameName(data.homeCode)
    local nationR = WorldCupCompetitionCtl:getInstance().getTeamFlagFrameName(data.awayCode)
    local sf = nationL and CCLoadSprite:call("getSF", nationL..".png") or nil
	if sf then 
        self.ui.m_nationL:setSpriteFrame(sf)
        self.ui.m_nationL:setVisible(true)
        self.ui.m_pLabelTTF45:setVisible(false)
    else
        self.ui.m_nationL:setVisible(false)
        self.ui.m_pLabelTTF45:setString("???")
        self.ui.m_pLabelTTF45:setVisible(true)
    end
    sf = nationR and CCLoadSprite:call("getSF", nationR..".png") or nil
	if sf then 
        self.ui.m_nationR:setSpriteFrame(sf)
         self.ui.m_nationR:setVisible(true)
        self.ui.m_pLabelTTF46:setVisible(false)
    else
        self.ui.m_nationR:setVisible(false)
        self.ui.m_pLabelTTF46:setString("???")
        self.ui.m_pLabelTTF46:setVisible(true)
    end
    local home = WorldCupCompetitionCtl:getInstance():getNameByCode(data.homeCode) 
    local away = WorldCupCompetitionCtl:getInstance():getNameByCode(data.awayCode) 
    local home_name =  home == "" and "—" or getLang(home.nameid)
    self.ui.m_abbreviationL:setString(home_name)
    local away_name =  away == "" and "—" or getLang(away.nameid)
    self.ui.m_abbreviationR:setString(away_name)

    
end


function WorldCupCompetitionCell:onEnter()
    registerScriptObserver(self, self.changeSelect, "WorldCupCompetitionItem:changeSelect")
end

function WorldCupCompetitionCell:onExit()
    unregisterScriptObserver(self, "WorldCupCompetitionItem:changeSelect")
end



function WorldCupCompetitionOrdinary:ctor()
	
end
   

function WorldCupCompetitionOrdinary:create(height)
    local view = WorldCupCompetitionOrdinary.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionOrdinary_ui"):create(view, 0)
    if view:initView(height) then return view end
end

function WorldCupCompetitionOrdinary:onEnter()
    registerScriptObserver(self, self.getBuyDataBack, "buyShopItemNotify")
    registerScriptObserver(self, self.onMatchGuessInfoNotify, MSG_MATCH_GUESS_INFO)
    registerScriptObserver(self, self.onMatchGuess, "WorldCupCompetitionItem:match_guess")
   
    self.m_cmd = WorldCupCompetitionCtl:getInstance():getCmd()
    --self.m_cmd:reqMsatchGuessInfo()
    self.m_cmd:reqChampionGuessbetResults(1)
    scheduleUpdate(self, function(_, dt)
        if tolua.isnull(self) then
            return
        end
        self:update(dt)
    end)
end

function WorldCupCompetitionOrdinary:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function WorldCupCompetitionOrdinary:onExit()
    unscheduleUpdate(self)
	unregisterScriptObserver(self, MSG_MATCH_GUESS_INFO)
    unregisterScriptObserver(self, "WorldCupCompetitionItem:match_guess")
    unregisterScriptObserver(self, "buyShopItemNotify")
end

function WorldCupCompetitionOrdinary:initView(height)
    self.m_groupArray = {}
    self.m_matchArray = {}
    self.m_selectedGroupIndex = 1
    self.m_defaultStartIndex = 0

    self.m_betSelectMap = {}
    self.m_topGroupData = {}
    self.m_groupBtnList = self:resolveGroupButtons()
   

    -- 与 WorldCupCompetitionOrdinary.ccb 根层 640x772 一致，便于在父节点中按锚点对齐
    local size = cc.Director:getInstance():getVisibleSize()
    -- self:setContentSize(size)
    -- local y = self.ui.m_bottomNode:getPositionY()
    -- local rootSize = self.ui.m_rootNode:getContentSize()
    -- self.ui.m_rootNode:setContentSize(size)
    --  local y = self.ui.m_rootNode:getPositionY()
    --   local y = self.ui.m_bottomNode:getPositionY()
    --self.ui.m_rootNode:setPositionY(size.height)
    local offset = (height -  self.ui.m_rootNode:getContentSize().height)
    local y = self.ui.m_bottomNode:getPositionY() - offset
    self.ui.m_bottomNode:setPositionY( y)
    
    self.ui.m_listNode:setContentSize(cc.size( self.ui.m_listNode:getContentSize().width, self.ui.m_listNode:getContentSize().height + offset ))
     y = self.ui.m_listNode:getPositionY() + offset
    --self.ui.m_listNode:setPositionY( y)

     self:initMatchTableView()

   

    local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local json = dpath .. "worldcup_btn_ani.json"
	local atlas = dpath .. "sk_WorldCupCompetition_btn_ani.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas)  then
		self.m_btnSpine = IFSkeletonAnimation:call("create", json, atlas)
		self.ui.m_placeBetBtn:addChild(self.m_btnSpine,65535)
        self.m_btnSpine:setPosition(cc.p(self.ui.m_placeBetBtn:getContentSize().width/2,self.ui.m_placeBetBtn:getContentSize().height/2))
		self.m_btnSpine:setAnimation(0, "animation", true)
	end
    self:initAreaDismissTouch()
    return true
end

function WorldCupCompetitionOrdinary:refreshData(data)
    data = data or {}
    self.m_data = data
    if table.isNilOrEmpty(data) then return end
    local actEndRaw = tonumber(data.guessEndTime)
    self.m_activityEndTime = WorldCupCompetitionCtl:getInstance():getActivityEndTime()
    local groupArray = data.groupArray or {}
    self.m_groupArray = groupArray
    self.m_allgroupData = {}
    for i = 1, #groupArray do
        self.m_allgroupData[i] = groupArray[i]
    end
    self.m_defaultStartIndex = self.m_defaultStartIndex == 0 and findDefaultGroupStartIndex(self.m_allgroupData) or self.m_defaultStartIndex
    self.m_topGroupData = buildTopGroupFromStartIndex(self.m_allgroupData, self.m_defaultStartIndex, TOP_GROUP_TAB_COUNT)

    if self.m_selectedGroupIndex < 1 then
        self.m_selectedGroupIndex = 1
    end
    if self.m_selectedGroupIndex > #self.m_topGroupData then
        self.m_selectedGroupIndex = 1
    end
    self:refreshExtendedAreaList(false)

    self:refreshTopGroupButtons()
    self:refreshCurrentGroupMatchList()

  
    --  if not self.entry1 then
	-- 	self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
				
	-- 		end, 1.0, false))
	-- end
end

function WorldCupCompetitionOrdinary:initArearList(data)
    data = data or {}
    if self.m_scrollView and not tolua.isnull(self.m_scrollView) then
        self.m_scrollView:removeFromParent()
        self.m_scrollView = nil
    end
    self.btnArr = {}

	local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_areaListNode:getContentSize())
	scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setTouchEnabled(true)
	self.m_scrollView = scrollView
    self.ui.m_areaListNode:addChild(scrollView)

	local function fun(idx)
		self:onCellCallBack(idx)
	end

	for i, v in ipairs(data) do
		local btn = GroupBtnCell:create(i, fun, v)
		btn:setAnchorPoint(cc.p(0,1))
		btn:setPositionY((#data - i + 1) * 62.4)
		btn:changeSprite(self.m_select or 0)
		scrollView:addChild(btn)
		self.btnArr[i] = btn
	end
	
	scrollView:setContentSize(CCSize(self.ui.m_areaListNode:getContentSize().width,#data * 62.4))
   	scrollView:setContentOffset(cc.p(0,self.ui.m_areaListNode:getContentSize().height - #data * 62.4))

end

function WorldCupCompetitionOrdinary:findGroupIndexInExtended(groupData)
    if not groupData or table.isNilOrEmpty(self.m_extendedGroupData) then
        return 0
    end
    local key = worldCupGroupKey(groupData)
    for i, g in ipairs(self.m_extendedGroupData) do
        if worldCupGroupKey(g) == key then
            return i
        end
    end
    return 0
end

--- 按当前顶部 4 页签重建扩展列表（屏蔽已展示日期）
function WorldCupCompetitionOrdinary:refreshExtendedAreaList(keepAreaVisible)
    self.m_extendedGroupData = buildExtendedGroupList(self.m_allgroupData, self.m_topGroupData)
    local cur = self.m_topGroupData and self.m_topGroupData[self.m_selectedGroupIndex]
    self.m_select = self:findGroupIndexInExtended(cur)
    local areaWasVisible = keepAreaVisible
        and self.ui.m_areaNode
        and not tolua.isnull(self.ui.m_areaNode)
        and self.ui.m_areaNode:isVisible()
    self:initArearList(self.m_extendedGroupData)
    if areaWasVisible and self.ui.m_areaNode and not tolua.isnull(self.ui.m_areaNode) then
        self.ui.m_areaNode:setVisible(true)
    end
end

function WorldCupCompetitionOrdinary:syncExtendedListHighlight()
    local cur = self.m_topGroupData and self.m_topGroupData[self.m_selectedGroupIndex]
    if not cur then
        return
    end
    self.m_select = self:findGroupIndexInExtended(cur)
    for i = 1, #(self.btnArr or {}) do
        if self.btnArr[i] and not tolua.isnull(self.btnArr[i]) then
            self.btnArr[i]:changeSprite(self.m_select or 0)
        end
    end
end

function WorldCupCompetitionOrdinary:onCellCallBack(idx)
	self:hideAreaNode()
	self.m_select = idx
	for i = 1, #self.btnArr do
		 self.btnArr[i]:changeSprite(idx)
	end

    local picked = self.m_extendedGroupData and self.m_extendedGroupData[idx]
    if picked then
        self.m_topGroupData = buildTopGroupAfterExtendedPick(
            self.m_allgroupData,
            self.m_defaultStartIndex,
            picked
        )
        self.m_selectedGroupIndex = 1
        self:refreshTopGroupButtons()
        self:refreshCurrentGroupMatchList()
        self:refreshExtendedAreaList(false)
    end
end

function WorldCupCompetitionOrdinary:resolveGroupButtons()
    local buttons = {}
    if not self.ui then
        return buttons
    end

    local candidateNames = {
        "m_btn1", "m_btn2", "m_btn3", "m_btn4",
    }

    for _, key in ipairs(candidateNames) do
        local btn = self.ui[key]
        if btn and not tolua.isnull(btn) then
            table.insert(buttons, btn)
            if #buttons >= 4 then
                break
            end
        end
    end

    return buttons
end

function WorldCupCompetitionOrdinary:refreshTopGroupButtons()
    for i = 1, 4 do
        local btn = self.m_groupBtnList[i]
        local groupData = self.m_topGroupData[i]
        if btn and not tolua.isnull(btn) then
            local hasData = groupData ~= nil
           
            if hasData then
                local title = formatWorldCupScheduleDateLabel(groupData.name or "")
                if btn.setTitleForState then
                    btn:setTitleForState(title, cc.CONTROL_STATE_NORMAL)
                    btn:setTitleForState(title, cc.CONTROL_STATE_HIGH_LIGHTED)
                    btn:setTitleForState(title, cc.CONTROL_STATE_DISABLED)
               
                    
                end
                CCCommonUtilsForLua:setButtonTitle(btn, title)

                local isSelected = (self.m_selectedGroupIndex == i)
                if btn.setEnabled then
                    btn:setEnabled(not isSelected)
                end
                
            end
        end
    end
end

--- CCControlButton 在本工程 Lua 侧可能没有 setBright，用 cast 或 setOpacity 做不可用置灰
local function syncControlButtonEnabledAndGray(btn, enabled)
    if not btn or tolua.isnull(btn) then
        return
    end
    btn:setEnabled(enabled)
    local ctl = tolua.cast(btn, "cc.ControlButton")
    if ctl and ctl.setBright then
        ctl:setBright(enabled)
        return
    end
    if btn.setOpacity then
        btn:setOpacity(enabled and 255 or 150)
    end
end

function WorldCupCompetitionOrdinary:refreshCurrentGroupMatchList()
    local groupData = self.m_topGroupData[self.m_selectedGroupIndex] or {}
    self.m_matchArray = groupData.array or {}
    self:pruneBetSelectionsForGuessedMatches()
  
    self.m_endTime = 0
    local nowTime = getTimeStamp()
    local guessTime = tonumber(groupData.guessTime)/1000 or 0
    local guessEndTime = groupData.guessEndTime and tonumber(groupData.guessEndTime)/1000 or 0
    -- 仅在本场「已开始且未结束」时可提交；原先末尾 setEnabled(#m_a==0) 会在未开始时若 m_a 为空又打开按钮
    local allowPlaceBet = false
   
    if guessTime > nowTime then
        self.m_endTime = guessTime 
        self.ui.m_timeDesLab:setString(getLang("53171840"))
       
    elseif guessEndTime > nowTime then 
        self.m_endTime = guessEndTime 
        self.ui.m_timeDesLab:setString(getLang("53171819"))
        allowPlaceBet = true
    else
        self.ui.m_timeDesLab:setString(getLang("53171850"))
        self.ui.m_timeLab:setVisible(false)
    end
   
    if self.m_endTime > 0 then
        self.ui.m_timeLab:setVisible(true)
        self:update(0)
    end

    
    self:UpdateConsumeItemIconAndCount()
    local m_a = {}
    for k, v in pairs(groupData.array) do
        if self.m_data.myGuessObj[v.matchId] then
            table.insert(m_a,self.m_data.myGuessObj[v.matchId])
        end
    end

    local reward = 0
    local num = 1
    for k, v in pairs(m_a) do
        local v_n = string.split(v,"|")
        if #v_n >= 2 then
            num = tonumber(v_n[2])
            if self.m_data.oddMap and  self.m_data.oddMap[v_n[1]] then
                reward = (reward == 0 and 1 or reward) * self.m_data.oddMap[v_n[1]]
            else
                reward = (reward == 0 and 1 or reward) * tonumber(self.m_data.oddDefualt)
            end
      
        end
       
    end
    self.m_isGuessed = #m_a > 0 and true or false

    reward = reward * num
    local pendingCount = self:getPendingBetSelectCount()
    self.ui.m_selectTimesLab:setString(getLang("53171820", tostring(#m_a > 0 and #m_a or pendingCount)))
    local x = #m_a > 0 and 23 or self.ui.m_guessedLab1:getPositionX() - self.ui.m_selectTimesLab:getContentSize().width/2
    self.ui.m_selectTimesLab:setPositionX(x)
    self.ui.m_guessedLab:setString(getLang("53171835")..tostring(reward))
    self.ui.m_guessedLab:setVisible(reward~=0)
    local placeBetEnabled = allowPlaceBet and (#m_a == 0)
    self.ui.m_placeBetBtn:setEnabled(placeBetEnabled)
   
    self.ui.m_placeBetBtn:setVisible(placeBetEnabled)

    self.ui.m_btnSpr:setVisible(not placeBetEnabled)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_btnSpr, true)
    local text = getLang("53171806")

    self.ui.m_placeBetBtnLab:setString(text)
  
    self.ui.m_placeBetBtnLab:setColor(cc.c3b(255,255,255))

    self:refreshPos()
 
    if self.m_tableView then
        self.m_tableView:reloadData()
    end
end

function WorldCupCompetitionOrdinary:refreshPos()
    local w = self.m_endTime <= 0 and 0 or self.ui.m_timeLab:getContentSize().width + 2
    self.ui.m_timeNode1:setContentSize(cc.size( w+ self.ui.m_timeDesLab:getContentSize().width,40))
    self.ui.m_timeDesLab:setPositionX(0)
    self.ui.m_timeLab:setPositionX(self.ui.m_timeDesLab:getPositionX() + self.ui.m_timeDesLab:getContentSize().width+2)
    self.ui.m_timeNode1:setPositionX(320)
end

function WorldCupCompetitionOrdinary:getBuyDataBack()

    self:UpdateConsumeItemIconAndCount()
end

function WorldCupCompetitionOrdinary:UpdateConsumeItemIconAndCount()

    local count = 0
    local toolInfo = ToolController:call("getToolInfoForLua", atoi("36014026"))
    if toolInfo then
        count = toolInfo:call("getCNT")
        --self.ui.m_toolIcon:setSpriteFrame(CCLoadSprite:call("loadResource", toolInfo:getProperty("icon") .. ".png"))
    end
    self.ui.m_toolNumLab:setString(count)
end

function WorldCupCompetitionOrdinary:resetBetSelections()

    self.m_betSelectMap = {}
end

function WorldCupCompetitionOrdinary:pruneBetSelectionsForGuessedMatches()
    if not self.m_betSelectMap or not self.m_data or not self.m_data.myGuessObj then
        return
    end
    for matchId, _ in pairs(self.m_data.myGuessObj) do
        self.m_betSelectMap[tostring(matchId)] = nil
    end
end

function WorldCupCompetitionOrdinary:getPendingBetSelectCount()
    local count = 0
    for _, v in ipairs(self.m_matchArray or {}) do
        local key = tostring(v.matchId)
        if self.m_betSelectMap and self.m_betSelectMap[key] then
            count = count + 1
        end
    end
    return count
end

function WorldCupCompetitionOrdinary:onBetItemClick(state, matchId)
    if string.isNilOrEmpty(matchId) or string.isNilOrEmpty(state) then
        return
    end
    local key = tostring(matchId)
    if self.m_betSelectMap[key] == state then
        self.m_betSelectMap[key] = nil
    else
        self.m_betSelectMap[key] = state
    end

    local n = self:getPendingBetSelectCount()
    self.ui.m_selectTimesLab:setString(getLang("53171820",tostring(n)))
end

function WorldCupCompetitionOrdinary:onMatchGuess(params)
     local tbl = dictToLuaTable(params)
end

function WorldCupCompetitionOrdinary:onMatchGuessInfoNotify(params)
    local tbl = dictToLuaTable(params)
    self:onBetItemClick(tbl.state, tbl.matchId)
end

---倒计时
function WorldCupCompetitionOrdinary:update(dt)
    if tolua.isnull(self) then
        return
    end
   
    local nowTime = getTimeStamp()
    if self.ui.m_activityTimeLab and not tolua.isnull(self.ui.m_activityTimeLab) then
        local actEnd = tonumber(self.m_activityEndTime) or 0
        local desc
        if actEnd > nowTime then
            desc = getLang("53171803", format_time(actEnd - nowTime))
        else
            desc = getLang("176075")
        end
        self.ui.m_activityTimeLab:setString(desc)
    end
    if self.ui.m_timeLab and not tolua.isnull(self.ui.m_timeLab) then
        local endT = tonumber(self.m_endTime) or 0
        if endT > nowTime then
            self.ui.m_timeLab:setString(format_time(endT - nowTime))
        else
            self.ui.m_timeLab:setString("")
        end
    end
end

function WorldCupCompetitionOrdinary:selectGroup(index)
    if index < 1 or index > TOP_GROUP_TAB_COUNT then
        return
    end
    if not self.m_topGroupData[index] then
        return
    end
    if self.m_selectedGroupIndex == index then
        return
    end
    self.m_selectedGroupIndex = index
    self:syncExtendedListHighlight()
    self:refreshTopGroupButtons()
    self:refreshCurrentGroupMatchList()
end

function WorldCupCompetitionOrdinary:onTabClick(pSender)
     if not pSender or tolua.isnull(pSender) then
        return
    end
   
    self:selectGroup(pSender:getTag())
end

function WorldCupCompetitionOrdinary:isAreaNodeVisible()
    return self.ui.m_areaNode and not tolua.isnull(self.ui.m_areaNode) and self.ui.m_areaNode:isVisible()
end

function WorldCupCompetitionOrdinary:hideAreaNode()
    if self.ui.m_areaNode and not tolua.isnull(self.ui.m_areaNode) then
        self.ui.m_areaNode:setVisible(false)
    end
end

function WorldCupCompetitionOrdinary:initAreaDismissTouch()
    if self.m_areaDismissTouchLayer and not tolua.isnull(self.m_areaDismissTouchLayer) then
        return
    end
    self.m_areaDismissTouchLayer = cc.Layer:create()
    self:addChild(self.m_areaDismissTouchLayer)

    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            return self:onAreaDismissTouchBegan(x, y)
        elseif eventType == "ended" or eventType == "cancelled" then
            self:onAreaDismissTouchEnded(x, y)
        end
    end
    self.m_areaDismissTouchLayer:registerScriptTouchHandler(touchHandle)
    self.m_areaDismissTouchLayer:setTouchEnabled(true)
    self.m_areaDismissTouchLayer:setSwallowsTouches(false)
end

function WorldCupCompetitionOrdinary:isTouchInsideAreaListNode(x, y)
    local listNode = self.ui and self.ui.m_areaListNode
    if not listNode or tolua.isnull(listNode) or not listNode:isVisible() then
        return false
    end
    return isTouchInsideVis(listNode, x, y)
end

function WorldCupCompetitionOrdinary:onAreaDismissTouchBegan(x, y)
    if not self:isAreaNodeVisible() then
        self.m_areaDismissTouchCapture = false
        return false
    end
    local menuBtn = self.ui and self.ui.m_pControlButton46
    if menuBtn and not tolua.isnull(menuBtn) and isTouchInsideVis(menuBtn, x, y) then
        self.m_areaDismissTouchCapture = false
        return false
    end
    if self:isTouchInsideAreaListNode(x, y) then
        self.m_areaDismissTouchCapture = false
        return false
    end
    self.m_areaDismissTouchCapture = true
    return true
end

function WorldCupCompetitionOrdinary:onAreaDismissTouchEnded(x, y)
    if not self.m_areaDismissTouchCapture then
        return
    end
    self.m_areaDismissTouchCapture = false
    if not self:isAreaNodeVisible() then
        return
    end
    if self:isTouchInsideAreaListNode(x, y) then
        return
    end
    self:hideAreaNode()
end

function WorldCupCompetitionOrdinary:onMenuClick(pSender)
    local show = not self.ui.m_areaNode:isVisible()
    self.ui.m_areaNode:setVisible(show)
    if show then
        self:syncExtendedListHighlight()
    end
end


function WorldCupCompetitionOrdinary:initMatchTableView()
    local listNode = self.ui.m_listNode
    if not listNode or tolua.isnull(listNode) then
        return
    end

    local listSize = listNode:getContentSize()
    if not listSize then
        return
    end

    self.m_tableView = cc.TableView:create(listSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:setPosition(ccp(0, 0))
    listNode:addChild(self.m_tableView)

    self.m_cellSize = self:getMatchCellSize()

    self.m_tableView:registerScriptHandler(function()
        local sz = self.m_cellSize
        if not sz then
            return 640, 240
        end
        return sz.width, sz.height
    end, cc.TABLECELL_SIZE_FOR_INDEX)

    self.m_tableView:registerScriptHandler(function()
        return #self.m_matchArray
    end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)

    self.m_tableView:registerScriptHandler(function(_, idx)
        return self:tableCellAtIndex(idx)
    end, cc.TABLECELL_SIZE_AT_INDEX)
end

function WorldCupCompetitionOrdinary:getMatchCellSize()
  
    return cc.size(640, 240)
end

function WorldCupCompetitionOrdinary:tableCellAtIndex(idx)
    if not self.m_tableView then
        return nil
    end

    local cell = self.m_tableView:dequeueCell()
    local rowData = self.m_matchArray[idx + 1]
  
    if not cell then
        cell = cc.TableViewCell:new()
        local rowNode = WorldCupCompetitionCell:create(rowData, idx + 1,not self.m_isGuessed)
        rowNode:setOwnerView(self)
        rowNode:restoreSelectState(rowData and rowData.matchId)
        rowNode:setAnchorPoint(ccp(0, 0))
        rowNode:setPosition(ccp(0, 0))
        rowNode:setTag(1)
        cell:addChild(rowNode)
    else
        local rowNode = cell:getChildByTag(1)
        if rowNode then
            rowNode:setOwnerView(self)
            if rowNode.refreshCell then
                rowNode:refreshCell(rowData, idx + 1,not self.m_isGuessed)
            end
        end
    end

    return cell
end

function WorldCupCompetitionOrdinary:onPlaceBetClick()
    local data = {}
    for k, v in pairs(self.m_betSelectMap or {}) do
        for key, value in pairs(self.m_matchArray) do
            if value.matchId == k then
                  --data[k] = value
                  --data.select = v
                  table.insert(data,{key = value,select = v})
                  break
            end
        end
    end
    if table.isNilOrEmpty(self.m_betSelectMap) then
        return
    end

    local view = Drequire("game.WorldCupCompetition.ui.WorldCupPlaceBetPopup"):create(data,self.m_data)
    PopupViewController:addPopupView(view) 

end
-- 结果
function WorldCupCompetitionOrdinary:onResultClick()
   

    local view = Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionRecord"):create()
    PopupViewController:addPopupInView(view)
end
-- 排行
function WorldCupCompetitionOrdinary:onRankClick()
    
    local view = Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionRankView"):create()
    PopupViewController:addPopupInView(view)
end

function WorldCupCompetitionOrdinary:onClickHelpClick()
  
    local params = {}
    params.title = getLang("102271")
    params.info = getLang("53171802")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function WorldCupCompetitionOrdinary:onAddClick()
    local itemId = atoi("36014026")
	local tinfo = ToolController:call("getToolInfoForLua",itemId)
	if nil == tinfo then
		return false
	end

	--if tinfo:call("getCNT") <= 0 then
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		local view = ItemGetMethodView:create(itemId)
		PopupViewController:call("addPopupView", view)
    --end
end

return WorldCupCompetitionOrdinary