local Utils = Drequire('game.formationTrain.utils.Utils')

local ButtonSmoker = Drequire("Editor.ButtonSmoker")
-- 新联盟据点_详情弹层（占位，可接 NewWorldNeuralNetController 数据）
local NewWorldNeuralBuilding = class("NewWorldNeuralBuilding",
    function()
        return PopupBaseView:create()
    end
)


NewWorldNeuralBuilding.__index = NewWorldNeuralBuilding
local NewWorldNeuralControllerModule = require("game.NewWorldNeural.NewWorldNeuralController")
local NeuralController = NewWorldNeuralControllerModule.getInstance()
local OpState = NewWorldNeuralControllerModule.OpState

--[[ 联盟据点列表排序（任意入口打开 NewWorldNeuralBuilding 均生效）
    状态：2→3→5→1→4→0；同状态剩余时间短在前；再同我方联盟归属在前；再同等级高在前；否则稳定次要键 ]]
local NEURAL_POINT_STATE_SORT_RANK = {
    [OpState.OpenUnclaimed] = 1,
    [OpState.OccupiedContesting] = 2,
    [OpState.OccupiedPostShield] = 3,
    [OpState.ClosedFirstContest] = 4,
    [OpState.ControlledShield] = 5,
    [OpState.CreateBuilding] = 6,
}

local function neuralPointStateSortRank(state)
    local s = tonumber(state)
    if s == nil then
        return 99
    end
    return NEURAL_POINT_STATE_SORT_RANK[s] or 99
end

local function neuralPointRemainSec(point)
    local et = point and point.endTime
    if et == nil or et == "" then
        return 0
    end
    local absMs = tonumber(et)
    if not absMs then
        return 0
    end
    local r = math.floor(absMs / 1000 - getTimeStamp())
    if r < 0 then
        r = 0
    end
    return r
end

local function neuralPointLevel(point)
    if not point then
        return 0
    end
    -- 服务端 neutralOp.info 据点字段 level
    return tonumber(point.level) or 0
end

local function neuralPointIsMyAlliance(point)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if not playerInfo or not playerInfo:call("isInAlliance") then
        return false
    end
    local myAid = tostring(playerInfo:call("getAllianceId") or "")
    if myAid == "" then
        return false
    end
    local aid = point and point.allianceId
    if aid == nil or aid == "" or tostring(aid) == "0" then
        return false
    end
    return tostring(aid) == myAid
end

local function neuralPointTieKey(p)
    if not p then
        return ""
    end
    return table.concat({
        tostring(p.configId or ""),
        tostring(p.x or ""),
        tostring(p.y or ""),
        tostring(p.pointId or p.id or ""),
    }, "|")
end

local function applyNeutralOpSpritePicFromConfig(spr, config)
    if not spr or not config then
        return
    end
    local pic = config.pic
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

--- CCB 上 m_cellBg1 / m_lineBg1 依赖 NeutralOp_face.plist；若首次布局时动态包尚未载入缓存，帧会一直为空，需在载入后重新指定帧（与 MinimapView 等处「首次须先载入」一致）。
local function ensureNeutralOpBuildingCellChrome(ui)
    if not ui then
        return
    end
    CCLoadSprite:call("loadDynamicResourceByName", "NeutralOp_face")
    local cache = cc.SpriteFrameCache:getInstance()
    local sprBg = ui.m_cellBg1
    if sprBg and sprBg.setSpriteFrame then
        sprBg:setVisible(true)
        local frameBg = cache:getSpriteFrame("neutral_bg_1.png")
        if frameBg then
            sprBg:setSpriteFrame(frameBg)
        end
    end
    local sprLine = ui.m_lineBg1
    if sprLine and sprLine.setSpriteFrame then
        sprLine:setVisible(true)
        local frameLine = cache:getSpriteFrame("neutral_line1.png")
        if frameLine then
            sprLine:setSpriteFrame(frameLine)
        end
    end
    if ui.m_bgNode1 then
        ui.m_bgNode1:setVisible(true)
    end
end

local NewWorldNeuralBuildingCell = class("NewWorldNeuralBuildingCell", cc.Layer)
local NeuralBuildingPanle = class("NeuralBuildingPanle", cc.Layer)


function NewWorldNeuralBuilding:create(param)
    local view = NewWorldNeuralBuilding.new()
    CCLoadSprite:call("loadDynamicResourceByName", "NeutralOp_face")
    Drequire("game.NewWorldNeural.NewWorldNeuralBuilding_ui"):create(view, 0)
    if view:initView(param) then
        return view
    end
end

function NewWorldNeuralBuilding:initView(param)
    self.m_param = param or {}
    self.buildingList = {}
    self.m_neuralPanel = nil
    self.m_panelHostCell = nil

    local contenSize = self.ui.m_pNodeList:getContentSize()
    local tableView = require("game.utility.TableViewMultiCol").new(contenSize)
    local owner = self
    tableView:setDelegate({
        gridAtIndex = function(tab, idx)
            return owner:gridAtIndex(tab, idx)
        end,
        numberOfCellsInTableView = function(tab)
            return owner:numberOfCellsInTableView(tab)
        end,
        numberOfGridsInCell = function(tab)
            return owner:numberOfGridsInCell(tab)
        end,
        gridSizeForTable = function(tab, idx)
            return owner:gridSizeForTable(tab, idx)
        end,
        scrollViewDidScroll = function(tab)
            owner:onNeuralGridScrolled(tab)
        end,
    })
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    if tableView.setBounceable then
        tableView:setBounceable(true)
    end
    self.ui.m_pNodeList:addChild(tableView)
    self.m_gridView = tableView

    self:setupNeuralOutsidePanelTouch()

    self.ui.m_titleTxt:setString(getLang("53169801"))
    self.ui.m_pMarquee1:setString(getLang("53169820"))
    self.ui.m_pMarquee2:setString(getLang("53169821"))
    self.ui.m_pMarquee3:setString(getLang("53169822"))
    return true
end

function NewWorldNeuralBuilding:sortBuildingList()
    table.sort(self.buildingList, function(a, b)
        local ra = neuralPointStateSortRank(a and a.state)
        local rb = neuralPointStateSortRank(b and b.state)
        if ra ~= rb then
            return ra < rb
        end
        local sa = neuralPointRemainSec(a)
        local sb = neuralPointRemainSec(b)
        if sa ~= sb then
            return sa < sb
        end
        local ma = neuralPointIsMyAlliance(a)
        local mb = neuralPointIsMyAlliance(b)
        if ma ~= mb then
            return ma
        end
        local la = neuralPointLevel(a)
        local lb = neuralPointLevel(b)
        if la ~= lb then
            return la > lb
        end
        return neuralPointTieKey(a) < neuralPointTieKey(b)
    end)
end

function NewWorldNeuralBuilding:updateBuildingList(tbl)
    self.buildingList = {}
    if tbl and tbl.points then
        for i = 1, #tbl.points do
            self.buildingList[i] = tbl.points[i]
        end
    end
    self:sortBuildingList()
    if self.m_gridView then
        self.m_gridView:reloadData()
    end
end

function NewWorldNeuralBuilding:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function NewWorldNeuralBuilding:onInfoClick()
    self:playClickSound()
        local params = {}
    params.title = getLang("53119871")
    params.info = getLang("53169871")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end
function NewWorldNeuralBuilding:gridAtIndex(tab, idx)
	local dataIdx = idx+1
	if dataIdx>#self.buildingList then
		return
	end
	local cell = tab:dequeueGrid()

	if not cell then
		cell = NewWorldNeuralBuildingCell:create(self)
	end
	cell:refreshCell(self.buildingList[dataIdx],self.type)
	return cell
end

function NewWorldNeuralBuilding:onNeuralBuildingCellActivated(cell, parmas)
	if not cell or not parmas then
		return
	end
	if self:isNeuralGridScrollingRecently() then
		return
	end
	if not self.m_neuralPanel then
		self.m_neuralPanel = NeuralBuildingPanle:create()
	end
	-- PopupBaseView（self）才是 LoadUi 里执行 owner:addChild 的节点；nodeccb 可能无 Lua addChild
	if self.m_neuralPanel:getParent() ~= self then
		if self.m_neuralPanel:getParent() then
			self.m_neuralPanel:removeFromParent()
		end
		self:addChild(self.m_neuralPanel, 999)
	end
	self.m_panelHostCell = cell
	local signCol = 1
	local tag = cell:getTag()
	if tag then
		signCol = (tag % 3) + 1
	end
	self.m_neuralPanel:refresh(parmas, signCol)
	self.m_neuralPanel:setVisible(true)
	self:layoutNeuralPanelBelowCell(cell)
	if self.m_outsidePanelTouchLayer then
		self.m_outsidePanelTouchLayer:setTouchEnabled(true)
	end
end

--- NeuralBuildingPanle：优先贴在点击格下方（间距 gapBelow）；若压住屏幕可视底边则改贴在格子上方（间距 gapAbove）。
function NewWorldNeuralBuilding:layoutNeuralPanelBelowCell(cell)
	if not self.m_neuralPanel or not cell then
		return
	end
	local gw, gh = self:gridSizeForTable(nil, 0)
	-- TableViewMultiCol：grid tag = 全局下标，每行 3 列 → tag % 3 为列 0左 1中 2右
	local signCol = 1
	local tag = cell:getTag()
	if tag ~= nil then
		signCol = (tag % 3) + 1
	end
	local col = signCol - 1

	-- 对齐点：左列用格子底边左端，中用底边中点，右用底边右端（与格子坐标一致，锚点均为 (0,0)）
	local pivotX = (col == 0) and 0 or ((col == 1) and (gw * 0.5) or gw)
	local lpBot = self:convertToNodeSpace(cell:convertToWorldSpace(cc.p(pivotX, 0)))
	local lpTop = self:convertToNodeSpace(cell:convertToWorldSpace(cc.p(pivotX, gh)))

	local gapBelow = 160
	local gapAbove = -200
	local parentW = self:getContentSize().width
	local margin = 12

	local panel = self.m_neuralPanel
	-- CCB 主可视层为 m_pLayer1（545 宽）；根 Layer 常为 (0,0) size，用 0.5/1 锚点会导致中间、右侧错位，统一用左上锚点 + 算左边距
	local pw = 545
	if panel.ui and panel.ui.m_pLayer1 then
		local w = panel.ui.m_pLayer1:getContentSize().width
		if w > 50 then
			pw = w
		end
	end

	local leftEdge
	if col == 0 then
		leftEdge = lpBot.x
	elseif col == 1 then
		leftEdge = lpBot.x - pw * 0.5
	else
		leftEdge = lpBot.x - pw
	end

	leftEdge = math.max(margin, math.min(leftEdge, parentW - margin - pw))

	panel:setAnchorPoint(cc.p(0, 1))

	local posBelowY = lpBot.y - gapBelow
	panel:setPosition(leftEdge, posBelowY)

	local dir = cc.Director:getInstance()
	local vo = cc.p(0, 0)
	if dir.getVisibleOrigin then
		local o = dir:getVisibleOrigin()
		if o then
			vo = cc.p(o.x or 0, o.y or 0)
		end
	end
	local edgePad = 12
	if CCCommonUtilsForLua and CCCommonUtilsForLua:call("checkBeIphoneX") then
		edgePad = math.max(edgePad, 28)
	end
	local visibleBottomWorld = vo.y + edgePad

	local bb = panel:getBoundingBox()
	local corners = {
		self:convertToWorldSpace(cc.p(bb.x, bb.y)),
		self:convertToWorldSpace(cc.p(bb.x + bb.width, bb.y)),
		self:convertToWorldSpace(cc.p(bb.x, bb.y + bb.height)),
		self:convertToWorldSpace(cc.p(bb.x + bb.width, bb.y + bb.height)),
	}
	local minWorldY = math.min(corners[1].y, corners[2].y, corners[3].y, corners[4].y)

	local placeAbove = minWorldY < visibleBottomWorld
	if placeAbove then
		local panelH = bb.height
		panel:setPosition(leftEdge, lpTop.y + gapAbove + panelH)
	end
	if panel.applySpriteSignForPanelPlacement then
		panel:applySpriteSignForPanelPlacement(placeAbove)
	end
end

function NewWorldNeuralBuilding:closeNeuralBuildingPanel()
	if self.m_neuralPanel then
		self.m_neuralPanel:setVisible(false)
	end
	self.m_panelHostCell = nil
	if self.m_outsidePanelTouchLayer then
		self.m_outsidePanelTouchLayer:setTouchEnabled(false)
	end
end

function NewWorldNeuralBuilding:onNeuralGridScrolled(tab)
	self.m_lastNeuralGridScrollClock = os.clock()
	self:closeNeuralBuildingPanel()
end

function NewWorldNeuralBuilding:isNeuralGridScrollingRecently()
	if not self.m_lastNeuralGridScrollClock then
		return false
	end
	return os.clock() - self.m_lastNeuralGridScrollClock < 0.15
end

function NewWorldNeuralBuilding:setupNeuralOutsidePanelTouch()
	self.m_outsidePanelTouchLayer = cc.Layer:create()
	self:addChild(self.m_outsidePanelTouchLayer, 150)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			self.m_outsidePanelTouchStart = cc.p(x, y)
			return true
		elseif eventType == "ended" then
			self:onNeuralOutsidePanelTouchEnded(x, y)
		end
	end
	self.m_outsidePanelTouchLayer:registerScriptTouchHandler(touchHandle)
	self.m_outsidePanelTouchLayer:setTouchEnabled(false)
	self.m_outsidePanelTouchLayer:setSwallowsTouches(false)
end

function NewWorldNeuralBuilding:onNeuralOutsidePanelTouchEnded(x, y)
	if not self.m_neuralPanel or not self.m_neuralPanel:isVisible() then
		return
	end
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.m_outsidePanelTouchStart or cc.p(x, y)) > dis then
		return
	end
	local panelRoot = self.m_neuralPanel.ui and self.m_neuralPanel.ui.m_pLayer1 or self.m_neuralPanel
	if isTouchInside(panelRoot, x, y) then
		return
	end
	if self.ui.m_pNodeList and isTouchInside(self.ui.m_pNodeList, x, y) then
		return
	end
	self:closeNeuralBuildingPanel()
end

function NewWorldNeuralBuilding:numberOfCellsInTableView(tab)
	return math.ceil(#self.buildingList / 3)
end

function NewWorldNeuralBuilding:numberOfGridsInCell(tab)
	return 3
end


function NewWorldNeuralBuilding:gridSizeForTable(tab, idx)
	return 210 , 330
end


function NewWorldNeuralBuilding:onBackCommon()
    self:playClickSound()
	self:call("closeSelf")
end

--- 生效加成：请求 effectCenter.single(type=NEUTRAL_OP)，弹窗内解析 LuaEffectController（展示层暂复用 CommonInfoViewNew.ccbi）
function NewWorldNeuralBuilding:onButtonEffect()
    self:playClickSound()
	self:closeNeuralBuildingPanel()
	local view = Drequire("game.NewWorldNeural.NewWorldNeuralNeutralOpEffectView"):create()
	if view then
		PopupViewController:addPopupView(view)
	end
end

function NewWorldNeuralBuilding:onEnter()
    	gNotifierCenter:listen("neutralOp.info", self.updateBuildingList, self)
   -- UIComponent:call("showPopupView", 1)
    NeuralController:reqNewWorldNeuralBuildingList()
end

function NewWorldNeuralBuilding:onExit()
    gNotifierCenter:ignore("neutralOp.info", self.updateBuildingList, self)
  
end
-----------------------------------------------------------
function NewWorldNeuralBuildingCell:create(owner)
    local view = NewWorldNeuralBuildingCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NewWorldNeuralBuildingCell.ccbi",0,nil,true,nil)

    if view:initView(owner) then
        return view
    end
end

function NewWorldNeuralBuildingCell:initView(owner)

	self.m_owner = owner
    
    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.startTouchPt = cc.p(0, 0)
	self.m_touchMovedFar = false
	self.touchLayer = cc.Layer:create()
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
			self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
    self:addChild(self.touchLayer)

    return true
end 

function NewWorldNeuralBuildingCell:onEnter()
end 

function NewWorldNeuralBuildingCell:onExit()
    self:unscheduleScriptEntry()
end 

function NewWorldNeuralBuildingCell:ensurePlacePosLayoutCache()
    if self._placePosLayoutCached then
        return
    end
    if not self.ui then
        return
    end
    local posLabel = self.ui.m_placePos
    local timeLabel = self.ui.m_placeLabel
    if not posLabel or not timeLabel then
        return
    end
    self._placePosOriginalPos = cc.p(posLabel:getPosition())
    self._placeLabelPos = cc.p(timeLabel:getPosition())
    self._placePosLayoutCached = true
end

function NewWorldNeuralBuildingCell:refreshPlacePosLayout()
    self:ensurePlacePosLayoutCache()
    if not self.ui then
        return
    end
    local posLabel = self.ui.m_placePos
    local timeLabel = self.ui.m_placeLabel
    if not posLabel or not timeLabel then
        return
    end

    if timeLabel:isVisible() then
        if self._placePosOriginalPos then
            posLabel:setPosition(self._placePosOriginalPos)
        end
    else
        if self._placeLabelPos then
            posLabel:setPosition(self._placeLabelPos)
        end
    end
end

function NewWorldNeuralBuildingCell:_touchHitForNeuralCell( x, y )
	if not self.ui or not self.ui.m_touchNode then
		return false
	end
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		return false
	end
	local owner = self.m_owner
	if owner and owner.ui and owner.ui.m_pNodeList then
		if not isTouchInside(owner.ui.m_pNodeList, x, y) then
			return false
		end
	end
	return true
end

function NewWorldNeuralBuildingCell:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function NewWorldNeuralBuildingCell:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	self.m_touchMovedFar = false
	return self:_touchHitForNeuralCell(x, y)
end

function NewWorldNeuralBuildingCell:onTouchMoved(x, y)
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		self.m_touchMovedFar = true
	end
end

function NewWorldNeuralBuildingCell:onTouchEnded( x, y )
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if self.m_touchMovedFar or cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end

	if not self:_touchHitForNeuralCell(x, y) then
		return
	end

	if self.m_owner and self.m_owner.isNeuralGridScrollingRecently and self.m_owner:isNeuralGridScrollingRecently() then
		return
	end
	self:playClickSound()
	if self.m_owner and self.m_owner.onNeuralBuildingCellActivated then
		self.m_owner:onNeuralBuildingCellActivated(self, self.parmas)
	end
end


function NewWorldNeuralBuildingCell:refreshCell(parmas,type)
 	self.parmas = parmas
	self.type = type
    self.m_state = self.parmas.state
    self.config = NeuralController:getBuildInfo(self.parmas.configId)
    applyNeutralOpSpritePicFromConfig(self.ui and self.ui.m_pSpritePic, self.config)
    ensureNeutralOpBuildingCellChrome(self.ui)
    self:refreshStatUnplaceLabel1()
    
    self.ui.m_placeLabel :setVisible(false)
    self:unscheduleScriptEntry()

    local posLabel = self.ui and self.ui.m_placePos
    if posLabel then
        local px = tonumber(self.parmas and self.parmas.x)
        local py = tonumber(self.parmas and self.parmas.y)
        -- m_placePos 为测试用坐标显示：非测试服强制隐藏；测试服按数据是否完整显示
        if utils.isTestServer() and px and py then
            posLabel:setVisible(true)
            posLabel:setString(string.format("(%d,%d)", math.floor(px), math.floor(py)))
        else
            posLabel:setVisible(false)
        end
    end

    if self.parmas.endTime and self.parmas.endTime ~= "" then
        local absSec = tonumber(self.parmas.endTime) / 1000
        if absSec then
            local remain = math.floor(absSec - getTimeStamp())
            if remain > 0 then
                self.m_endTimeAbsSec = absSec
                self.ui.m_placeLabel:setVisible(true)
                self.ui.m_placeLabel:setString(CC_SECTOA(remain))
                self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime() end, 1, false)
            end
        end
    end

    self:refreshPlacePosLayout()
    
    
end

function NewWorldNeuralBuildingCell:updateTime(dt)
    if not self.m_endTimeAbsSec then
        self:unscheduleScriptEntry()
        return
    end
    local remain = math.floor(self.m_endTimeAbsSec - getTimeStamp())
    if remain > 0 then
        self.ui.m_placeLabel:setString(CC_SECTOA(remain))
    else
        self:unscheduleScriptEntry()
        self.ui.m_placeLabel:setVisible(false)
        self:refreshPlacePosLayout()
    end
end

function NewWorldNeuralBuildingCell:unscheduleScriptEntry()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        self.v_scheduleId = nil
    end
    self.m_endTimeAbsSec = nil
end 

--- 缓存 CCB 上 m_nameLabel / m_abrNameLabel 的坐标，用于无联盟文案时据点名在两槽位之间居中
function NewWorldNeuralBuildingCell:ensureNameAbrLayoutCache()
    if self._nameAbrLayoutCached then
        return
    end
    local lblN = self.ui.m_nameLabel
    local lblA = self.ui.m_abrNameLabel
    if not lblN or not lblA then
        return
    end
    local pN = cc.p(lblN:getPosition())
    local pA = cc.p(lblA:getPosition())
    self._posNameLabel = pN
    self._posAbrNameLabel = pA
    self._posNameMergedCenter = cc.p((pN.x + pA.x) * 0.5, (pN.y + pA.y) * 0.5)
    self._nameAbrLayoutCached = true
end

--- `m_statUnplaceLabel1` 仅展示状态数值；颜色仅按状态值（与联盟无关）
--- `m_abrNameLabel` / `m_nameLabel`：我方绿、他方红、无归属白（依 allianceId）
function NewWorldNeuralBuildingCell:refreshStatUnplaceLabel1()
    local st = tonumber(self.m_state) or 0

    local params = self.parmas or {}
    local allianceName = params.allianceName
    local allianceId = params.allianceId
    local showExtra = (st == OpState.OccupiedContesting or st == OpState.ControlledShield or st == OpState.OccupiedPostShield)

    local buildingName = ""
    if self.config and self.config.name then
        buildingName = getLang(self.config.name)
    end

    local occAid = ""
    if allianceId ~= nil and allianceId ~= "" then
        local s = tostring(allianceId)
        if s ~= "0" then
            occAid = s
        end
    end
    local c3ByOwner
    if occAid == "" then
        c3ByOwner = utils.c3bFromColorKey("FFFFFF")
    else
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local myAid = ""
        if playerInfo and playerInfo:call("isInAlliance") then
            myAid = tostring(playerInfo:call("getAllianceId") or "")
        end
        if myAid ~= "" and myAid == occAid then
            c3ByOwner = utils.c3bFromColorKey("12C326")
        else
            c3ByOwner = utils.c3bFromColorKey("D52B2B")
        end
    end

    local lbl = self.ui.m_statUnplaceLabel1
    if lbl then
        local stateStr = NewWorldNeuralControllerModule.getOpStateDisplayLangId(self.m_state)
       
        lbl:setString(getLang(stateStr))

        local c3
        if st == OpState.OpenUnclaimed or st == OpState.OccupiedContesting or st == OpState.OccupiedPostShield then
            c3 = utils.c3bFromColorKey("D52B2B")
        else
            c3 = utils.c3bFromColorKey("FFFFFF")
        end
        if c3 then
            lbl:setColor(c3)
        end
    end

    self:ensureNameAbrLayoutCache()

    local lblAlliance = self.ui.m_abrNameLabel
    local showAl = showExtra and allianceName and allianceName ~= ""

    if lblAlliance then
        lblAlliance:setVisible(showAl)
        if self._posAbrNameLabel then
            lblAlliance:setPosition(self._posAbrNameLabel)
        end
        if showAl then
            lblAlliance:setString(allianceName)
            if c3ByOwner then
                lblAlliance:setColor(c3ByOwner)
            end
        end
    end

    local lblName = self.ui.m_nameLabel
    if lblName then
        local showNm = buildingName ~= ""
        lblName:setVisible(showNm)
        if showNm then
            lblName:setString(buildingName)
            if c3ByOwner then
                lblName:setColor(c3ByOwner)
            end
            if self._posNameLabel and self._posNameMergedCenter then
                if showAl then
                    lblName:setPosition(self._posNameLabel)
                else
                    lblName:setPosition(self._posNameMergedCenter)
                end
            end
        elseif self._posNameLabel then
            lblName:setPosition(self._posNameLabel)
        end
    end
end

function NeuralBuildingPanle:create()
    local view = NeuralBuildingPanle.new()
    utils.getExtendClass("Template_ui"):create(view, "NeuralBuildingPanle.ccbi", 0, nil, true, {"onButtonGo"})
    if view:initView() then
        return view
    end
end

function NeuralBuildingPanle:initView()
    ButtonSmoker:setText(self.ui.m_pControlButton8, "681504")
    return true
end

--- signIndex: 1/2/3；刷新时仅记下列号，三角最终位置由 layout 后 applySpriteSignForPanelPlacement 按上/下方决定
function NeuralBuildingPanle:layoutSpriteSignByIndex(signIndex)
	if not self.ui or not self.ui.m_pSpriteSign then
		return
	end
	local n = tonumber(signIndex) or 1
	if n < 1 then
		n = 1
	end
	if n > 3 then
		n = 3
	end
	self._signArrowSlot = n
end

--- placeAbove=true：面板在格上方 → 三角对齐 P4~P6 且 scaleY 取负；placeAbove=false：在格下方 → 对齐 P1~P3 且正向缩放
function NeuralBuildingPanle:applySpriteSignForPanelPlacement(placeAbove)
	local ui = self.ui
	if not ui or not ui.m_pSpriteSign then
		return
	end
	local spr = ui.m_pSpriteSign
	local n = self._signArrowSlot or 1

	if not self._signScaleYMagnitude then
		local sy = math.abs(spr:getScaleY())
		self._signScaleYMagnitude = (sy > 0.001) and sy or 1
	end

	if placeAbove then
		local refFlip = ui["m_pNodeP" .. (n + 3)]
		if refFlip then
			spr:setPosition(refFlip:getPosition())
			spr:setScaleY(-self._signScaleYMagnitude)
		else
			local ref = ui["m_pNodeP" .. n]
			if ref then
				spr:setPosition(ref:getPosition())
			end
			spr:setScaleY(self._signScaleYMagnitude)
		end
	else
		local ref = ui["m_pNodeP" .. n]
		if ref then
			spr:setPosition(ref:getPosition())
		end
		spr:setScaleY(self._signScaleYMagnitude)
	end
end

function NeuralBuildingPanle:refresh(parmas, signIndex)
    self.m_parmas = parmas
    self.config = NeuralController:getBuildInfo(self.m_parmas.configId)
    if self.ui and self.ui.m_pLabelTTF7 then
        local txt = ""
        if parmas then
            local cfg = NeuralController:getBuildInfo(parmas.configId)
            if cfg and cfg.name then
                txt = getLang(cfg.name)
            end
        end
        self.ui.m_pLabelTTF7:setString(txt)
    end
    self:layoutSpriteSignByIndex(signIndex)
    local nameLbl = self.ui and self.ui.m_pLabelEffectName
    local valLbl = self.ui and self.ui.m_pLabelEffectValue
    if not self.config or not self.config.effect or not nameLbl or not valLbl then
        return
    end
    local descStr, valueStr = NewWorldNeuralControllerModule.formatNeutralOpEffectDisplay(self.config.effect)
    if not descStr or not valueStr then
        return
    end
    if not self._posEffectName0 then
        self._posEffectName0 = cc.p(nameLbl:getPosition())
    end
    nameLbl:setPosition(self._posEffectName0)
    nameLbl:setString(descStr)
    valLbl:setString(valueStr)
    local nameW = nameLbl:getContentSize().width
    local gap = 10
    valLbl:setPosition(self._posEffectName0.x + nameW + gap, self._posEffectName0.y)
end

function NeuralBuildingPanle:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function NeuralBuildingPanle:onButtonGo()
    self:playClickSound()

     PopupViewController:call("forceClearAll", true)
     local point = ccp(atoi(self.m_parmas.x), atoi(self.m_parmas.y))
     if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
            local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
            WorldMapView:call("gotoTilePoint1", point, selfServerId)
    else
        local posIndex = WorldController:call("getIndexByPoint", point)
        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, posIndex)
    end
end
return NewWorldNeuralBuilding
