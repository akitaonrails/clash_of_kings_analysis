local WorldCupCompetitionChampion = class("WorldCupCompetitionChampion", function()
    return CCNode:create()
end)
local WorldCupCompetitionCtl = require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance()
local MSG_CHAMPION_INFO = "fifa2026WorldCupGuess.champion_info"
local MSG_CHAMPION_GUESS = "fifa2026WorldCupGuess.champion"

local WorldCupCompetitionCell = class("WorldCupCompetitionCell", function() return cc.Layer:create() end)
-- 列表滑动超过该距离视为滚动，不触发选中
local CHAMPION_CELL_SCROLL_THRESHOLD = 22

local function safeNumber(v, defaultValue)
    local n = tonumber(v)
    if n == nil then return defaultValue or 0 end
    return n
end

local function normalizeTimeStamp(v)
    local n = safeNumber(v, 0)
    if n > 9999999999 then
        n = math.floor(n / 1000)
    end
    return n
end


local function setLabelText(ui, keys, text)
    for _, key in ipairs(keys) do
        local n = ui and ui[key]
        if n and not tolua.isnull(n) and n.setString then
            n:setString(tostring(text or ""))
            return true
        end
    end
    return false
end

function WorldCupCompetitionCell:create(data, idx,totalPerson)
    local node = WorldCupCompetitionCell.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionCell_ui"):create(node)
    node:initNode(data, idx,totalPerson)
    return node
end

function WorldCupCompetitionCell:initNode(data, idx,totalPerson)
    self:refreshCell(data, idx,totalPerson)
end

function WorldCupCompetitionCell:setOwner(owner)
    self.m_owner = owner
    self:updateTouchEnabled()
end

function WorldCupCompetitionCell:updateTouchEnabled()
    if not self.m_touchLayer or tolua.isnull(self.m_touchLayer) then
        return
    end
    local locked = self.m_owner and self.m_owner.isChampionGuessLocked and self.m_owner:isChampionGuessLocked()
    self.m_touchLayer:setTouchEnabled(not locked)
end

function WorldCupCompetitionCell:setSelect(selectCode,guessCode)
    self.m_selectCode = tostring(selectCode or "")
    local isSelect = self.m_selectCode ~= "" and self.m_data and tostring(self.m_data.code or "") == self.m_selectCode
    self.ui.m_selectBg:setVisible(isSelect)
    
    if guessCode and guessCode ~= "" and self.m_data.code ==  guessCode then
        self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("getSF","wwc_bg_yixuan.png"))
    else
        self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("getSF","wwc_bg_di.png"))
    end
end

function WorldCupCompetitionCell:refreshCell(data, idx,totalPerson)
    self.m_data = data or {}
    self.m_idx = idx

    setLabelText(self.ui, {"m_nameLab", "m_teamNameLab", "m_nameTxt"}, self.m_data.name or "")
    setLabelText(self.ui, {"m_codeLab", "m_teamCodeLab", "m_flagCodeLab"}, self.m_data.code or "")
    setLabelText(self.ui, {"m_rewardLab", "m_numLab", "m_coinLab"}, tostring(self.m_data.num or 0))
    setLabelText(self.ui, {"m_percentLab", "m_selectPercentLab", "m_playerPercentLab"}, tostring(self.m_data.numStr or "0%"))

    local touchNode = self.ui and (self.ui.m_touchNode or self.ui.m_bg or self.ui.m_cardNode)
    if not touchNode or tolua.isnull(touchNode) then
        touchNode = self
    end

    if not self.m_touchLayer then
        self.m_touchLayer = cc.Layer:create()
        self.m_touchLayer:setAnchorPoint(ccp(0, 0))
        self.m_touchLayer:setPosition(ccp(0, 0))
        self:addChild(self.m_touchLayer, 9999)
        local function touchHandle(eventType, x, y)
            if eventType == "began" then
                return self:onTouchBegan(x, y)
            elseif eventType == "moved" then
                self:onTouchMoved(x, y)
            elseif eventType == "ended" then
                self:onTouchEnded(x, y)
            end
        end
        self.m_touchLayer:registerScriptTouchHandler(touchHandle)
        self.m_touchLayer:setTouchEnabled(true)
        self.m_touchLayer:setSwallowsTouches(false)
    end
    self.m_touchLayer:setContentSize(touchNode:getContentSize())

	local code = WorldCupCompetitionCtl:getInstance().getTeamFlagFrameName(data.code)
	local sf = CCLoadSprite:call("getSF",(code or "")..".png")
	if sf then 
        self.ui.m_nationIcon:setSpriteFrame(sf)
    end
    local per = tonumber(data.numStr) > 0 and  math.floor(tonumber(data.numStr)/totalPerson * 100) or 0
	self.ui.m_personLab:setString(per.."%")
	self.ui.m_rewardLab:setString(data.num)
	--self.ui.m_name:setString(WorldCupCompetitionCtl:getInstance():getNameByCode(data.code))
    local home = WorldCupCompetitionCtl:getInstance():getNameByCode(data.code) 
    local name =  home == "" and "--" or getLang(home.nameid)
    self.ui.m_name:setString(name)
 
    local scale = tonumber(data.numStr)/totalPerson
	self.ui.m_progressBg:setScaleX(scale)
    --self:setSelect(self.m_selectCode)
    self:updateTouchEnabled()

    self:showSpine(scale)
end

function WorldCupCompetitionCell:showSpine(scale )
    -- 动画
	local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local json = dpath .. "worldcup_jindutiao.json"
	local atlas = dpath .. "sk_WorldCupCompetition_jindutiao.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) and scale > 0 then
		self.m_jinduSpine = IFSkeletonAnimation:call("create", json, atlas)
		self.ui.m_spineNode:addChild(self.m_jinduSpine,65535)
		self.m_jinduSpine:setAnimation(0, "animation", true)
		self.m_jinduSpine:setPosition(ccp(260 * scale,0))
        self.m_jinduSpine:setScale(0.5)
		--self.m_jinduSpine:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
		--self.animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_EVENT)
	end
	
end

function WorldCupCompetitionCell:isTouchInside(x, y)
    local pos = self:convertToNodeSpace(ccp(x, y))
    local size = self:getContentSize()
    local rect = cc.rect(0, 0, size.width, size.height)
    return cc.rectContainsPoint(rect, pos)
end

function WorldCupCompetitionCell:onTouchBegan(x, y)
    if self.m_owner and self.m_owner.isChampionGuessLocked and self.m_owner:isChampionGuessLocked() then
        return false
    end
    self.m_touchBeganX = x
    self.m_touchBeganY = y
    self.m_dragCancelClick = false
    return self:isTouchInside(x, y)
end

function WorldCupCompetitionCell:onTouchMoved(x, y)
    if self.m_dragCancelClick then
        return
    end
    local dx = x - (self.m_touchBeganX or x)
    local dy = y - (self.m_touchBeganY or y)
    if dx * dx + dy * dy >= CHAMPION_CELL_SCROLL_THRESHOLD * CHAMPION_CELL_SCROLL_THRESHOLD then
        self.m_dragCancelClick = true
    end
end

function WorldCupCompetitionCell:onTouchEnded(x, y)
    if self.m_owner and self.m_owner.isChampionGuessLocked and self.m_owner:isChampionGuessLocked() then
        return
    end
    if self.m_dragCancelClick then
        return
    end
    if not self:isTouchInside(x, y) then
        return
    end
    if self.m_owner and self.m_owner.onClickChampionCell then
        self.m_owner:onClickChampionCell(self.m_data)
    end
end

function WorldCupCompetitionCell:onEnter()
   
end

function WorldCupCompetitionCell:onExit()
   
end


local TournamentControllerInst = TournamentControllerInst

function WorldCupCompetitionChampion:ctor()
	
end
   

function WorldCupCompetitionChampion:create(height)
    local view = WorldCupCompetitionChampion.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionChampion_ui"):create(view, 0)
    if view:initView(height) then return view end
end

function WorldCupCompetitionChampion:onEnter()
	gNotifierCenter:listen(MSG_CHAMPION_INFO, self.onChampionInfoNotify, self)
	gNotifierCenter:listen(MSG_CHAMPION_GUESS, self.onChampionGuessNotify, self)
    scheduleUpdate(self, function(_, dt)
        if tolua.isnull(self) then
            return
        end
        self:update(dt)
    end)

    self:requestChampionInfo()
end

function WorldCupCompetitionChampion:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function WorldCupCompetitionChampion:onExit()
	gNotifierCenter:ignore(MSG_CHAMPION_INFO, self.onChampionInfoNotify, self)
	gNotifierCenter:ignore(MSG_CHAMPION_GUESS, self.onChampionGuessNotify, self)

	unscheduleUpdate(self)
end

function WorldCupCompetitionChampion:initView(height)
	self.m_data = {}
    self.m_teamArr = {}
    self.m_showArr = {}
    self.m_guessCode = ""
    self.m_selectCode = ""
    self.m_cellMap = {}
    self.m_cmd = require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance():getCmd()
    

	
   
    local offset = (height -  self.ui.m_rootNode:getContentSize().height)
    local y = self.ui.m_bottomNode:getPositionY() - offset
    self.ui.m_bottomNode:setPositionY( y)

	 self.ui.m_listNode:setContentSize(cc.size( self.ui.m_listNode:getContentSize().width, self.ui.m_listNode:getContentSize().height + offset ))
     y = self.ui.m_listNode:getPositionY() + offset
    --self.ui.m_listNode:setPositionY( y)

	self:initTableView()

	self.m_cmd:reqChampionGuessbetResults(1)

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

    --self:setContentSize(cc.size(640, 772))
    return true
end

function WorldCupCompetitionChampion:initTableView()
    local listNode = self.ui and (self.ui.m_listNode or self.ui.m_contentNode or self.ui.m_tableNode)
    if not listNode or tolua.isnull(listNode) then
        return
    end
    local listSize = listNode:getContentSize()
    self.m_tableView = cc.TableView:create(listSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:setPosition(ccp(0, 0))
    listNode:addChild(self.m_tableView)

    self.m_tableView:registerScriptHandler(function()
        return listSize.width, 215
    end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function()
        return math.ceil(#self.m_showArr / 2)
    end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableView:registerScriptHandler(function(_, idx)
        return self:tableCellAtIndex(idx)
    end, cc.TABLECELL_SIZE_AT_INDEX)
end

function WorldCupCompetitionChampion:reloadChampionTableViewKeepOffset()
    if not self.m_tableView or tolua.isnull(self.m_tableView) then
        return
    end
    local offset = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    if not self.m_championTableInited then
        self.m_championTableInited = true
    else
        self.m_tableView:setContentOffset(offset)
    end
end

function WorldCupCompetitionChampion:tableCellAtIndex(idx)
    local cell = self.m_tableView:dequeueCell()
    if not cell then
        cell = cc.TableViewCell:new()
    end
    cell:removeAllChildren()

    local cellW = self.m_tableView:getViewSize().width
    local paddingX = 8
    local cardW = math.floor((cellW - paddingX * 3) / 2)
    local cardY = 6
    for i = 1, 2 do
        local dataIndex = idx * 2 + i
        local teamData = self.m_showArr[dataIndex]
        if teamData then
            local card = WorldCupCompetitionCell:create(teamData, dataIndex,self.m_totalPerson)
            card:setOwner(self)
            local sz = card:getContentSize()
            if sz.width > 0 then
                card:setScaleX(cardW / sz.width)
            end
            card:setAnchorPoint(ccp(0, 0))
            card:setPosition(ccp(paddingX + (i - 1) * (cardW + paddingX), cardY))
            card:setSelect(self:getCurrentSelectCode(),self.m_guessCode)
            cell:addChild(card)
        end
    end
    return cell
end

function WorldCupCompetitionChampion:getCurrentSelectCode()
    -- if not string.isNilOrEmpty(self.m_guessCode) then
    --     return self.m_guessCode
    -- end
    return self.m_selectCode
end



function WorldCupCompetitionChampion:isChampionGuessLocked()
    return not string.isNilOrEmpty(self.m_guessCode)
end

function WorldCupCompetitionChampion:onClickChampionCell(teamData)
    if not teamData then
        return
    end
    if not string.isNilOrEmpty(self.m_guessCode) then
        return
    end
    local code = tostring(teamData.code or "")
    if self.m_selectCode == code then
        self.m_selectCode = ""
    else
        self.m_selectCode = code
    end
    self:reloadChampionTableViewKeepOffset()
end

function WorldCupCompetitionChampion:requestChampionInfo()
    if self.m_cmd and self.m_cmd.reqChampionInfo then
        self.m_cmd:reqChampionInfo()
    end
end

function WorldCupCompetitionChampion:onChampionInfoNotify(params)
    local tbl = dictToLuaTable(params) or {}
    self:refreshData(params)
end

function WorldCupCompetitionChampion:onChampionGuessNotify(params)
    local tbl = params
    if tbl.flag  and tostring(tbl.flag) == "1" then
        self.m_guessCode = self.m_selectCode
        self.m_cmd:reqChampionInfo()
    end
end

function WorldCupCompetitionChampion:refreshData(tbl)
    self.m_data = tbl or {}
    self.m_guessCode = tostring(self.m_data.guessCode or "")
    self.m_teamArr = self.m_data.arr or {}
    self.m_startTime = normalizeTimeStamp(self.m_data.championStartTime)
    -- 本场/冠军竞猜结束时间（m_timeLab）
    self.m_endTime = normalizeTimeStamp(self.m_data.championEndTime)

    local nowTime = getTimeStamp()
    if self.m_startTime > nowTime then
        self.m_endTime = self.m_startTime 
        self.ui.m_timeDesLab:setString(getLang("53171909"))
       
    elseif nowTime > self.m_startTime and nowTime < self.m_endTime then 
       -- self.m_endTime = guessEndTime 
        self.ui.m_timeDesLab:setString(getLang("53171804"))
   
    else
        self.ui.m_timeDesLab:setString(getLang("53171810"))
        self.ui.m_timeLab:setVisible(false)
    end


    -- 活动整段结束（m_activityTimeLab）；协议有单独字段则优先，否则退回冠军结束时间
    local actEndRaw = WorldCupCompetitionCtl:getInstance():getActivityEndTime()
    self.m_activityEndTime = normalizeTimeStamp(actEndRaw)
	self.m_totalPerson = 0
	for key, v in pairs(self.m_teamArr) do
		self.m_totalPerson = self.m_totalPerson + tonumber(v.numStr)
	end
    self:refreshShowArray()
    self:reloadChampionTableViewKeepOffset()
    self:refreshButtonState()
    self:update(0)
    self:refreshPos()
end

function WorldCupCompetitionChampion:refreshPos()
    local w = self.m_endTime <= 0 and 0 or self.ui.m_timeLab:getContentSize().width + 2
    self.ui.m_timeNode:setContentSize(cc.size( w+ self.ui.m_timeDesLab:getContentSize().width,40))
    self.ui.m_timeDesLab:setPositionX(0)
    self.ui.m_timeLab:setPositionX(self.ui.m_timeDesLab:getPositionX() + self.ui.m_timeDesLab:getContentSize().width+2)
    self.ui.m_timeNode:setPositionX(320)
end

function WorldCupCompetitionChampion:update(dt)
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

    local endT = tonumber(self.m_endTime) or 0
    if self.ui.m_timeLab and not tolua.isnull(self.ui.m_timeLab) then
        if endT > nowTime then
            self.ui.m_timeLab:setString(format_time(endT - nowTime))
        else
            self.ui.m_timeLab:setString("")
        end
    end

    local bettingOpen = endT > nowTime
    if self._championBettingOpen ~= bettingOpen then
        self._championBettingOpen = bettingOpen
        self:refreshButtonState()
    end
end

function WorldCupCompetitionChampion:refreshShowArray()
    local arr = {}
    for _, v in ipairs(self.m_teamArr or {}) do
        table.insert(arr, v)
    end
    table.sort(arr, function(a, b)
        local aCode = tostring(a.code or "")
        local bCode = tostring(b.code or "")
        local guessCode = tostring(self.m_guessCode or "")
        local selectCode = tostring(self.m_selectCode or "")

        -- 1. 玩家已竞猜的队伍置顶
        local aGuessed = guessCode ~= "" and aCode == guessCode
        local bGuessed = guessCode ~= "" and bCode == guessCode
        if aGuessed ~= bGuessed then
            return aGuessed
        end

        -- 2. 当前选中的人数
        local ia = safeNumber(a.numStr, 0)
        local ib = safeNumber(b.numStr, 0)
        if ia ~= ib then
            return ia > ib
        end


        -- 3. 竞猜币数量降序
        local numA = safeNumber(a.num, 0)
        local numB = safeNumber(b.num, 0)
        if numA ~= numB then
            return numA < numB
        end

        -- 4. 按字母升序
        return aCode < bCode
    end)
    self.m_showArr = arr
end

function WorldCupCompetitionChampion:refreshButtonState()
	if self.m_endTime == nil then
		return
	end
    local now = getTimeStamp()
    local betBtn = self.ui and (self.ui.m_placeBetBtn or self.ui.m_confirmBtn)
    if not betBtn then
        return
    end
    local text = getLang("53171806")
    local enable = true

    if not string.isNilOrEmpty(self.m_guessCode) then
        text = getLang("53171908")
        enable = false
    elseif self.m_endTime > 0 and now >= self.m_endTime then
        text = getLang("53171851")
        if string.isNilOrEmpty(self.m_guessCode) then
            text = getLang("53171908")
        end
        enable = false
    elseif  now < self.m_startTime then
        enable = false
    end

    if betBtn.setEnabled then
        betBtn:setEnabled(enable)
    end
    self.ui.m_btnSpr:setVisible(not enable)
    self.ui.m_placeBetBtn:setVisible(enable)
    
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_btnSpr, true)
    self.ui.m_placeBetBtnLab:setString(text)
  
    self.ui.m_placeBetBtnLab:setColor(cc.c3b(255,255,255))
end

function WorldCupCompetitionChampion:onPlaceBetClick()
    if string.isNilOrEmpty(self.m_selectCode) then
        LuaController:flyHint("", "", getLang("53171910"))
        return
    end
   
    local rewardNum = 0
    for _, v in ipairs(self.m_showArr or {}) do
        if tostring(v.code or "") == tostring(self.m_selectCode) then
            rewardNum = safeNumber(v.num, 0)
            break
        end
    end
    local callfunc = function()
        self.m_cmd:reqChampionGuess(self.m_selectCode)
    end
    -- 53171808 的 {0}{1} 需要包进富文本标签；不能用 <$ name>，否则必须 IFHyperlinkText:create1 + escMap（本弹窗用的是 create）
    local code = WorldCupCompetitionCtl:getInstance():getNameByCode(self.m_selectCode) 
    local nameRich = '<s 20><c FFFFFFFF>' .. tostring(getLang(code.nameid)) .. '<s 20><c FFFFFFFF>'
    local itemRich = '<s 20><c d52b2bff>' .. tostring(rewardNum) .. '<s 20><c FFFFFFFF>'
    local content = table.concat({ '<s 22><c FFFFFFFF>', getLang('53171808', nameRich, itemRich) })

	local view = Drequire("game.WorldCupCompetition.ui.WorldCupPlaceBetConfirmDlg"):create(content,callfunc)
	PopupViewController:addPopupView(view)
end

function WorldCupCompetitionChampion:onClickHelpClick()
  
    local params = {}
    params.title = getLang("102271")
    params.info = getLang("53171802")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return WorldCupCompetitionChampion