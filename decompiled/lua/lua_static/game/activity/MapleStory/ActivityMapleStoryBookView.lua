local ActivityMapleStoryConfig = require("game.activity.MapleStory.ActivityMapleStoryConfig").getInstance()
local ActivityMapleStoryBookView = class("ActivityMapleStoryBookView",
	function()
		return PopupBaseView:create()
	end
)

ActivityMapleStoryBookView.__index = ActivityMapleStoryBookView

function ActivityMapleStoryBookView:create(mapId)
	local view = ActivityMapleStoryBookView.new()
	Drequire("game.activity.MapleStory.ActivityMapleStoryBookView_ui"):create(view, 1)
	self.actCtl = require("game.activity.MapleStory.ActivityMapleStoryCtl").getInstance()
	self.mapId = mapId
	if view:initView() then
		return view
	else
		return nil
	end
end

function ActivityMapleStoryBookView:ctor()
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_face")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_banner_face")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_bg_face")
	CCLoadSprite:call("loadDynamicResourceByName", "Common_3")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_03")
	CCLoadSprite:call("loadDynamicResourceByName", "Common_666")
end

function ActivityMapleStoryBookView:onEnter()
	registerScriptObserver(self, self.refreshView, "MsgActivityMapleStoryGetBookData")
	registerScriptObserver(self, self.activateBookSucc, "MsgActivityMapleStoryActivateBook")
	registerScriptObserver(self, self.getRewardSucc, "MsgActivityMapleStoryGetBookReward")
end

function ActivityMapleStoryBookView:onExit()
	unregisterScriptObserver(self, "MsgActivityMapleStoryGetBookData")
	unregisterScriptObserver(self, "MsgActivityMapleStoryActivateBook")
	unregisterScriptObserver(self, "MsgActivityMapleStoryGetBookReward")
end

function ActivityMapleStoryBookView:initView()
	self.ui.m_lblTitle:setString(getLang("52792721"))

	self:keypressMapNode(self.mapId)

	return true
end

function ActivityMapleStoryBookView:keypressMapNode(mapId)
	self.treasureList = {}
	self.ui.m_nodeReward:removeAllChildren()
	self.ui.m_lblNum:setString("0/0")
	self.arrBooksData = {}
	local mapCfg = ActivityMapleStoryConfig:getMapConfig("")
	for k, v in pairs(mapCfg) do
		if k == mapId then
			v["select"] = true
			self.selectData = v
		else
			v["select"] = false
		end
		table.insert(self.arrBooksData, v)
	end

	table.sort(self.arrBooksData, function (a, b)
		return tonumber(a.id) < tonumber(b.id)
	end)

	self.booksCfg = ActivityMapleStoryConfig:getBooksConfig(self.selectData.illustrated)
	CCLoadSprite:call("loadDynamicResourceByName", string.format("ActivityMapleStory_card_%s_face", self.selectData.banner))
	CCLoadSprite:call("loadDynamicResourceByName", string.format("ActivityMapleStory_card_%s_icon_face", self.selectData.banner))
	if self.selectData.banner ~= "" then
		--banner
		local bannerPic = string.format("banner_ms_jingtong_%s.png", self.selectData.banner)
		self.ui.m_sprBanner:setSpriteFrame(CCLoadSprite:call("loadResource", bannerPic))
	end
	self.ui.m_lblName:setString(getLang(self.selectData.area_name))

	--创建底板
	self:createBoard()

	--生成选择map列表
	self:createTableView()

	--初始化宝藏配置数据图腾
	self:initTreasureCfgData()

	--请求本页数据
	self.actCtl:sendCmdGetBookViewData(mapId)
end

function ActivityMapleStoryBookView:getBoardRowNum()
	local row = 0
	if self.selectData ~= nil then
		row = tonumber(self.booksCfg.high)
	end
	return row
end

--创建图腾
function ActivityMapleStoryBookView:initTreasureCfgData()
	self.arrTreasureData = {}
	self.treasureNum = 0
	self.arrReward = {}
	if self.selectData ~= nil then
		--图腾配置
		local arrTreasure = string.split(self.booksCfg.collection_id, ";")
		for i = 1, #arrTreasure do
			--宝藏图标名字的配置
			local data = ActivityMapleStoryConfig:getTreasureConfig(arrTreasure[i])
			data["configId"] = arrTreasure[i]
			data["mapId"] = self.selectData.id
			--坐标&宽度配置
			local posXYCfg = ActivityMapleStoryConfig:getTreasurePosWHConfig(arrTreasure[i])
			if next(posXYCfg) then
				local pos = string.split(posXYCfg.illustrated_position,";")
				data["x"] = pos[1] or 0
				data["y"] = pos[2] or 0
				local size = string.split(posXYCfg.LW,";")
				data["w"] = size[1] or 1
				data["h"] = size[2] or 1
				data["flag"] = ActivityMapleStoryBookStatus.BOOK_STATUS_NOT_OWN
				data["show_type"] = ActivityMapleStoryTreasureType.TREASURE_BOOK
				self.arrTreasureData[data.configId] = data
				self.treasureNum = self.treasureNum + 1
			end
		end
		
		--奖励配置
		self.maxPro = 0
		local beforeNum = "0"
		local arrRewardCfg = string.split(self.booksCfg.reward_condition_id, "|")
		for i= 1, #arrRewardCfg do
			local dataCfg = string.split(arrRewardCfg[i], ";")
			local data = {}
			data["target"] = dataCfg[1]
			data["reward"] = dataCfg[2]
			if tonumber(dataCfg[1]) > self.maxPro then
				self.maxPro = tonumber(dataCfg[1])
			end
			data["bottom"] = beforeNum
			data["state"] = "0" --是否已经领取设为未领取
			data["getRewardFunc"] = function()
                self:getReward(data)
            end
			table.insert(self.arrReward, data)
			beforeNum = dataCfg[1]
		end
	
	end
end

function ActivityMapleStoryBookView:getReward(data)
	if next(data) then
		self.actCtl:sendCmdGetBookRewardData(self.selectData.id, tonumber(data.target), data.reward)
	end
end

--创建底板
function ActivityMapleStoryBookView:createBoard()
	local col = 5
	local row = self:getBoardRowNum()
	self.ui.m_nodeList:removeAllChildren()
	local layerSC = cc.Layer:create()
	local layerBoard = cc.Layer:create()
	layerBoard:setAnchorPoint(cc.p(0, 0))
	layerBoard:ignoreAnchorPointForPosition(false)
	layerBoard:setContentSize(cc.size(ActivityMapleStoryBoardUnitSize.WIDTH*col, ActivityMapleStoryBoardUnitSize.WIDTH*row))
	layerSC:addChild(layerBoard)

	self.layerTreasure = cc.Layer:create()
	self.layerTreasure:setContentSize(layerBoard:getContentSize())
	self.layerTreasure:setAnchorPoint(cc.p(0, 0))
	self.layerTreasure:ignoreAnchorPointForPosition(false)
	layerSC:addChild(self.layerTreasure)

	for i = 1, row do
		for j = 1, col do
			local iconSpr = CCLoadSprite:createSprite("icon_ms_box.png")
			if iconSpr then
				iconSpr:setAnchorPoint(0, 0)
				iconSpr:setPosition(cc.p(ActivityMapleStoryBoardUnitSize.WIDTH*(j-1), ActivityMapleStoryBoardUnitSize.HEIGTH*(i-1)))
				layerBoard:addChild(iconSpr)
			end
		end
	end

	local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_nodeList:getContentSize())
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setTouchEnabled(true)
	scrollView:addChild(layerSC)
	scrollView:setContentSize(layerBoard:getContentSize())
	scrollView:setContentOffset(cc.p(0, self.ui.m_nodeList:getContentSize().height - row*ActivityMapleStoryBoardUnitSize.HEIGTH))
    self.ui.m_nodeList:addChild(scrollView)
    self.m_actScrollView = scrollView
end

function ActivityMapleStoryBookView:getRewardSucc(params)
	self.actCtl:sendCmdGetBookViewData(self.mapId)
	--self:refreshView(params)
end

function ActivityMapleStoryBookView:activateBookSucc(params)
	LuaController:flyHint("", "", getLang("52792738"))
	self:refreshView(params)
end

function ActivityMapleStoryBookView:refreshView(params)
	if params == nil then
		return
	end
	
	local actNum = 0
	local tbl = dictToLuaTable(params)
	
	--map数据不是当前展示的界面
	if self.selectData.id ~= tbl.infoDic["mapId"] then
		return
	end

	local arrOwnTreasure = tbl.illArr or {}
	for i = 1, #arrOwnTreasure do
		--将服务器发的宝藏状态更新
		if arrOwnTreasure[i].flag == "0" then
			self.arrTreasureData[arrOwnTreasure[i].configId]["flag"] =  ActivityMapleStoryBookStatus.BOOK_STATUS_NOT_ACTIVATE
		elseif arrOwnTreasure[i].flag == "1" then
			self.arrTreasureData[arrOwnTreasure[i].configId]["flag"] =  ActivityMapleStoryBookStatus.BOOK_STATUS_ACTIVATED
			actNum = actNum + 1
		end
	end
    
	--更新服务器奖励信息
	local arrFinishedRwd = tbl.illReward or {}
	
	local rewardArr = {}
	for i = 1, #self.arrReward do
		self.arrReward[i]["curPro"] = tostring(actNum)
		self.arrReward[i]["maxPro"] = tostring(self.maxPro)
		if tonumber(self.arrReward[i].target) <= actNum then
			self.arrReward[i]["state"] = "2" --可以领取
			for j = 1, #arrFinishedRwd do
				if self.arrReward[i].target == arrFinishedRwd[j] then
					self.arrReward[i]["state"] = "1" --已领取
					break
				end
			end
		end
     
		local rewards = GlobalData:call("getCachedRewardData", self.arrReward[i].reward )
		if not rewards then
		   table.insert(rewardArr,self.arrReward[i].reward)
		end

		---self.arrReward[i].reward 
	end
	
	if #rewardArr > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
    end


	self:createTreasure()
	
	self.ui.m_lblNum:setString(string.format("%d/%d", actNum, self.treasureNum))

	--奖励
	self.ui.m_nodeReward:removeAllChildren()
    if self.arrReward and #self.arrReward > 0 then
        local view = Drequire("game.CommonPopup.CommonProgressView").create(self.arrReward, 600)
        if view then
            self.ui.m_nodeReward:addChild(view)
        end
		view:scrollToFirstCanRewardNode()
    end
	
end

function ActivityMapleStoryBookView:createTreasure()
	for k, v in pairs(self.arrTreasureData) do
		local data = v
		data["parent"] = self.ui.m_nodeList
		if self.treasureList[data.configId] == nil then
			local node = Drequire("game.activity.MapleStory.ActivityMapleStoryTreasureNode"):create(data, ActivityMapleStoryTreasureType.TREASURE_BOOK)
			node:setPosition(cc.p(ActivityMapleStoryBoardUnitSize.WIDTH*tonumber(data.x), ActivityMapleStoryBoardUnitSize.HEIGTH*tonumber(data.y)))
			self.layerTreasure:addChild(node)
			self.treasureList[data.configId] = node
		else
			self.treasureList[data.configId]:refreshView(data, ActivityMapleStoryTreasureType.TREASURE_BOOK)
		end
	end
end

function ActivityMapleStoryBookView:createTableView()
	if self.m_tableView == nil then
		self.m_tableView = cc.TableView:create(self.ui.m_nodeListAtt:getContentSize())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)                                                                                                                                                                                                                                                                                                                                                                                        
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.m_tableView:registerScriptHandler(function(tab, cell) self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
		self.ui.m_nodeListAtt:addChild(self.m_tableView)
		self.m_tableView:reloadData()
	else
		local pt = self.m_tableView:getContentOffset()
		self.m_tableView:reloadData()
		self.m_tableView:setContentOffset(pt)
	end
end

function ActivityMapleStoryBookView:scrollViewDidScroll(tabView)
	
end

function ActivityMapleStoryBookView:cellSizeForTable(tabView, idx)
    return 140, 170
end

function ActivityMapleStoryBookView:tableCellAtIndex(tabView, idx)
    if idx >= #self.arrBooksData then return end
    
    local cell = tabView:dequeueCell()
    if not cell then
        cell = Drequire("game.activity.MapleStory.ActivityMapleStoryBookCell"):create()
    end
    cell:refreshCell(self.arrBooksData[idx + 1])
    return cell
end

function ActivityMapleStoryBookView:tableCellTouched(tab, cell)
	if cell then
		local cellData = cell:getData()
		if cellData.unlock == "1" then
			if self.mapId ~= cellData.id then
				self.mapId = cellData.id
				self:keypressMapNode(self.mapId)
			end
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("52792735"))
		end
	end
end

function ActivityMapleStoryBookView:numberOfCellsInTableView(tabView)
    return #self.arrBooksData
end

return ActivityMapleStoryBookView