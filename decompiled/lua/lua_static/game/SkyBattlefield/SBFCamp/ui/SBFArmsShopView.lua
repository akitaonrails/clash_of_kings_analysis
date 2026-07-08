
local SBFArmsShopCell = class("KnightBigCell",
	function()
		return cc.Layer:create() 
	end
)
SBFArmsShopCell.__index = SBFArmsShopCell
local SBFArmsShopView = class("SBFArmsShopView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function SBFArmsShopView:ctor(params)
    --local viewSize = params.viewSize
	CCLoadSprite:call("loadDynamicResourceByName", "Common_3")
	CCLoadSprite:call("loadDynamicResourceByName", "NewWorldBg_face")
	CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
    utils.getExtendClass( "Template_ui" ):create(self,"SBFArmsShopView.ccbi",0,nil,true,{
		'onClickClose','onReturnButtonClick','onTabClick','onRankClick','onDetailClick','onHelpClick'
	})
	self:initView()
end

function SBFArmsShopView:initView()
	self.m_data = {}
	self.m_tbl = {}
    self:initTableView()
	self.m_campCtrl = SBFCampCtrl.getInstance()
	self.ui.m_countLab:setString("x0")
	self.ui.m_timeLbl:setString(getLang("52661119"))
	
	
	return true
end

function SBFArmsShopView:onEnter()
	self:reqData()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	self:setTitleName(getLang("52661113"))
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang("52661113"))
    registerScriptObserver(self, self.refreshGold, "BUY_BACK")
	registerScriptObserver(self, self.refreshView, "GET_DATA")
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function SBFArmsShopView:onExit()

    --gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, "BUY_BACK")
	unregisterScriptObserver(self, "GET_DATA")
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function SBFArmsShopView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
-- 更新时间
function SBFArmsShopView:update()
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
		local des = self.m_campCtrl.m_subFSM ==  SkyStageType.SKY_WAR and "52661115" or "52661119"
        self.ui.m_timeLbl:setString(getLang("52661115")..format_time(self.m_time - curTime))
    end
end
-- initTableView -- 初始化tableview
function SBFArmsShopView:initTableView()
	self.ui.m_infoList:setContentSize(cc.size(self.ui.m_infoList:getContentSize().width,self.ui.m_infoList:getPositionY()))
    self.viewSize = self.ui.m_infoList:getContentSize()
    self.m_tableView = cc.TableView:create(self.viewSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_infoList:addChild(self.m_tableView)
	self.m_tableView:reloadData()
end

function SBFArmsShopView:cellSizeForTable(table, idx)
	if (idx >= #self.m_data) then return 0, 0 end	
	return 640, 162	
end

function SBFArmsShopView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end
	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then 
			node:refreshCell(self.m_data[idx+1],idx,self.m_position,self.m_haveCoin)
		end
	else
		cell = cc.TableViewCell:create()
		local node = SBFArmsShopCell:create()
        if node then
            node:refreshCell(self.m_data[idx+1],idx,self.m_position,self.m_haveCoin)
            node:setTag(666)
		    cell:addChild(node)
        end
	end
	return cell
end

function SBFArmsShopView:numberOfCellsInTableView(table)
	return #self.m_data  or 0
end

function SBFArmsShopView:onReturnButtonClick()
    PopupViewController:call("goBackPopupView")
end
-- 请求数据
function SBFArmsShopView:reqData()
	local mall_id = "142"
	utils.requestServer('mall.data', {{"mallId", CCString:create(mall_id)}}, nil, function ( tbl )
        self.m_data = tbl.goodsArray
		self.m_tbl = tbl
		
		CCSafeNotificationCenter:postNotification("GET_DATA")
    end)
end
function SBFArmsShopView:refreshGold(ref)
	local tbl = dictToLuaTable(ref)
    if tbl then
		self.m_haveCoin = tonumber(tbl.haveCoin)
        if self.m_data[tonumber(tbl.idx)] then
			self.m_data[tonumber(tbl.idx)].stockQuantity = tbl.stockQuantity
		end
		self.ui.m_countLab:setString("x"..tbl.haveCoin)
    end
	
end

-- 刷新界面
function SBFArmsShopView:refreshView()
	local tbl = self.m_tbl
	self.m_time = tbl.endTime/1000
	self.hasInit = true
	self:update()
	self.currencyId = tbl.currencyId
	self.m_position = tbl.position -- 玩家职位 0 普通 1 领袖 2 官员
	
	local haveCoin = tbl.haveCoin
	if tbl.currencyId and tbl.currencyId ~= "" then
		haveCoin = self:getCurrenceCount(tbl.currencyId)
		local usePic = CCCommonUtilsForLua:call("getIcon", tostring(tbl.currencyId))
		self.ui.m_currencyIcon:setSpriteFrame(CCLoadSprite:call("loadResource", usePic))
	end
	self.m_haveCoin = haveCoin
	self.ui.m_countLab:setString("x"..haveCoin)
	local stage = tonumber(tbl.stage)
	local des = ""
	if stage > SkyStageType.SKY_ELECT and stage < SkyStageType.SKY_WAR then
		des = getLang("52661150")
	-- 战斗期间		
	elseif stage == SkyStageType.SKY_WAR then
		des = getLang("52661151")
	-- 结算期间
	elseif stage == SkyStageType.SkyStageType then
		des = getLang("52661152")
	end  
	self.ui.m_tips:setString(des)

	self.m_tableView:reloadData()
end

function SBFArmsShopView:getCurrenceCount( itemId )
    local _,info = utils.getItemNameByItemId(itemId)
    return info and info:call("getCNT") or 0
end

function SBFArmsShopView:onHelpClick(pSender, event)
	--FaqHelper:call("showSingleFAQ", "45337")
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrate"):create(getLang("52661408"),{textColor=cc.c3b(184,172,132),ccb="SBFSkyBattleStageIllustrateNew.ccb"})
    PopupViewController:addPopupView(view)
end

------------------------SBFArmsShopCell-----------------------------
function SBFArmsShopCell:create()
	local node = SBFArmsShopCell.new()
	if (node:initNode()) then
		return node
	end
end
function SBFArmsShopCell:initNode()
	local ccbUri = "SBFArmsShopCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
	self.m_campCtrl = SBFCampCtrl.getInstance()
    return true
end

function SBFArmsShopCell:refreshCell(data, idx,position,haveCoin)
    --self.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", camp_flag[data.side+1]..".png"))
    self.m_data = data
	self.m_idx = idx
	self.m_haveCoin = haveCoin
    self.comumeItemID = 0
    self.comumeItemPic = nil
	self.m_toolNum = tonumber(data.alreadyBuyTimes) * tonumber(data.itemNum)
	self.m_buyBtn:setEnabled(true)
	if data then
		local tinfo = ToolController:call("getToolInfoForLua", atoi(data.itemId))
		if tinfo then
			local name = tinfo:call("getName")
			self["m_name"]:setString(name)
			local desc = tinfo:getProperty("des")
			self.m_des:setString(getLang(desc))
			local num = tinfo:call("getCNT")
			self.m_pLabelTTF26:setString(getLang("52661117")..data.stockQuantity)
			
		end
		
		local iconNode =self["m_iconNode"]
		iconNode:removeAllChildren()
		local itemData ={type = 0 ,itemId = data.itemId}
		LibaoCommonFunc.createItemInfoShow(itemData,iconNode, 70, nil, nil, nil, true)
		-- if i ==1 then
		--     self.ui.m_itemNum1:setString(data.itemNum)
		-- end
		if data.itemNum then
			self.m_lbItemNum:setString("x"..data.itemNum)--商品数量
		else
			self.m_lbItemNum:setString("x1")
		end
		if tonumber(data.price) == 0 then
			CCCommonUtilsForLua:setButtonTitle(self.m_buyBtn, getLang("101313"))  
			self.m_itemNode:setVisible(false)
		else
			local price = data.price or "10"
			self.m_lbPrice:setString("x"..price)--价格
			local usePic = CCCommonUtilsForLua:call("getIcon", tostring(data.currencyId))
			self.comumeItemID = atoi(data.currencyId)
			self.comumeItemPic = usePic
			local spr = CCLoadSprite:call("createSprite",usePic)
			if spr and data.currencyId ~= "0" then
				spr:setScale(0.5)
				self["m_itemNode"]:removeAllChildren()
				self.m_itemNode:setVisible(true)
				self["m_itemNode"]:addChild(spr)
				--self.ctrl:cellAddSp(spr)
			end
		end
		self.m_limitNum:setVisible(tonumber(data.maxBuyTimes) > 0)--可购买次数
		if tonumber(data.maxBuyTimes) > 0  then
			self["m_limitNum"]:setString(table.concat({data.alreadyBuyTimes,"/",data.maxBuyTimes}))
		end	
	end
	if  self.m_campCtrl.m_subFSM > SkyStageType.SKY_ELECT and  self.m_campCtrl.m_subFSM < SkyStageType.SKY_WAR then
		 if tonumber(position) ~= SkyCampPosType.SKY_POS_LEADER then
		 	self.m_buyBtn:setEnabled(false)
		-- 	self.m_itemNode:setVisible(false)
		-- 	self.m_lbPrice:setString("")
		-- 	CCCommonUtilsForLua:setButtonTitle(self.m_buyBtn, getLang("101313"))  
		 else
			if tonumber(data.alreadyBuyTimes) >= tonumber(data.maxBuyTimes) then
				self.m_buyBtn:setEnabled(false)
			end
		 end
	-- 战斗期间		
	elseif self.m_campCtrl.m_subFSM == SkyStageType.SKY_WAR then
		self.m_buyBtn:setEnabled(true)	
	-- 结算期间
	elseif self.m_campCtrl.m_subFSM == SkyStageType.SKY_RESULT then
		self.m_buyBtn:setEnabled(false)
	end    
end
-- 购买
function SBFArmsShopCell:onBuyClick()

	local mallId = "142"
	if self.m_campCtrl.m_subFSM == SkyStageType.SKY_WAR then
		mallId = "143"
	end
	local function callfunc(num)
		utils.requestServer('mall.buy', 
		{{"mallId",CCString:create(mallId)},{"targetId",CCString:create(self.m_data.id)},{"num",CCInteger:create(num)}},nil, function ( tbl ) 
			self:parseBuyData(tbl)

		end ,nil)
	end 
	
	local max = tonumber(self.m_data.maxBuyTimes) - tonumber(self.m_data.alreadyBuyTimes)
	local ToolNumSelectView = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFToolNumSelectView")
    local view = ToolNumSelectView:create(self.m_data, max,callfunc,self.m_haveCoin)
    PopupViewController:addPopupView(view)

end

function SBFArmsShopCell:parseBuyData(tbl)
	self.m_haveCoin = tonumber(tbl.haveCoin)

    --CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon",self.m_data.itemId), "", _lang_1("104918", showTip))

	self.m_data.alreadyBuyTimes =  tbl.alreadyBuyTimes
	self["m_limitNum"]:setString(table.concat({tbl.alreadyBuyTimes,"/",self.m_data.maxBuyTimes}))
	
	local dict = CCDictionary:create()
    dict:setObject(CCString:create(tbl.haveCoin), "haveCoin")
	dict:setObject(CCString:create(tbl.stockQuantity), "stockQuantity")
	dict:setObject(CCInteger:create(self.m_idx+1), "idx")
	CCSafeNotificationCenter:postNotification("BUY_BACK",dict)
	
	self.m_pLabelTTF26:setString(getLang("52661117")..tbl.stockQuantity)
    -- 奖励 效果
	local name = CCCommonUtilsForLua:call("getNameById", tostring(self.m_data.itemId))	
	local showTip = string.format("%s x%s",name, tbl.infoDic.num)
	CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon",self.m_data.itemId), "", _lang_1("104918", showTip))
	
end


return SBFArmsShopView