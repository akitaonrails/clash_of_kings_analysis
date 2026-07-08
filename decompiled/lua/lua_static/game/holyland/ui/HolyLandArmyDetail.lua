
local HolyLandArmyDetail = class("HolyLandArmyDetail", PopupBaseView)
local HolyLandArmyDetailCell = class("HolyLandArmyDetailCell", cc.Layer)

function HolyLandArmyDetailCell:create(index, data,camp,len,isNPC)
	local node = HolyLandArmyDetailCell.new()
	Drequire("game.holyland.ui.HolyLandArmyDetailCell_ui"):create(node, 1)
	self.m_get = true
	node:refreshCell(index,data ,camp,len,isNPC)
	return node
end

function HolyLandArmyDetailCell:refreshCell(index, data,camp,len,isNPC)
	self.index = index
	self.m_data = data

	self.ui.m_nameLab:setString(data.name)
	if data.pic and data.pic ~= "" then
		self.ui.m_icon:setSpriteFrame(data.pic..".png")
	end
	
	self.ui.m_icon:setScale(0.5)
	self.ui.m_powerLab:setString(CC_CMDITOA(data.curPower))

	local color = data.isSelf == true and cc.c3b(18,195,38) or cc.c3b(188,188,188)
	self.ui.m_nameLab:setColor(color)
	self.ui.m_powerLab:setColor(color)
	self.ui.m_teamLab:setColor(color)
	self.ui.m_teamLab:setString(getLang("53108025",data.index))
	print("HolyLandArmyDetailCell",index)
	-- if index + 1 ~= tonumber(data.totalSize) and index + 1 == len then
	-- 	self.m_get = false
	-- 	gNotifierCenter:trigger("get_next_data", data)
	-- end
end

function HolyLandArmyDetailCell:onAgreeClick()
    print("onAgreeClick")
	HolyLandController.getInstance():getCmdManager():reqAgreeApplyCamp(self.m_data.uid,2)

end

function HolyLandArmyDetailCell:onEnter()
	
end

function HolyLandArmyDetailCell:onExit()
	 
end


local HolyLandArmyDetailCell1 = class("HolyLandArmyDetailCell1", cc.Layer)

function HolyLandArmyDetailCell1:create(index, data,camp,len,isNPC)
	local node = HolyLandArmyDetailCell1.new()
	Drequire("game.holyland.ui.HolyLandArmyDetailCell1_ui"):create(node, 1)
	self.m_get = true
	node:refreshCell(index,data ,camp,len,isNPC)
	return node
end

function HolyLandArmyDetailCell1:refreshCell(index, data,camp,len,isNPC)
	self.index = index
	self.m_data = data
	
   
	local npc = HolyLandController:getInstance():getConfigModel():getNpcById(data.npcId)
	if npc then
		 local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(npc.icon..".png")
		if sf then
			self.ui.m_icon:setSpriteFrame(sf)
		end
		self.ui.m_nameLab:setString("x"..CC_CMDITOA(data.npcNum))
		self.ui.m_powerLab:setString("Unknown")
		self.ui.m_icon:setScale(0.55)

		local levelSf = CCLoadSprite:call("getSF", string.format("Roman_%s.png", npc.level))
		if levelSf then
			self.ui.m_sprLevel:setSpriteFrame(levelSf)
		end
	end
	--self.ui.m_powerIcon:setVisible(true)
	
end

function HolyLandArmyDetailCell1:onAgreeClick()
    print("onAgreeClick")
	HolyLandController.getInstance():getCmdManager():reqAgreeApplyCamp(self.m_data.uid,2)

end

function HolyLandArmyDetailCell1:onEnter()
	
end

function HolyLandArmyDetailCell1:onExit()
	 
end




function HolyLandArmyDetail:create(data)
	local view = HolyLandArmyDetail.new()
	if data.targetNode then
		Drequire("game.holyland.ui.HolyLandArmyDetail1_ui"):create(view, 1)
	else
		Drequire("game.holyland.ui.HolyLandArmyDetail_ui"):create(view, 1)
	end
    
    view:initView(data)
	return view
end

function HolyLandArmyDetail:initView(data)
	self.ui.m_titleLabel:setString(getLang("53107858"))

	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
	
	self.m_isBirth = false -- 马车和出生点 不显示上限
	self.pageNum = 0
	self.m_fist = true
	self.m_list = {}
	self.m_tableData = {}
	self:createTableView()
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)

	self.m_data = data
	self.m_nodeId = data.nodeId
	
	if data.targetNode then
		self.m_isBirth = true
		HolyLandController.getInstance():getCmdManager():reqGetAssembleArmyInfo(data.nodeId,0,data.targetNode)
	else
		self.m_nodeId = data.info.nodeId
		self.m_isBirth = data.info.isBirth
		HolyLandController.getInstance():getCmdManager():reqGetDefInfoByNode(data.info.nodeId,0)
	end
    
	

    
    return true
end

function HolyLandArmyDetail:onSendCmd()
	if #self.m_tableData >= self.m_params.totalSize then
		
		return
	end

	
	if self.m_data.targetNode then
		HolyLandController.getInstance():getCmdManager():reqGetAssembleArmyInfo(self.m_data.nodeId,self.pageNum,self.m_data.targetNode)
	else
		
		HolyLandController.getInstance():getCmdManager():reqGetDefInfoByNode(self.m_data.info.nodeId,self.pageNum)
	end
end

function HolyLandArmyDetail:createTableView()
	self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()

	local function scrollViewDidScroll( view )
		return self:scrollViewDidScroll(view)
	end

	self.m_tableView:registerScriptHandler(scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end

function HolyLandArmyDetail:selectCallBack(idx)
	
end

function HolyLandArmyDetail:scrollViewDidScroll(view)
    if not self.rankBack then 
        return 
    end
    local mindy = self.m_tableView:minContainerOffset().y
    local dy = self.m_tableView:getContentOffset().y
    --local rankInfo = self.ctrl.m_rankInfo
    if self.pageNum + 1 >= atoi(self.m_params.totalPage) then return end
	local dy = self.m_tableView:getContentOffset().y
    if dy > 0 then
        self.rankBack = false
		self.pageNum = self.pageNum + 1
        self:onSendCmd()
        
    end
end

function HolyLandArmyDetail:cellSizeForTable(table, idx)
    return 533, 115
end

function HolyLandArmyDetail:tableCellAtIndex(table, idx)
	--local dataType, warSituationData = self:getWarSituationDataAtIndex(idx)
	local  data = self.m_tableData[idx+1]
	local cell = table:dequeueCell()
	if cell then
		cell:refreshCell(idx, data,self.m_camp,#self.m_tableData,self.m_params.isNPC)
	else
		if self.m_params.isNPC then
			cell = HolyLandArmyDetailCell1:create(idx, data,self.m_camp,#self.m_tableData,self.m_params.isNPC)
		else
			cell = HolyLandArmyDetailCell:create(idx, data,self.m_camp,#self.m_tableData,self.m_params.isNPC)
		end
	end
	return cell
end

function HolyLandArmyDetail:numberOfCellsInTableView(table)
	local count = #self.m_tableData
	return count
end

function HolyLandArmyDetail:onCloseButtonClick()
	self:closeSelf()
end

function HolyLandArmyDetail:onEnter()
	registerScriptObserver(self, self.onGetData, "sanctuaryBuilding.getDefInfoByNode")
	registerScriptObserver(self, self.onGetData, "sanctuaryBuilding.getAssembleArmyInfo")
	--gNotifierCenter:listen("get_next_data", self.onSendCmd, self)
	
end

function HolyLandArmyDetail:onExit()
	unregisterScriptObserver(self, "sanctuaryBuilding.getDefInfoByNode")
	unregisterScriptObserver(self, "sanctuaryBuilding.getAssembleArmyInfo")
	--gNotifierCenter:ignore("get_next_data", self.onSendCmd, self)
end

function HolyLandArmyDetail:onGetData(params)
	local data = dictToLuaTable(params)
	if (data.page + 1) * data.pageSize <= #self.m_tableData then
		return
	end
	self.campList = data.info
	self.m_params = data
	self.m_camp = data.camp
	if data.powerTotal then
		self.ui.m_power:setString(CC_CMDITOA(data.powerTotal))
	else
		self.ui.m_power:setString(0)
	end
	if data.myinfo then
		table.sort( data.myinfo, function(a, b)
			return (tonumber(a.index) or 0) < (tonumber(b.index) or 0)
		end)
	end
	
	-- 自己的部队放在最上面
	local myArmyNum = 0
	if #self.m_tableData == 0 and data.myinfo then
		for key, v in pairs(data.myinfo) do
			v.isSelf = true
			table.insert(self.m_tableData,v)
		end
		myArmyNum = #data.myinfo
	end

	if data.isNPC then
		for key, v in pairs(data.info) do
			table.insert(self.m_tableData,v)
		end
		self.ui.m_power:setString("Unknown")
	else
		if tonumber(data.page) == #self.m_list then
			table.insert(self.m_list,data.info)
			for key, v in pairs(data.info) do
				table.insert(self.m_tableData,v)
			end
		end
	end
	
	
	if #self.m_tableData == 0 then
		self.ui.m_emptyLabDes:setString(getLang("53107885"))
	else
		self.ui.m_emptyLabDes:setString("")
	end

	local maxCount = 0
	local cityStaticData = HolyLandController:getInstance():getCityStaticDataById(tonumber(self.m_nodeId))
	if cityStaticData then
		local buildingConfig = HolyLandController:getInstance():getConfigModel():getBuildingConfigById(cityStaticData.b)
		if buildingConfig then
			maxCount = tonumber(buildingConfig.userMax)*3
		end
	end

	local armcurNum = (data.totalSize == nil and 0 or data.totalSize) + myArmyNum
	local maxCountStr = self.m_isBirth == true and "∞" or maxCount
	self.ui.m_armyCount:setString(armcurNum.."/"..maxCountStr)
	if self.m_data.targetNode  then
		
	else
		local cityStaticData = HolyLandController:getInstance():getCityStaticDataById(self.m_data.info.nodeId)
		local userMax = 0
		if cityStaticData then
			local buildingConfig = HolyLandController:getInstance():getConfigModel():getBuildingConfigById(cityStaticData.b)
			if buildingConfig then
				data.level = buildingConfig.level
				userMax = buildingConfig.userMax
 
			end
  			local nodeCfg = HolyLandController.getInstance():getConfigModel():getCityConfigByIndex(self.m_data.info.nodeId)
			if nodeCfg then
				self.ui.m_titleLabel:setString(getLang(nodeCfg.name))
			end
		end
		
		self.ui.m_powerValue:setString("+"..data.buildPower)
		self.ui.m_powerValueSpr:setPositionX(self.ui.m_powerValue:getPositionX() - self.ui.m_powerValue:getContentSize().width - 23)
		
		if cityStaticData and self.m_fist and self.m_data.info.isBirth == false then
			local buildingConfig = HolyLandController:getInstance():getConfigModel():getBuildingConfigById(cityStaticData.b)
			if buildingConfig.dialog then
				local arr = string.split(buildingConfig.dialog,"|")
				local index = 1
				for key, v in pairs(arr) do
					local attribute = string.split(v,";")
					local type = tonumber(attribute[3])
					local desc = getLang(attribute[1])
					self.ui["m_attributeDes"..index]:setVisible(true)
					self.ui["m_attributeValue"..index]:setVisible(true)
					self.ui["m_attributeValue"..index]:setString("+"..attribute[2]..(type == 1 and "%" or ""))
					self.ui["m_attributeDes"..index]:setString(desc)
					index = index +1
				end
			
				self.ui.m_bottomNode:setPositionY(self.ui.m_bottomNode:getPositionY() - (index - 1 )* 36)
				if self.m_tableView then
					self.m_tableView:setViewSize(cc.size(self.ui.m_listNode:getContentSize().width, self.ui.m_listNode:getContentSize().height - index *26));
   					self.m_tableView:updateInset();
					self.m_tableView:setPositionY(index *26)
					--self.m_tableView:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width,self.ui.m_listNode:getContentSize().height - index *36))
				end
			end
			
		end

		if self.m_data.info.isBirth == true then
			self.ui.m_topNode:setVisible(false)
			self.ui.m_bottomNode:setPositionY(183)
		end
	end

	
 	local width = self.ui.m_power:getContentSize().width
    --self.ui.m_pPower:setPositionX(self.ui.m_power:getPositionX() - width - 25)

	local miny = self.m_tableView:minContainerOffset().y
    local pos = self.m_tableView:getContentOffset()

	self.m_tableView:reloadData()
	if  self.m_fist then
		self.m_fist = false
		self.rankBack = true
		return
	end
	local totalPage = tonumber(data.totalPage)
    self.rankBack = true
    if self.pageNum >= totalPage then
        self.pageNum = totalPage
    end

    local mincurry = self.m_tableView:minContainerOffset().y
	pos.y = pos.y - miny + mincurry
	self.m_tableView:setContentOffset(pos)
	
end

function HolyLandArmyDetail:onAgreeApplyCamp(params)
	local data = dictToLuaTable(params)
	for key, v in pairs(self.m_tableData) do
		if data.uid == v.uid then
			v.state = data.opt
			break
		end
	end
	
	--self.m_tableView:reloadData()
end

function HolyLandArmyDetail:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_pLayerColor37, x, y) then
        self.touchType = 1
        return true
    end
    return false
end

function HolyLandArmyDetail:onTouchMoved(x, y)

end

function HolyLandArmyDetail:onTouchEnded(x, y)
    if self.touchType == 1 and not touchInside(self.ui.m_pLayerColor37, x, y) then
       self:closeSelf()
    end
end

return HolyLandArmyDetail