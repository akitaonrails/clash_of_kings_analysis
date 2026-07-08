require("game.protector.ProtectorController")

ProtectorPlaceNoticeView = class("ProtectorPlaceNoticeView", function (  )
	return PopupBaseView:call("create")
end)
ProtectorPlaceNoticeCell = class("ProtectorPlaceNoticeCell", function (  )
	return cc.TableViewCell:create()
end)

local CONDITION_TYPE_GOODS = 1
local CONDITION_TYPE_RESOURCE = 2



function ProtectorPlaceNoticeView:ctor( defensorId, index, itemId )
 	self.m_id = defensorId
 	self.m_index = index
 	if nil == itemId or "" == itemId then
 		itemId = "0"
 	end
 	self.m_itemId = itemId
end 

function ProtectorPlaceNoticeView.create( defensorId, index, itemId )
	local ret = ProtectorPlaceNoticeView.new(defensorId, index, itemId)
	if ret:initView() == false then
		ret = nil
	end
	return ret
end

function ProtectorPlaceNoticeView:getProtectorInfo(  )
	return ProtectorController.getInstance():getProtectorInfoById(self.m_id)
end

function ProtectorPlaceNoticeView:initView(  )
	self:init(true, 0)
	self:setHDPanelFlag(true)

	local info = self:getProtectorInfo()
	if nil == info then
		return false
	end

	local toolInfo = ToolController:call("getToolInfoByIdForLua", self.m_itemId)
	if nil == toolInfo then
		return false
	end

	local winsize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(winsize)

	CCLoadSprite:call("doResourceByCommonIndex", 513, true)
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ActivityProtectorView.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        return false
    end

    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	self.m_mainNode:setScale(2)
    end

    self:addChild(node)

    self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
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

	self.m_title:setString(info:getName())
	self.m_desL1:setString(getLang("152236"))
	
	self.m_uptext = {}
	self.m_uptext[1] = self.m_uptext1
	self.m_uptext[2] = self.m_uptext2
	self.m_uptext[3] = self.m_uptext3
	self.m_uptext[4] = self.m_uptext4

	self.m_desLup = {}
	self.m_desLup[1] = self.m_desLup1
	self.m_desLup[2] = self.m_desLup2
	self.m_desLup[3] = self.m_desLup3
	self.m_desLup[4] = self.m_desLup4

	local cnt = info:getBuffCnt()
	cnt = math.min(4, cnt)
	for i=1,cnt do
		local binfo = info:getBuffInfoByIdx(i)
		self.m_uptext[i]:setString(binfo:getShowDialog())
		self.m_desLup[i]:setString(binfo:getEffValueStr())
	end

	self.m_labeltitle:setString(getLang("152240"))

	self.m_iconNode:removeAllChildren()
	local minfo = info:getMonsterInfo()
	if nil ~= minfo then
		local frame = minfo:call("getBustFrame")
		if nil ~= frame then
			local spr = cc.Sprite:createWithSpriteFrame(frame)
			CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 230, true)
			self.m_iconNode:addChild(spr)
		end
	end

	self.conditionData = {}

	local goodsConditions = info:getPlaceGoodsCondition()
	for k,v in pairs(goodsConditions) do
		local data = {}
		data.type = CONDITION_TYPE_GOODS
		data.id = k
		data.cnt = v
		self.conditionData[#self.conditionData + 1] = data
	end

	local resourceConditions = info:getPlaceResourceCondition()
	for k,v in pairs(resourceConditions) do
		local data = {}
		data.type = CONDITION_TYPE_RESOURCE
		data.resId = k
		data.cnt = v
		self.conditionData[#self.conditionData + 1] = data
	end

	local cost = info:getPlaceCostGoldCnt()
	-- 150347=放置
	if cost == 0 then
		CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("150347"))
		self.m_priceNode:setVisible(false)
	else
		self.m_confirmLabel:setString(getLang("150347"))
		self.m_priceBtn:setString(CC_CMDITOA(cost))
		self.m_priceNode:setVisible(true)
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
	self.m_tableView1:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - self.m_tableView1:getContentSize().height))

	return true
end


function ProtectorPlaceNoticeView:cellSizeForTable( view, idx )
	return 560, 65
end

function ProtectorPlaceNoticeView:tableCellAtIndex( view, idx )
	idx = idx+1
    if idx > #self.conditionData then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(self.conditionData[idx])
    else
        cell = ProtectorPlaceNoticeCell.new(self.conditionData[idx])
    end
    return cell
end

function ProtectorPlaceNoticeView:numberOfCellsInTableView( view )
	MyPrint("ProtectorPlaceNoticeView:numberOfCellsInTableView")
	local ret = #self.conditionData
	MyPrint("ret ", ret)
	return ret
end


function ProtectorPlaceNoticeView:onEnter(  )
	-- body
end

function ProtectorPlaceNoticeView:onExit(  )
	-- body
end

function ProtectorPlaceNoticeView:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_touchNode, x, y) == false then
		return true
	end

	return false
end

function ProtectorPlaceNoticeView:onTouchEnded( x, y )
	if isTouchInside(self.m_touchNode, x, y) == true then
		return
	end

	self:call("closeSelf")
end

function ProtectorPlaceNoticeView:onCloseBtnClick(  )
	self:call("closeSelf")
end

function ProtectorPlaceNoticeView:onClickBtn(  )
	MyPrint("ProtectorPlaceNoticeView:onClickBtn")

	MyPrint("#self.conditionData .. ", #self.conditionData)
	for i=1,#self.conditionData do
		local data = self.conditionData[i]
		MyPrint("data.type .. ", data.type)
		if data.type == CONDITION_TYPE_RESOURCE then
			local resCntNow = CCCommonUtilsForLua:call("getCurResourceByType", data.resId)
			if data.cnt > resCntNow then
				-- E100002=资源不足
				CCCommonUtilsForLua:call("flyText", getLang("E100002"))
				return
			end
		end
		if data.type == CONDITION_TYPE_GOODS then
			MyPrint("data.id .. ", data.id)
			local tinfo = ToolController:call("getToolInfoForLua", tonumber(data.id))
			MyPrint("tinfo .. ", tinfo)
			if nil == tinfo then
				return
			end
			local nowCnt = tinfo:call("getCNT")
			MyPrint("nowCnt .. ", nowCnt)
			MyPrint("data.cnt .. ", data.cnt)
			if data.cnt > nowCnt then
				-- 102198=道具不足
				CCCommonUtilsForLua:call("flyText", getLang("102198"))
				return
			end
		end
	end
	MyPrint("res item ok")
	local info = self:getProtectorInfo()
	local cost = info:getPlaceCostGoldCnt()
	local myGold = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")
	if cost > myGold then
		-- E100001=金币不足
		CCCommonUtilsForLua:call("flyText", getLang("E100001"))
		return
	end

	if 1 == LUA_DEBUG then
		package.loaded["game.command.WorldMonsterCreateCommand"] = nil
	end
	local CreateCmd = require("game.command.WorldMonsterCreateCommand")
	local cmd = CreateCmd.create(self.m_index, self.m_itemId)
	cmd:send()
	self:call("closeSelf")
end












function ProtectorPlaceNoticeCell:ctor( data )
	MyPrint("ProtectorPlaceNoticeCell:ctor", data)
	dump(data, "data")
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ActivityProtectorCell.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        return false
    end
    self:addChild(node)

    -- 138113=前往
    CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("138113"))

    self:setData(data)
end

function ProtectorPlaceNoticeCell:setData( data )
	MyPrint("ProtectorPlaceNoticeCell:setData")
	dump(data, "data")
	self.data = data

	self.m_iconNode:removeAllChildren()
	self.m_btn:setVisible(false)
	self.m_okS:setVisible(false)
	self.m_noS:setVisible(false)
	self.m_label:setString("")

	if data.type == CONDITION_TYPE_RESOURCE then
		local picName = CCCommonUtilsForLua:call("getResourceIconByType", data.resId)
		local spr = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_GOODS)
		CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 50, true)
		self.m_iconNode:addChild(spr)
		local resCntNow = CCCommonUtilsForLua:call("getCurResourceByType", data.resId)
		local titleName = CC_CMDITOA(resCntNow) .. "/" .. CC_CMDITOA(data.cnt)
		self.m_label:setString(titleName)
		if data.cnt > resCntNow then
			self.m_noS:setVisible(true)
			self.m_btn:setVisible(true)
		else
			self.m_okS:setVisible(true)
		end
	elseif data.type == CONDITION_TYPE_GOODS then
		local tinfo = ToolController:call("getToolInfoForLua", tonumber(data.id))
		if nil ~= tinfo then
			local picName = CCCommonUtilsForLua:call("getIcon", tostring(data.id))
			local spr = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_GOODS)
			CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 50, true)
			self.m_iconNode:addChild(spr)
			local nowCnt = tinfo:call("getCNT")
			local needCnt = data.cnt
			self.m_label:setString(tinfo:call("getName") .. " " .. CC_CMDITOA(nowCnt) .. "/" .. CC_CMDITOA(needCnt))
			if needCnt > nowCnt then
				self.m_noS:setVisible(true)
				self.m_btn:setVisible(true)
			else
				self.m_okS:setVisible(true)
			end
		end
	end
end

function ProtectorPlaceNoticeCell:onClickBtn(  )
	if self.data.type == CONDITION_TYPE_RESOURCE then
		local resourceType = self.data.resId
	    PopupViewController:call("removeLastPopupView")

    	local view = require("game.CommonPopup.UseResToolView"):create(resourceType)
		PopupViewController:addPopupInView(view)
	    
	elseif self.data.type == CONDITION_TYPE_GOODS then
		local goodsId = self.data.id
		goodsId = tonumber(goodsId)
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		local view = ItemGetMethodView:create(goodsId)
		PopupViewController:call("addPopupView", view)
	end
end


