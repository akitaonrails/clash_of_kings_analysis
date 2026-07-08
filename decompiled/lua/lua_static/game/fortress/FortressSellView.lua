local FortressSellView = class("FortressSellView", function (  )
	return PopupBaseView:call("create")
end)

local FortressSellCell = class("FortressSellCell", function (  )
	return cc.TableViewCell:create()
end)

local showTypes = {51, 52, 53}

function FortressSellView.create(  )
	local ret = FortressSellView.new()
	if ret:initSelf() ~= true then
		ret = nil
	end
	return ret
end

function FortressSellView:initSelf(  )
	MyPrint("FortressSellView:initSelf")

	self:init(true, 0)
	self:setHDPanelFlag(true)

	local obj = ActivityController:call("getActObj", "57155")
	if nil == obj then
		return false
	end

	if DynamicResourceController2:call("checkDynamicResource", "fortress_face") == false then
		-- E100091=领主大人，资源下载中，请稍后尝试操作。
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
		return false
	end
	CCLoadSprite:call("loadDynamicResourceByName", "fortress_face")
    CCLoadSprite:doResourceByCommonIndex(500, true)
    CCLoadSprite:doResourceByCommonIndex(4, true)
    CCLoadSprite:doResourceByCommonIndex(513, true)
	CCLoadSprite:call("doResourceByCommonIndex", 208, true)
    CCLoadSprite:doResourceByCommonIndex(8, true)

    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "FortressSellView"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

    self.data = {}
    self:refreshData()

    self:setContentSize(node:getContentSize())

    local winsize = cc.Director:getInstance():getIFWinSize()

    local dh = winsize.height - 852
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	dh = winsize.height - 2048
    	dh = dh / 2.4
    end

    self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY() - dh)
    self.m_listNode:setPositionY(self.m_listNode:getPositionY() - dh)
    self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width, self.m_listNode:getContentSize().height + dh))

    local height = 0
    local totalH = winsize.height
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	totalH = winsize.height / 2.4
    end
    while math.abs(height) < totalH do
    	local spr = CCLoadSprite:call("createSprite", "technology_09.png")
    	spr:setAnchorPoint(cc.p(0, 1))
    	spr:setPositionX(0)
    	spr:setPositionY(height)
    	self.m_bgNode:addChild(spr)
    	height = height - spr:getContentSize().height
    end

    self.m_tableView1 = cc.TableView:create(self.m_listNode:getContentSize())
	self.m_tableView1:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView1:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView1:setDelegate()
	self.m_tableView1:setAnchorPoint(cc.p(0, 0))
	self.m_listNode:addChild(self.m_tableView1)

	local function cellSizeForTable( view, idx )
		return self:cellSizeForTable(view, idx)
	end

	local function tableCellAtIndex( view, idx )
		return self:tableCellAtIndex(view, idx)
	end

	local function numberOfCellsInTableView( view )
		return self:numberOfCellsInTableView(view)
	end

	self.m_tableView1:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView1:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView1:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView1:reloadData()
	local size = self.m_tableView1:getContentSize()

	self.m_tableView1:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - self.m_tableView1:getContentSize().height))

	FortressController.getInstance():startGetPointData()

	self.m_sellNode = {}
	self.m_sellNode[1] = self.m_sellNode1
	self.m_sellNode[2] = self.m_sellNode2
	self.m_sellNode[3] = self.m_sellNode3

	self.m_costBtn = {}
	self.m_costBtn[1] = self.m_costBtn1
	self.m_costBtn[2] = self.m_costBtn2
	self.m_costBtn[3] = self.m_costBtn3

	self.m_sellTimeLabel = {}
	self.m_sellTimeLabel[1] = self.m_timeLabel1
	self.m_sellTimeLabel[2] = self.m_timeLabel2
	self.m_sellTimeLabel[3] = self.m_timeLabel3

	-- 170954=获胜奖励
	self.m_infoLabel:setString(getLang("170954"))
	-- 170957=最强王国热卖
	self.m_sellLabel:setString(getLang("170957"))

	local particle1 = ParticleController:call("createParticle", "Gift_1")
	local particle2 = ParticleController:call("createParticle", "Gift_2")
	self.m_topNode:addChild(particle1)
	self.m_topNode:addChild(particle2)
	particle2:setPosition(cc.p(0, -160))
	particle1:setPosition(cc.p(0, -160))

	-- 170900=在王国远征活动中，各王国互相征战，最具统治力的王国将获得终极奖励
    self.m_noticeLabel:setString(getLang("170900"))

    -- 
    local ttt = {}
    ttt[1] = self.m_bgSpr1
    ttt[2] = self.m_bgSpr2
    ttt[3] = self.m_bgSpr3

    local gear2 = CCCommonUtilsForLua:call("getPropById", "57155", "gear2")
    gear2 = string.split(gear2, ";")
    if #gear2 == 3 then
    	for i=1,3 do
    		local colorstr = CCCommonUtilsForLua:call("getToolBgByColor", tonumber(gear2[i]))
    		local frame = cc.SpriteFrameCache:getInstance():spriteFrameByName(colorstr)
    		if frame then
    			ttt[i]:setDisplayFrame(frame)
    		end
    	end
    end

	registerNodeEventHandler(self)

	local father = self.m_leftProSpr:getParent()
	local clipNode = CCClipNode:call("create", father:getContentSize().width, father:getContentSize().height)
	clipNode:setAnchorPoint(cc.p(0, 0))
	father:addChild((clipNode))
	self.m_leftProSpr:removeFromParent()
	clipNode:addChild(self.m_leftProSpr)
	self.m_leftClipNode = clipNode

	father = self.m_rightProSpr:getParent()
	clipNode = CCClipNode:call("create", father:getContentSize().width, father:getContentSize().height)
	clipNode:setAnchorPoint(cc.p(1, 0))
	clipNode:setPositionX(father:getContentSize().width)
	father:addChild((clipNode))
	self.m_rightProSpr:removeFromParent()
	clipNode:addChild(self.m_rightProSpr)
	self.m_rightClipNode = clipNode

	return true
end

function FortressSellView:refreshData(  )
	MyPrint("FortressSellView:refreshData")
	local gear1 = CCCommonUtilsForLua:call("getPropById", "57155", "gear1")
	MyPrint("gear1 ", gear1)
	gear1 = string.split(gear1, "|")
	for i=1,#gear1 do
		local v = gear1[i]
		v = string.split(v, ";")
		if #v == 3 then
			self.data[#self.data + 1] = v
		end
	end
	dump(self.data, self.data)
end

function FortressSellView:onEnter(  )
	self:refreshKingNode()
	self:onEnterFrame()

	-- 170947=最强王国
    self:call("setTitleName", getLang("170947"))

    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
        self:onEnterFrame()
    end, 1.0, false))

    local function onPointDataBack( ref )
		self:refreshKingNode()
		self:onEnterFrame()
	end
	local handler1 = self:registerHandler(onPointDataBack)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_fortress_point_data_back")

end

function FortressSellView:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.entry)
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_fortress_point_data_back")
	
end

function FortressSellView:refreshBottom(  )
	MyPrint("FortressSellView:refreshBottom")
	for i=1,3 do
		local list = LiBaoController.getInstance():getCurLiBaoMapInLua(showTypes[i])
		dump(list, "list")
		if #list > 0 then
			self.m_sellNode[i]:setVisible(true)
			local item = list[1]
			local curTime = GlobalData:call("getWorldTime")
		    local lastTime = 0
		    if item.time and item.time > 0 then
		        local gapTime = tonumber(item["end"] or 0) - curTime
		        local count = math.floor(gapTime/(item.time*3600))
		        lastTime = tonumber(item["end"] or 0) - sitem.time*3600*count - curTime
		    else
		        lastTime = tonumber(item["end"] or 0) - curTime
		    end
		    lastTime = math.max(0, lastTime)
		    self.m_sellTimeLabel[i]:setString(format_time(lastTime))

		    local str = PayController:call("getDollarText", item.dollar, item.product_id)
		    CCCommonUtilsForLua:call("setButtonTitle", self.m_costBtn[i], str)
		else
			self.m_sellNode[i]:setVisible(false)
		end
	end
end

function FortressSellView:onEnterFrame(  )
	local obj = ActivityController:call("getActObj", "57155")
	if nil == obj then
		return
	end

	local now = GlobalData:call("getWorldTime")
	local target = obj:getProperty("endTime")
	local left = target - now
	left = math.max(0, left)
	-- 150284=距离活动结束时间：{0}
	self.m_ttLabel:setString(getLang("150284", ""))
	self.m_timeLabel:setString(getLang("170948", format_time(left)))

	self:refreshBottom()
end

function FortressSellView:refreshKingNode(  )
	local countryData = FortressController.getInstance().countryData
	if nil == countryData or #countryData ~= 2 then
		return
	end
	-- dump(countryData, "countryData")

	-- 添加远征连胜星级
	if CCCommonUtilsForLua:call("isFunOpenByKey", "country_star") then
		local param1 = {num = tonumber(countryData[1].countryStar) or 0,scale = 0.45,parent = self.m_leftCountryStarNode}
		local param2 = {num = tonumber(countryData[2].countryStar) or 0,scale = 0.45,parent = self.m_rightCountryStarNode}
		local starLeft = Drequire("game.fortress.ExpeditionStarNode"):create(param1)
		local starRight = Drequire("game.fortress.ExpeditionStarNode"):create(param2)
	end
	
	self.m_leftBannerNode:removeAllChildren()
	self.m_rightBannerNode:removeAllChildren()
	self.m_leftCountryLabel:setString(tostring(tostring(countryData[1].name or "")))
	self.m_rightCountryLabel:setString(tostring(countryData[2].name or ""))
	self.m_leftNumLabel:setString(CC_ITOA_K(tonumber(countryData[1].score) or 0))
	self.m_rightNumLabel:setString(CC_ITOA_K(tonumber(countryData[2].score) or 0))

	local banner = countryData[1].banner
	if banner == nil or banner == "" then
		banner = "UN"
	end
	banner = banner .. ".png"
	local spr = CCLoadSprite:call("createSprite", banner)
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 94, true)
	self.m_leftBannerNode:addChild(spr)


	local banner = countryData[2].banner
	if banner == nil or banner == "" then
		banner = "UN"
	end
	banner = banner .. ".png"
	local spr = CCLoadSprite:call("createSprite", banner)
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 94, true)
	self.m_rightBannerNode:addChild(spr)

	local max = 1000000000
	local leftnum = tonumber(countryData[1].score) or 0
	local pro = leftnum / max
	pro = math.max(0, pro)
	pro = math.min(1, pro)
	self.m_leftClipNode:setContentSize(cc.size(self.m_leftProSpr:getContentSize().width * self.m_leftProSpr:getScaleX() * pro, self.m_leftClipNode:getContentSize().height))
	self.m_leftProNumLabel:setString(CC_CMDITOA(leftnum))

	rightnum = tonumber(countryData[2].score) or 0
	pro = rightnum / max
	pro = math.max(0, pro)
	pro = math.min(1, pro)
	self.m_rightClipNode:setContentSize(cc.size(self.m_rightProSpr:getContentSize().width * self.m_rightProSpr:getScaleX() * pro, self.m_rightClipNode:getContentSize().height))
	self.m_rightProNumLabel:setString(CC_CMDITOA(rightnum))
	self.m_rightProSpr:setPositionX(self.m_rightClipNode:getContentSize().width)
end

function FortressSellView:cellSizeForTable( view, idx )
	return 640, 105
end

function FortressSellView:tableCellAtIndex( view, idx )
	MyPrint("FortressSellView:tableCellAtIndex ", idx)
	idx = idx+1
    if idx > self:numberOfCellsInTableView(view) then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(self.data[idx])
    else
        cell = FortressSellCell.new(self.data[idx])
    end
    return cell
end

function FortressSellView:numberOfCellsInTableView( view )
	MyPrint("FortressSellView:numberOfCellsInTableView", #self.data)
	return #self.data
end


function FortressSellCell:ctor(data)
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "FortressShowCell"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

    self:setData(data)
end

function FortressSellCell:setData( data )
	self.m_iconNode:removeAllChildren()

	local spr = CCLoadSprite:call("createSprite", data[1] .. ".png")
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 100)
	self.m_iconNode:addChild(spr)

	self.m_nameLabel:setString(getLang(data[2]))
	self.m_desLabel:setString(getLang(data[3]))
end

function FortressSellView:onClickCostBtn1(  )
	self:onClickBuyBtn(1)
end

function FortressSellView:onClickCostBtn2(  )
	self:onClickBuyBtn(2)
end

function FortressSellView:onClickCostBtn3(  )
	self:onClickBuyBtn(3)
end

function FortressSellView:onClickBuyBtn( idx )
	local list = LiBaoController.getInstance():getCurLiBaoMapInLua(showTypes[idx])
	if #list > 0 then
		local item = list[1]
		local view = myRequire("game.LiBao.LibaoCommonPopupView"):create({item})
		PopupViewController:call("addPopupView", view)
	end
end

return FortressSellView
