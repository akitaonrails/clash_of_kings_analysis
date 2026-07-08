FortressHistoryView = class("FortressHistoryView", function (  )
	return PopupBaseView:call("create")
end)
FortressHistoryCell = class("FortressHistoryCell", function (  )
	return cc.TableViewCell:create() 
end)

function FortressHistoryView:ctor(  )
	-- body
end

function FortressHistoryView.create(  )
	local ret = FortressHistoryView.new()
	if ret:initSelf() ~= true then
		ret = nil
	end
	return ret
end

function FortressHistoryView:initSelf(  )
	
	self:init(true, 0)
	self:setHDPanelFlag(true)

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "FortressHistoryView"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
    	MyPrint("node == nil !!!!!")
        return false
    end
    self.data = {}
    self:addChild(node)
    self:setContentSize(node:getContentSize())

	FortressController.getInstance():startGetHistoryData()


    local winsize = cc.Director:getInstance():getIFWinSize()
    local dh = winsize.height - 852
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	dh = winsize.height - 2048
    	dh = dh / 2.4
    end
    self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY() - dh)
    self.m_listNode:setPositionY(self.m_listNode:getPositionY() - dh)
    self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width, self.m_listNode:getContentSize().height + dh))

    local totalH = winsize.height
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	totalH = winsize.height / 2.4
    end
    local height = 0
    while math.abs(height) < totalH do
    	local spr = CCLoadSprite:call("createSprite", "technology_09.png")
    	spr:setAnchorPoint(cc.p(0, 1))
    	spr:setPositionX(0)
    	spr:setPositionY(height)
    	self.m_bgNode:addChild(spr)
    	height = height - spr:getContentSize().height
    end

    self:refreshData()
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
	self:refreshView()

	registerNodeEventHandler(self)

	-- 150315=历史排行榜（最多显示10名）
	self.m_info2Label:setString(getLang("150315"))

	return true
end

function FortressHistoryView:refreshData(  )
	self.data = {}
	local historyData = FortressController.getInstance().historyData
	for i=1,#historyData do
		local v = historyData[i]
		self.data[#self.data + 1] = {t = 1, time = tonumber(v.begintime), stage = tonumber(v.stage)}
		-- 150468=顶尖王国
		self.data[#self.data + 1] = {t = 2, dialog = "150468"}
		for j=1,#v.kingdomlist do
			self.data[#self.data + 1] = {t = 3, data = v.kingdomlist[j], stage = tonumber(v.stage)}
		end
		-- 170972=顶尖领主
		self.data[#self.data + 1] = {t = 2, dialog = "170972"}
		for j=1,#v.userlist do
			self.data[#self.data + 1] = {t = 4, data = v.userlist[j], stage = tonumber(v.stage)}
		end
	end
end

function FortressHistoryView:refreshView(  )
	self.m_tableView1:reloadData()
	local size = self.m_tableView1:getContentSize()
	self.m_tableView1:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - self.m_tableView1:getContentSize().height))
end

function FortressHistoryView:onEnter(  )
	self:call("setTitleName", getLang("150314"))
	local function onGetHistoryData( ref )
		self:refreshData()
		self:refreshView()
	end
	local handler1 = self:registerHandler(onGetHistoryData)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_endGetHistoryData")

end

function FortressHistoryView:onExit(  )
	-- body
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_endGetHistoryData")

end

function FortressHistoryView:cellSizeForTable( view, idx )
	idx = idx + 1
	if idx > self:numberOfCellsInTableView(view) then
		return 0, 0
	end

	local data = self.data[idx]
	if data.t == 1 then
		return 620, 45
	else
		return 620, 60
	end
end

function FortressHistoryView:tableCellAtIndex( view, idx )
	MyPrint("FortressSellView:tableCellAtIndex ", idx)
	idx = idx+1
    if idx > self:numberOfCellsInTableView(view) then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(self.data[idx])
    else
        cell = FortressHistoryCell.new(self.data[idx])
    end
    cell.boundNode = self.m_listNode
    return cell
end

function FortressHistoryView:numberOfCellsInTableView( view )
	return #self.data
end




function FortressHistoryCell:ctor( data )
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "FortressHistoryCell"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

    self.startTouchPt = cc.p(0, 0)
	self.touchLayer = cc.Layer:create()
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
    self:addChild(self.touchLayer)

	registerNodeEventHandler(self)

	self.rwdId = ""
	self.isInRequesting = false

    self:setData(data)
end
-- newexpidition.rankinfo
--   ranklist{stage,begintime,kingdomlist,userlist}
--     kingdomlist{serverId,name,banner,win}
--     userlist{uid,name,pic,picVer,abbr,serverId,ranking}

-- win 1=赢，0=输
function FortressHistoryCell:setData( data )
	self.data = data
	self.m_titleNode:setVisible(false)
	self.m_rankNode:setVisible(false)
	self.m_topNode:setVisible(false)
	self.m_iconNode:removeAllChildren()
	self.m_bgRed:setVisible(false)
	self.m_bgGreen:setVisible(false)
	self.rwdId = ""


	if data.t == 1 then
		self.m_titleNode:setVisible(true)
		-- 150318=历史排行榜时段：{0}
		local time = data.time
		time = math.floor(time / 1000)
		-- 170973=排名时间：{0}
		self.m_titleLabel:setString(getLang("170973", CCCommonUtilsForLua:call("timeStampToUTCDate", time)))
	elseif data.t == 2 then
		self.m_topNode:setVisible(true)
		self.m_topLabel:setString(getLang(data.dialog))
	elseif data.t == 3 then
		self.m_rankNode:setVisible(true)
		self.m_bgRed:setVisible(true)
		if tonumber(data.data.win) == 1 then
			self.m_rankLabel:setString("1")
		else
			self.m_rankLabel:setString("2")
		end
		local banner = data.data.banner
		if banner == nil or banner == "" then
			banner = "UN"
		end
		banner = banner .. ".png"
		local spr = CCLoadSprite:call("createSprite", banner)
		CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 60, true)
		self.m_iconNode:addChild(spr)
		self.m_playerLabel:setString(data.data.name)
		self.m_serverLabel:setString("#" .. tostring(data.data.serverId))
	elseif data.t == 4 then
		self.m_rankNode:setVisible(true)
		self.m_rankLabel:setString(tostring(data.data.ranking))
		local rank = tonumber(data.data.ranking)
		if rank <= 3 then
			self.m_bgRed:setVisible(true)
		else
			self.m_bgGreen:setVisible(true)
		end
		self.m_serverLabel:setString("#" .. tostring(data.data.serverId))
		local str = ""
		if data.data.abbr and data.data.abbr ~= "" then
			str = str ..   "(" .. data.data.abbr .. ")"
		end
		str = str .. data.data.name
		self.m_playerLabel:setString(str)
		local pic = "g044"
		if data.data.pic then
			pic = data.data.pic
		end
		local spr = CCLoadSprite:call("createSprite", pic .. ".png", CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
		CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 45, true)
		self.m_iconNode:addChild(spr)

		local picVer = -1
		if data.data.picVer then
			picVer = tonumber(data.data.picVer)
		end
		if (CCCommonUtilsForLua:call("isUseCustomPic", picVer)) then
			local m_headImgNode = HFHeadImgNode:call("create")
			local uid = data.data.uid
			local picUrl = CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer)
			m_headImgNode:call("initHeadImgUrl2", self.m_iconNode, picUrl, 1.0, 45, true)
		end
	end
end

function FortressHistoryCell:onTouchBegan( x, y )
	MyPrint("FortressHistoryCell:onTouchBegan")
	self.startTouchPt = cc.p(x, y)
	if self.data.t ~= 4 then
		return false
	end
	if isTouchInside(self.m_rankNode, x, y) and isTouchInside(self.boundNode, x, y) then
		MyPrint("hahahah")
		return true
	end
	return false
end

function FortressHistoryCell:onTouchEnded( x, y )
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end
	if self.data.t ~= 4 then
		return
	end
	local rank = tonumber(self.data.data.ranking)
	local stage = tonumber(self.data.stage)
	local rwdId = FortressController.getInstance():getRwdIdByRankAndStage(rank, stage)
	MyPrint("rwdId >>> ", rwdId)
	if nil == rwdId or "" == rwdId then
		return
	end
	self.rwdId = rwdId
	local rwdData = GlobalData:call("getCachedRewardData", rwdId)
	if nil == rwdData then
		self.isInRequesting = true
		GlobalData:call("requestRewardData", rwdId)
	else
		rwdData = arrayToLuaTable(rwdData)
		-- 140041=排名奖励
		myRequire("game.CommonPopup.RewardShowView")
		local view = RewardShowView.create(rwdData, getLang("140041"))
		PopupViewController:call("addPopupView", view)
	end

end

function FortressHistoryCell:onEnter(  )
	local function onGetRwdDataBack( ref )
		if self.isInRequesting ~= true then
			return
		end
		local rwdId = ref:getCString()
		if self.rwdId ~= rwdId then
			return
		end
		self.isInRequesting = false
		local rwdData = GlobalData:call("getCachedRewardData", rwdId)
		rwdData = arrayToLuaTable(rwdData)
		-- 140041=排名奖励
		myRequire("game.CommonPopup.RewardShowView")
		local view = RewardShowView.create(rwdData, getLang("140041"))
		PopupViewController:call("addPopupView", view)
	end
	local handler1 = self:registerHandler(onGetRwdDataBack)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "MSG_GET_REWARD_DETAIL_BACK")

end

function FortressHistoryCell:onExit(  )
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "MSG_GET_REWARD_DETAIL_BACK")
	
end

