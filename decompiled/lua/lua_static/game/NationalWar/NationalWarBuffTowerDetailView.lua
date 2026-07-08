local NationalWarBuffTowerDetailView = class("NationalWarBuffTowerDetailView", PopupBaseView)

local cellWidth = 0
local cellHeight = 122

function NationalWarBuffTowerDetailView:create(buildId, cityIndex, state)
	local view = NationalWarBuffTowerDetailView.new()
	Drequire("game.NationalWar.NationalWarBuffTowerDetailView_ui"):create(view, 0)
	view:initView(buildId, cityIndex, state)
	return view
end

function NationalWarBuffTowerDetailView:initView(buildId, cityIndex, state)
	self.buildId = buildId
	self.cityIndex = cityIndex
	self.smallCellOpenHeight = 0
	self.state = state
	
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_2_face")
	CCLoadSprite:call("loadDynamicResourceByName", "crossThrone_entry")
	CCLoadSprite:call("loadDynamicResourceByName", "science")
	CCLoadSprite:call("doResourceByCommonIndex", 204, true)
	CCLoadSprite:call("doResourceByCommonIndex", 5, true)

	self.nwCtl = require("game.NationalWar.NationalWarController")
	self.nwCtl:reqBuildData(self.cityIndex)

	self:setHDPanelFlag(true)

	self:call("setSwallowsTouches", true)
	self:call("setModelLayerDisplay", true)
	
	local clipSize = self.ui.m_picNode:getContentSize()
    self.m_clipNode = CCClipNode:call("create", clipSize.width, clipSize.height)
    self.ui.m_picNode:addChild(self.m_clipNode)

    local banner = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(buildId), "building_banner")
    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(buildId), "building_dialog")
    local buffNum = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(buildId), "buff_value")
    local buffDesc = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(buildId), "buff_dialog")
    self.ui.m_desLabel:setString(getLang(buffDesc, tostring(buffNum)))
    self.ui.m_titleTxt:setString(getLang(name))
	self.ui.m_stateLabel:setString(getLang("9200829"))

	-- 国战优化
	if self.nwCtl:isNewTowerOpen() then
		self.ui.m_desLabel:setVisible(false)
		self.ui.m_nodeBuff:setVisible(true)
		self.ui.m_nodeBuff:removeAllChildren()

		local buffArr = {}
		local buffStr = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(buildId), "buff_show")
		if buffStr and buffStr ~="" then
			local temp_arr_1 = string.split(buffStr, "|")
			for j=1, #temp_arr_1 do
				local temp_arr_2 = string.split(temp_arr_1[j], ";")
				if buffArr[tostring(temp_arr_2[1])] then
					buffArr[tostring(temp_arr_2[1])].value = buffArr[tostring(temp_arr_2[1])].value + tonumber(temp_arr_2[2])
				else
					buffArr[tostring(temp_arr_2[1])] = {dialog=temp_arr_2[1], value=tonumber(temp_arr_2[2]),icon=temp_arr_2[3]}
				end
			end

			local i = 0
			for k, v in pairs(buffArr) do
				local oneData = {pic =v.icon, scale= 1, name = "", desc = getLang(v.dialog, v.value)}
				local cell = Drequire("game.NationalWar.NationalWarBuffCell"):create()
				cell:setAnchorPoint(ccp(0,0))
				cell:refreshCell(oneData, i)
				cell:setPosition(ccp(90*i, 0))
				self.ui.m_nodeBuff:addChild(cell)
				i = i+1
			end
			self.ui.m_nodeBuff:setPositionX(320-i*90/2)
		else
			self.ui.m_desLabel:setVisible(true)
			self.ui.m_nodeBuff:setVisible(false)
		end
	end

    local bg = CCLoadSprite:createSprite(banner)
    local bgSize = bg:getContentSize()
    bg:setAnchorPoint(ccp(0, 0))
    bg:setPosition((clipSize.width - bgSize.width) / 2, (clipSize.height - bgSize.height))
	self.m_clipNode:addChild(bg)

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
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

	self:addLoadingAni()

	self.dataList = {}
	self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()

	self.m_tableView:registerScriptHandler(function(tab, cell) self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)
end

function NationalWarBuffTowerDetailView:addLoadingAni()
	self:removeLoadingAni()

	self.m_loadingIcon = CCLoadSprite:call("createSprite", "loading_1.png")
	self.m_loadingIcon:setAnchorPoint(ccp(0.5, 0.5))

	local cSize = self.ui.m_listNode:getContentSize()
	self.m_loadingIcon:setPosition(ccp(cSize.width / 2, cSize.height / 2))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	self.m_loadingIcon:runAction(rotateForever)
	self.ui.m_listNode:addChild(self.m_loadingIcon, 1000000)
end

function NationalWarBuffTowerDetailView:removeLoadingAni()
	if self.m_loadingIcon then
		self.ui.m_listNode:removeChild(self.m_loadingIcon)
		self.m_loadingIcon = nil
	end
end

function NationalWarBuffTowerDetailView:onEnter( ... )
	UIComponent:call("showPopupView", 1)
	self:call("setModelLayerOpacity", 255)
	self:call("setModelLayerPosition", self.ui.m_topNode:getPosition())

	local function callback1(param) self:updateView(param) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "NationalWarBuildMsg")

	local function callback2(param) self:refreshTableView() end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "crossthrone.cellTouch")

end

function NationalWarBuffTowerDetailView:onExit( ... )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NationalWarBuildMsg")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "crossthrone.cellTouch")
end

function NationalWarBuffTowerDetailView:updateView(ref )
	if not ref then return end
	self:removeLoadingAni()
	local tbl = dictToLuaTable(ref)   

	self.dataList = {}
	self.sourceData = tbl
	local isNpcInside = false
	local allArmyList = {}
	local nowContain = 0
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local selfAllianceId = playerInfo:call("getAllianceId")

	if tbl.soldiers then
		isNpcInside = true
		local npcData = {}
		npcData.isNpcInside = isNpcInside
        npcData.soldiers = tbl.soldiers
        npcData.name = getLang("9200819")
        npcData.pic = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(self.buildId), "building_pic")
        local totalTroops = 0
        for i=1,#tbl.soldiers do
            totalTroops = totalTroops + tonumber(tbl.soldiers[i].count)
        end
        npcData.totalTroops = totalTroops
        self.dataList[1] = npcData
	elseif tbl.army then
		self.dataList = tbl.army
	else
		
	end

	for i,v in ipairs(self.dataList) do
        self.dataList[i].isOpen = "0"
        nowContain = nowContain + tonumber(self.dataList[i].totalTroops)
    end
	self.canMarch = true
	if tbl.maxSoldiers then
		nowContain = math.min(nowContain,tonumber(tbl.maxSoldiers))
		--self.m_tipsLabel:setString(getLang("165042",nowContain .. "/" .. tbl.maxSoldiers))
		if nowContain >= tonumber(tbl.maxSoldiers) then
			self.canMarch = false
		else
			self.canMarch = true
		end
	end  

	--检查军队是否可见
	if tbl.owner and selfAllianceId == tbl.owner.allianceId or isNpcInside then
		self.canSeeArmy = true
		if isNpcInside or self.state ~= 1 then --npc时，不能驻守 / 不在战斗期，不能驻守
			self.canMarch = false
		end
		self.m_tableView:reloadData()
	else
		self.canSeeArmy = false
		self.canMarch = false
	end

	if tbl.owner and tbl.owner.serverId then
		self.ui.m_tileLabel:setString("#" .. tbl.owner.serverId .. getLang("140125")) -- 占领中
	else
		self.ui.m_tileLabel:setString(getLang("9201028")) -- 暂无驻军
	end
end

function NationalWarBuffTowerDetailView:tableCellTouched(tab,cell)
	if cell then 
		cell:touchCellCB() 
	end
end

function NationalWarBuffTowerDetailView:cellSizeForTable(tab,idx)
	if self.canSeeArmy == false then
		return 0, 0
	end
	local idIndex = idx + 1
	if self.canMarch and idIndex == #self.dataList + 1 then
		return cellWidth,cellHeight
	end
	if idIndex > #self.dataList then
		return 0, 0
	end
	local nowcellHeight = cellHeight
	if self.dataList[idIndex].isOpen == "1" then
		nowcellHeight = nowcellHeight + self.smallCellOpenHeight
	end
	return cellWidth, nowcellHeight    
end

function NationalWarBuffTowerDetailView:tableCellAtIndex(tab, idx)
	if self.canSeeArmy == false then return end
	    
	local idIndex = idx + 1
	if self.canMarch and idIndex == #self.dataList + 1 then--最末行添加“+”
		if idIndex > #self.dataList + 1 then return end
		local cell = tab:dequeueCell()
		if not cell then
			cell = Drequire("game.NationalWar.NationalWarBuffTowerDetailCell"):create()
		end	
		cell:refresh(-1, {}, self.cityIndex)
		return cell   
	end

	if idIndex > #self.dataList then return end
	local cell = tab:dequeueCell()
	if not cell then
		Dprint("self.dataList", self.dataList)
		cell = Drequire("game.NationalWar.NationalWarBuffTowerDetailCell"):create()
	end

	local function setOpenHeight(height)
		self.smallCellOpenHeight = height
	end
	cell:refresh(self.dataList[idIndex], self.dataList, self.cityIndex, setOpenHeight)
	return cell    
end

function NationalWarBuffTowerDetailView:numberOfCellsInTableView(tab)
    if self.canSeeArmy == false then
        return 0 
    else
        if self.canMarch then
            return table.getn(self.dataList) + 1 --最末行添加“+”
        else        
            return table.getn(self.dataList)
        end
    end
end

function NationalWarBuffTowerDetailView:refreshTableView( )
    local curr = self.m_tableView:getContentOffset()
    local max = self.m_tableView:maxContainerOffset()
    local min = self.m_tableView:minContainerOffset()
    self.m_tableView:reloadData()
    curr.y = curr.y + self.m_tableView:minContainerOffset().y - min.y
    if curr.y > self.m_tableView:maxContainerOffset(). y then
    	curr.y = self.m_tableView:maxContainerOffset(). y
    end
   	if curr.y < self.m_tableView:minContainerOffset().y then
   		curr.y = self.m_tableView:minContainerOffset().y
   	end
    self.m_tableView:setContentOffset(curr)
end

function NationalWarBuffTowerDetailView:onTouchBegan(x, y)
	return false
end

function NationalWarBuffTowerDetailView:onTouchMoved(x, y)

end

function NationalWarBuffTowerDetailView:onTouchEnded(x, y)
	
end

return NationalWarBuffTowerDetailView