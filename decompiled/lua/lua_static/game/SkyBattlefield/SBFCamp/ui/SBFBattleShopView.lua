local knightIds = {}
local classOpenVec = {}
local KNIGHT_LIST_VIEW_UP = "knight.list.view.up"

local SBFBattleShopView = class("SBFBattleShopView",
	function()
		return PopupBaseView:create() 
	end
)
SBFBattleShopView.__index = SBFBattleShopView

Drequire("game.CommonPopup.Knight.KnightController")

local SBFBattleShopCell = class("SBFBattleShopCell",
	function()
		return cc.Layer:create() 
	end
)
SBFBattleShopCell.__index = SBFBattleShopCell

------------------------- SBFLeaderCell ----------------------
local SBFLeaderCell = class("SBFLeaderCell", function()
    return cc.Layer:create()
end)

local knightView
local showDescFunc

function SBFBattleShopView:create(tbl)
	knightView = SBFBattleShopView.new()
	if knightView:initView(tbl) then return knightView end
end

function SBFBattleShopView:initView(tbl)
	if (self:init(true, 0)) then
		self:setIsHDPanel(true)
		local ccbUri = "SBFBattleShopView.ccbi"
		local proxy = cc.CCBProxy:create()
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent(event)
			Dprint("@@ SBFBattleShopView", event)
			if event == "enter" then
				self:onEnter()
			elseif event == "exit" then
				self:onExit()
			elseif event == "cleanup" then
				self:onCleanup()
 			end
		end
		node:registerScriptHandler(onNodeEvent)
		self:addChild(node)

		local nodeSize = node:getContentSize()
		self:setContentSize(nodeSize)
		
		local touchLayer = cc.Layer:create()
		self:addChild(touchLayer)
		local function touchHandle( eventType, x, y )
			print("touchHandle", eventType, x, y)
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
			
			else
				self:onTouchEnded(x, y)
			end
		end
		touchLayer:registerScriptTouchHandler(touchHandle)
		touchLayer:setTouchEnabled(true)
		touchLayer:setSwallowsTouches(false)

        
		
		self.m_tbl = tbl
		self.m_data = tbl.goodsArray
		self:initTableView()
		self.m_countLab:setString("金币数量")
		self.m_timeLbl:setString(getLang("52661112"))
		self:refreshView()
		return true
	end

	return false
end
-- 请求数据
function SBFBattleShopView:reqData(tag)
	local mall_id = "141"
	-- utils.requestServer( 'mall.data', {{"mallId", CCString:create(mall_id)}}, nil, function ( tbl )
    --     self.m_data = tbl.goodsArray
   
	-- 	self.m_tbl = tbl
	-- 	CCSafeNotificationCenter:postNotification("GET_DATA")
    -- end)
	
end
-- 刷新界面
function SBFBattleShopView:refreshView()
	local tbl = self.m_tbl 
	self.m_time = tbl.endTime/1000
	self.hasInit = true
	self:update()
	self.m_tableView:reloadData()
	
	if #self.m_data > 0 then
		self:refreshGold(nil)
	end
end
-- 
function SBFBattleShopView:shoView()
	self.m_data = SBFCampCtrl.getInstance():getStageByType(self.m_type,self.m_turn)
	local count = self.m_infoList:getContentSize().height / 165
	self.max_turn = math.ceil(#self.m_data / (count * 2))
	self.m_tableView:reloadData()
end
function SBFBattleShopView:getCurrenceId(  )
    return self.m_data and self.m_data[1] and self.m_data[1].currId or "36002124"
end

function SBFBattleShopView:getCurrenceCount(  )
    local itemId = self:getCurrenceId()
    local _,info = utils.getItemNameByItemId(itemId)
    --return info and info:call("getCNT") or 0
	local gold = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")
	return gold
end


function SBFBattleShopView:onEnter()
	self:reqData()
	self:setTitleName(getLang("9440073"))
	self.m_titleTxt:setString(getLang("9440073"))
	UIComponent:call("showPopupView", 1)
	Dprint("@@ SBFBattleShopView:onEnter")
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	registerScriptObserver(self, self.refreshGold, "BUY_BACK")
	registerScriptObserver(self, self.refreshView, "GET_DATA")
	registerScriptObserver(self, self.refreshView, "buy_call_back")
end

function SBFBattleShopView:onExit()
	Dprint("@@ SBFBattleShopView:onExit")
	if (self.m_waitInterface) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
	unregisterScriptObserver(self, "BUY_BACK")
	unregisterScriptObserver(self, "GET_DATA")
	unregisterScriptObserver(self, "buy_call_back")
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function SBFBattleShopView:refreshGold(ref)
	local currComp = utils.getExtendClass("currencyComponent"):create(nil,self.m_data[1].currType,self.m_data[1].currId)
	local icon = currComp:getIcon()
	self.m_currIcon:setSpriteFrame(utils.getSafeSpriteFrame(icon))
	self.m_countLab:setString("x"..currComp:getNum())
	
end
-- 更新时间
function SBFBattleShopView:update()
    if not self.hasInit then
        return
    end
    local curTime = getTimeStamp()   
    if curTime >= self.m_time then
        -- 本轮结束
        self.hasInit = false
        return
    elseif curTime < self.m_time then
        -- 剩余时间
		local dilog = tonumber(SBFCampCtrl.getInstance().m_loop) >= tonumber(SBFCampCtrl.getInstance().m_maxLoop) and "52661413" or "52661112"
        self.m_timeLbl:setString(getLang(dilog)..format_time(self.m_time - curTime))
    end
end

function SBFBattleShopView:onCleanup()
	--self = nil
end

function SBFBattleShopView:onHelpClick(pSender, event)
	--FaqHelper:call("showSingleFAQ", "45337")
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrate"):create(getLang("52661410"),{textColor=cc.c3b(184,172,132),ccb="SBFSkyBattleStageIllustrateNew.ccb"})
    PopupViewController:addPopupView(view)
end

function SBFBattleShopView:onTouchBegan(x, y)
    self.m_offset = self.m_tableView:getContentOffset()
    self.touchPoint = ccp(x, y)
    self.horizontal = false
    self.vertical = false
    return true
end

function SBFBattleShopView:onTouchMoved(x, y)
    local distance = ccpDistance(self.touchPoint, ccp(x,y))
    if distance > 10 then
        if self.horizontal == false and self.vertical == false then
            if math.abs(x - self.touchPoint.x) > math.abs(y - self.touchPoint.y) then
                self.horizontal = true
                self.vertical = false
            else
                self.horizontal = false
                self.vertical = true
            end
        end
    end
end

function SBFBattleShopView:onTouchEnded(x, y)
    if self.horizontal then
        if x - self.touchPoint.x < 0 and self.m_turn < self.max_turn then       
            self.m_turn = self.m_turn + 1
        elseif  x - self.touchPoint.x > 0 and self.m_type > 1 then  
            self.m_turn = self.m_turn - 1   
        end
        self:showView()
    end
end

function SBFBattleShopView:initTableView()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end
	
    self.m_infoList:setContentSize(cc.size(self.m_infoList:getContentSize().width,self.m_infoList:getPositionY()))
    local size =self.m_infoList:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	--self.m_tableView.m_tableView:setBounceable(true)
   -- self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	--self.m_tableView:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.m_infoList:addChild(self.m_tableView)
    self.m_cellTbl = {}
end

function SBFBattleShopView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.m_data then return end
    local  cell = SBFBattleShopCell:create(self.m_data[luaIdx],luaIdx,self.m_infoList) 
    if cell then
        cell:refreshCell(self.m_data[luaIdx],luaIdx)
        self.m_cellTbl[idx] = cell
    end
	return cell
end

function SBFBattleShopView:numberOfCellsInTableView()
    return math.ceil(#self.m_data/2)
end

function SBFBattleShopView:numberOfGridsInCell()
    return 2
end

function SBFBattleShopView:gridSizeForTable()
    return 310, 160
end


------------------------SBFBattleShopCell-----------------------------

function SBFBattleShopCell:create(itemId, _type, idx, touchNode)
	local node = SBFBattleShopCell.new()
	if (node:initNode(itemId, _type, idx, touchNode)) then
		return node
	end
end

function SBFBattleShopCell:initNode(itemId, idx, touchNode)
	local ccbUri = "SBFBattleShopCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
	
	self.m_touchNode = touchNode
	--self:setData(itemId, idx)

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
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

	return true
end

function SBFBattleShopCell:refreshCell(data, idx)
	--local rewards = GlobalData:call("getCachedRewardData", tostring(data.itemId))
	--local rewardData = arrayToLuaTable(rewards)[1]
	--CCCommonUtilsForLua:setButtonTitle(self.m_buyBtn, "领取")  
	--LibaoCommonFunc.createRewardItemInfo(rewardData,self.ui["m_itemNode"], 105, nil, self.ui["m_lbItemNum"], nil, true)
	local currComp = utils.getExtendClass("currencyComponent"):create(nil,data.currType,data.currId)
	self.m_itemNode:setSpriteFrame(utils.getSafeSpriteFrame(currComp:getIcon()))

	self.m_data = data
    self.comumeItemID = 0
    self.comumeItemPic = nil
	if data then
		local tinfo = ToolController:call("getToolInfoForLua", atoi(data.itemId))
		if tinfo then
			local name = tinfo:call("getName")
			--local desc = getLang(tinfo:getProperty("des"))
			self["m_name"]:setString(name)
		end

		local iconNode =self["m_iconNode"]
		iconNode:removeAllChildren()
		local itemData ={type = 0 ,itemId = data.itemId}
		LibaoCommonFunc.createItemInfoShow(itemData,iconNode, 70, nil, nil, nil, true)
		-- if i ==1 then
		--     self.ui.m_itemNum1:setString(data.itemNum)
		-- end
		if data.itemNum then
			self["m_lbItemNum"]:setString("x"..data.itemNum)--商品数量
		else
			self["m_lbItemNum"]:setString("x1")
		end
		self["m_lbPrice"]:setString(data.price or"10")--价格
		self["m_limitNum"]:setVisible(tonumber(data.buyTimes) > 0)--可购买次数
		local usePic = CCCommonUtilsForLua:call("getIcon", tostring(data.currId))
		self.comumeItemID = atoi(data.currId)
		self.comumeItemPic = usePic
		local spr = CCLoadSprite:call("createSprite",usePic)
		if spr then
			spr:setScale(0.5)
			self["m_itemNode"]:removeAllChildren()
			--self["m_itemNode"]:addChild(spr)
			--self.ctrl:cellAddSp(spr)
		end

		if tonumber(data.buyTimes) > 0  then
			self["m_limitNum"]:setString(table.concat({data.alreadyBuyTimes,"/",data.buyTimes}))
		end	
	end
end

function SBFBattleShopCell:onTouchBegan(x, y)
	
	return false
end

function SBFBattleShopCell:onTouchMoved(x, y)
	
end

function SBFBattleShopCell:onTouchEnded(x, y)

end

function SBFBattleShopCell:onBuyClick()
	local max = tonumber(self.m_data.buyTimes) - tonumber(self.m_data.alreadyBuyTimes)
	local function callfunc(num)
		utils.requestServer('mall.buy', 
		{{"mallId",CCString:create("141")},{"targetId",CCString:create(self.m_data.id)},{"num",CCInteger:create(num)}},nil, function ( tbl ) 
			self:parseBuyData(tbl)

		end ,nil)
	end 
	local ToolNumSelectView = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFToolNumSelectView","141")
    local view = ToolNumSelectView:create(self.m_data, max,callfunc)
    PopupViewController:addPopupView(view)
end

function SBFBattleShopCell:parseBuyData(tbl)
	self.m_haveCoin = tonumber(tbl.haveCoin)

	self.m_data.alreadyBuyTimes = tostring( tonumber(self.m_data.alreadyBuyTimes) + tonumber(tbl.infoDic.num))
	self["m_limitNum"]:setString(table.concat({self.m_data.alreadyBuyTimes,"/",self.m_data.buyTimes}))
	
	CCSafeNotificationCenter:postNotification("BUY_BACK",CCString:create(tbl.haveCoin))
    -- 奖励 效果
	local name = CCCommonUtilsForLua:call("getNameById", tostring(self.m_data.itemId))	
	local showTip = string.format("%s x%s",name, tbl.infoDic.num)
	CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon",self.m_data.itemId), "", _lang_1("104918", showTip))
	
end
return SBFBattleShopView