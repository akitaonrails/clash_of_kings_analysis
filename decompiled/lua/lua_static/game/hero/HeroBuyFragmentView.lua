HeroBuyFragmentView = class("HeroBuyFragmentView", function()
        return PopupBaseView:create()
    end
)
HeroBuyFragmentView.__index = HeroBuyFragmentView

-- package.loaded["game.hero.HeroManager"] = nil
local HeroManager = require("game.hero.HeroManager")
local ToolNumSelectView = require("game.CommonPopup.ToolNumSelectView")
local MSG_BUY_CELL = "msg.buy.cell"
local MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN = "buy.confirm.ok.without.tween"
local WorldResourceType = WorldResourceType
local HeroBuyFragmentCellSize = CCSize(610, 145)
local HeroBuyFragmentCellHDSize = CCSize(1476, 290)
local cellButtonNumPosY = 47
local cellNodeNumPosY = 62
local nodeCenterOffSet = -20
local fragmentNum = ""
local fragmentName = ""
local heroNowFragment = 0
local heroMaxFragment = 0
------------------------------------------ HeroBuyFragmentCell Start --------------------------------------------
local HeroBuyFragmentCell = class("HeroBuyFragmentCell", function()
    return CCTableViewCell:new()
end)

function HeroBuyFragmentCell:create(param)
    --初始化界面
	MyPrint("HeroBuyFragmentCell create start")
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/HeroBuyFragmentCell.ccbi"
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
  	self.m_bIsPad = m_bIsPad
  	if self.m_bIsPad then
  		ccbiURL = "hdccbi/HeroBuyFragmentCell.ccbi"
  		cellButtonNumPosY = 107
  		cellNodeNumPosY = 102
  		nodeCenterOffSet = -35
  	end
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("HeroBuyFragmentCell loadccb error")
		return nil
	end

	self:setContentSize(nodeccb:getContentSize())
  	self:addChild(nodeccb)
	self.m_heroId = param.heroId
	self.m_isLimit = param.isLimit
	self.m_buyCountType = param.buyCountType
	self:refresh(param)
    return self
end

function HeroBuyFragmentCell:refresh(param)

	MyPrint("HeroBuyFragmentCell m_itemId is "..param.itemId)
	self.m_itemId = param.itemId
	MyPrint("HeroBuyFragmentCell refresh start")
	self.m_buyBtnGray:setVisible(false)
	self.m_buyBtn:setVisible(true)
	if self.m_isLimit == true then--受限
		if tonumber(param.buy_count) >= tonumber(param.sale_num) then
			self.m_buyBtnGray:setVisible(true)
			self.m_buyBtn:setVisible(false)
		end
		self.m_btnMsgLabel:setString(getLang("169746",CC_CMDITOA(param.buy_count),CC_CMDITOA(param.sale_num)))
		self.m_btnMsgLabel:setVisible(true)
		self.m_buyNode:setPositionY(cellButtonNumPosY)
	else
		self.m_buyNode:setPositionY(cellNodeNumPosY + nodeCenterOffSet)
		self.m_btnMsgLabel:setVisible(false)
	end
	local name = CCCommonUtilsForLua:call("getNameById", tostring(self.m_itemId))
	self.m_name = tostring(name)
	name = name
	self.m_numLabel:setString(CC_CMDITOA(param.card_num))
	self.m_cardNum = CC_CMDITOA(param.card_num)
	self.m_cartNum = param.card_num
	self.m_buyCount = tonumber(param.buy_count)
	self.m_count = tonumber(param.sale_num)
	self.m_nameLabel:setString(name)
	local desc = CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "description")
	self.m_desLabel:setString(getLang(desc))
	local icon = CCCommonUtilsForLua:call("getIcon", tostring(self.m_itemId))
	self.m_picNode:removeAllChildren()
	local iconSize = CCSize(95, 95)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		iconSize = CCSize(115, 115)
	end
	local spr = CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.m_itemId), self.m_picNode, iconSize)

	self.m_inBtnGoldNum:setString(CC_CMDITOA(param.show_price))
	self.m_inBtnShowNum:setString(CC_CMDITOA(param.sale_price))
	self.m_salePrice = tonumber(param.sale_price)
	self.m_show_price = tonumber(param.show_price)
	self.m_hotLineSpr1:setContentSize(CCSize(self.m_inBtnGoldNum:getContentSize().width + 15,6))
	if tonumber(param.show_price) == tonumber(param.sale_price) then
	--隐藏原价
		self.m_hotLineSpr1:setVisible(false)
		self.m_inBtnGoldNum:setString("")
		local offSetY = -10
		if CCCommonUtilsForLua:isIosAndroidPad() then
			offSetY = -20
		end
		self.m_inBtnShowNum:setPositionY(cellButtonNumPosY + offSetY)
	end
end
function HeroBuyFragmentCell:onClickBuyGrayBtn( )
	if self.m_buyCount >= self.m_count then
		LuaController:flyHint("", "", getLang("E100020"))
	end
end
function HeroBuyFragmentCell:onClickBuyBtn()
	local info = GlobalData:call("getPlayerInfo")
	local gold = info:getProperty("gold")
	if self.m_salePrice > gold then		
		LuaController:flyHint("", "", getLang("E100001"))
		return
	end

	--批量购买
	if self.m_isLimit == true or (not self.m_isLimit and not CCCommonUtilsForLua:isFunOpenByKey("general_sale_more")) then--受限
		local function confirmFunc()
	   		HeroManager.buyHeroFragment(tonumber(self.m_heroId), tonumber(self.m_buyCountType),1)
		end
		local tipStr = getLang("164920",tostring(self.m_salePrice),tostring(self.m_cartNum))
		YesNoDialog:call("showButtonAndGold",tipStr , cc.CallFunc:create(confirmFunc), getLang("164919"), self.m_salePrice)
	elseif not self.m_isLimit and CCCommonUtilsForLua:isFunOpenByKey("general_sale_more") then
		self:onOpenNotLimitBuy()
	end
end
function HeroBuyFragmentCell:onOpenNotLimitBuy()
	MyPrint("BagExchangeCell:onClickBuyBtn")
	local info = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(self.m_itemId))
	if not info then
		return
	end
	local p = self.m_picNode:convertToWorldSpace(ccp(-55, -55))
	local url = CCCommonUtilsForLua:call("getIcon", tostring(info:getProperty("itemId")))
	local title = info:call("getName")
	if not url or not title or not info:getProperty("des") or not info:getProperty("color") then
		return
	end
	local des = getLang(tostring(info:getProperty("des")))
	local price = self.m_salePrice
	local color = info:getProperty("color")
	local function onYes(pObj) self:onYes(pObj)	end
	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onYes)
	MyPrint("onYes handler", handler)
	local dialog = StoreBuyConfirmDialog:call("showForLua2", url, title, des, price, color, handler, p, WorldResourceType.Gold, tonumber(self.m_cardNum),tonumber(self.m_show_price))
	if dialog then
		local info = GlobalData:call("getPlayerInfo")
		local gold = info:getProperty("gold")
		local maxNum = math.floor(gold / tonumber(price))
		local fragmentMaxLeft = math.ceil((tonumber(heroMaxFragment) - tonumber(heroNowFragment)) / tonumber(self.m_cardNum))
		maxNum = math.min(maxNum,fragmentMaxLeft)
		maxNum = math.max(1, maxNum)
		dialog:call("showSliderBar", maxNum)
	end
end
function HeroBuyFragmentCell:onYes(pObj)
	local num = 1
	if (pObj) then
		local cInt = tolua.cast(pObj, "CCInteger")
		if (cInt) then num = cInt:getValue() end
	end
	fragmentNum = tonumber(self.m_cardNum) * num
	fragmentName = self.m_name
		HeroManager.buyHeroFragment(tonumber(self.m_heroId), tonumber(self.m_buyCountType),num)
		CCSafeNotificationCenter:call("postNotification", MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN)
		CCSafeNotificationCenter:call("postNotification", MSG_BUY_CELL)	
end
function HeroBuyFragmentCell:onClickUseBtn()
end

------------------------------------------ HeroBuyFragmentCell End --------------------------------------------

------------------------------------------ HeroBuyFragmentView Start --------------------------------------------

function HeroBuyFragmentView:create(heroId, needNum)
	local view = HeroBuyFragmentView.new()
	if view:initView(heroId, needNum) == false then
		return nil
	end
  	return view
end

function HeroBuyFragmentView:initView(heroId, needNum)
	if self:init(true, 0) == false then
		MyPrint("HeroBuyFragmentView init error")
    	return false
	end

	self:setHDPanelFlag(true)
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/HeroBuyFragmentView.ccbi"
  	self.m_bIsPad = m_bIsPad
  	if self.m_bIsPad then
  		ccbiURL = "hdccbi/HeroBuyFragmentView.ccbi"
  	end
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("HeroBuyFragmentView loadccb error")
		return false
	end

	self:setContentSize(nodeccb:getContentSize())
  	self:addChild(nodeccb)

    local warNodeHeight = 150
    local bgScaleX = 1
	if m_bIsPad then
		warNodeHeight = 300
		bgScaleX = 2.4
	end
  	local addHeight = self:call("getExtendHeight")  	

	self.node_gotoWar:setVisible(false)
    if not CCCommonUtilsForLua:isFunOpenByKey("hero_get")
    	and CCCommonUtilsForLua:isFunOpenByKey("hero_challenge") then    --英雄试炼开关
    	self.node_gotoWar:setPositionY(self.node_gotoWar:getPositionY() - addHeight)
    	self.m_infoList:setPositionY(self.m_infoList:getPositionY() + warNodeHeight)
    	self.m_infoList:setContentSize(cc.size(self.m_infoList:getContentSize().width,self.m_infoList:getContentSize().height - warNodeHeight))
    	self.node_gotoWar:setVisible(true)
    	self.m_tipLabel3:setString(getLang("106228")) 
    	self.m_tipLabel2:setString(getLang("169729"))
    end
    self.m_infoList:setPositionY(self.m_infoList:getPositionY() - addHeight)
    self.m_infoList:setContentSize(CCSize(self.m_infoList:getContentSize().width, self.m_infoList:getContentSize().height + addHeight))
    
    local count = math.ceil(cc.Director:getInstance():getIFWinSize().height/100) + 1
  	for i = 1, count do
  		local pic = CCLoadSprite:createSprite("technology_09.png")
  		pic:setAnchorPoint(cc.p(0.5, 1))
  		pic:setScaleX(bgScaleX)
  		pic:setPositionY((1-i) * 100)
  		self.m_bgNode:addChild(pic)
  	end

	self.m_heroId = heroId
	self.m_needNum = needNum
	
  	self.m_nowNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    self.m_nowNumLabel:setAnchorPoint(cc.p(0, 0.5))
    self.m_nowNumLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    self.m_nowNumLabel:setDimensions(0, 0)
    self.m_needNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    self.m_needNumLabel:setAnchorPoint(cc.p(0, 0.5))
    self.m_needNumLabel:setColor(cc.c3b(228,191,142))
    self.m_needNumLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    self.m_needNumLabel:setDimensions(0, 0)
 	if CCCommonUtilsForLua:isIosAndroidPad() then
 		self.m_nowNumLabel:setSystemFontSize(48)
 		self.m_needNumLabel:setSystemFontSize(48)
 	end

    self:refreshView()
    self.node_title:addChild(self.m_nowNumLabel)
    self.node_title:addChild(self.m_needNumLabel)
	self:setTitleName(getLang("169613",self.m_fragmentName))
	self.ccbNode = nodeccb
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)

  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
	local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)

        MyPrint("HeroBuyFragmentView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end

    return true
end

function HeroBuyFragmentView:refreshView()
	local fragmentTable = HeroManager.HeroFragmentTable
	self.m_fragmentInfo = {}
	if fragmentTable == nil then
		MyPrint("HeroBuyFragmentView fragmentTable is nil")

	else
		for i,v in ipairs(fragmentTable) do

			if tonumber(v.hero_Id) == tonumber(self.m_heroId) then
				self.m_fragmentInfo = v.fragment_Info[1]
			end
		end
		if self.m_fragmentInfo == nil then
			MyPrint("HeroBuyFragmentView m_fragmentInfo fail with heroId "..tostring(self.m_heroId))
			return
		end	
	end

	local heroTable = HeroManager.getHeroInfo()
	if heroTable == nil then
		MyPrint("HeroBuyFragmentView getHeroInfoTable is nil")
		return
	end

	if heroTable[self.m_heroId] == nil then
		MyPrint("HeroBuyFragmentView getHeroInfo fail with heroId "..tostring(self.m_heroId))
		return
	end
	self.heroInfo = heroTable[self.m_heroId]
	dump(self.heroInfo,"herobuyfragmentview: ")
	dump(self.m_fragmentInfo,"HeroBuyFragmentView self.m_fragmentInfo: ")

--碎片总数
    self.m_heroMaxFragment = 0
    heroMaxFragment = self.m_heroMaxFragment
    self.m_heroNowFragment = 0
    heroNowFragment = self.m_heroNowFragment
    self.m_fragmentID = ""
    self.m_fragmentName = ""
    self.m_fragmentDesLabel = ""
    if self.heroInfo.need_pieces then
        self.m_heroNeedPieces = string.split(tostring(self.heroInfo.need_pieces), ";")
        if self.m_heroNeedPieces  then
            for i,v in ipairs(self.m_heroNeedPieces) do
                if i == 2 then
                    self.m_heroMaxFragment = v
                    heroMaxFragment = self.m_heroMaxFragment
                elseif i== 1 then
                    self.m_fragmentID = v
                end                   
			end
			
			--如果是升星传入的所需碎片数
			if self.m_needNum ~= nil and self.m_needNum > 0 then
				self.m_heroMaxFragment = self.m_needNum
				heroMaxFragment = self.m_heroMaxFragment
			end

            --碎片
            local fragmentInfo = ToolController:call("getToolInfoForLua", tonumber(self.m_fragmentID))
            local pic = CCCommonUtilsForLua:call("getIcon", self.m_fragmentID)
            self.m_fragmentSpr = CCLoadSprite:createSprite(pic)
            CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_fragmentSpr, 70, true)
            if fragmentInfo == nil then
                MyPrint("fragmentInfo getToolInfo fail with itemId "..self.m_fragmentID)
            else
                self.m_heroNowFragment = fragmentInfo:call("getCNT") 
                heroNowFragment = self.m_heroNowFragment           
            end
            self.m_fragmentName = CCCommonUtilsForLua:call("getNameById", self.m_fragmentID)
			self.m_fragmentDesLabel = CCCommonUtilsForLua:call("getPropById", self.m_fragmentID, "description")
        end
    end
  
	local titleStr = getLang("111746")..self.m_fragmentName.." "
 	self.m_tipLabel:setString(titleStr)
 	self.m_nowNumLabel:setString(CC_CMDITOA(self.m_heroNowFragment))
    self.m_needNumLabel:setString(" / "..CC_CMDITOA(self.m_heroMaxFragment))
    if tonumber(self.m_heroMaxFragment) <= tonumber(self.m_heroNowFragment) then--满足召唤
    	self.m_nowNumLabel:setColor(cc.c3b(228,191,142))
    else
    	self.m_nowNumLabel:setColor(cc.c3b(255,0,0))
    end
    self.m_nowNumLabel:setPositionX(self.m_tipLabel:getPositionX() )
    self.m_nowNumLabel:setPositionY(self.m_tipLabel:getPositionY())
    self.m_needNumLabel:setPositionX(self.m_nowNumLabel:getPositionX() + self.m_nowNumLabel:getContentSize().width )
    self.m_needNumLabel:setPositionY(self.m_tipLabel:getPositionY())
    self.m_saleId = CCCommonUtilsForLua:call("getPropById", self.m_heroId, "sale_id")
    --限制次数
	local dataConfig = HeroManager.getDataConfig()
	self.m_isLimit = false
	if dataConfig then
		local limitInfo = dataConfig[self.m_saleId]
		if limitInfo and tonumber(limitInfo) == 1 then
			self.m_isLimit = true 
		end	
	end
	
    self.m_data = {}
    self.m_saleSum = tonumber(CCCommonUtilsForLua:call("getPropById", self.m_saleId, "sale_sum"))
    if self.m_saleId and self.m_saleSum then
    	for i=1,self.m_saleSum do
    		local card_num = CCCommonUtilsForLua:call("getPropById", self.m_saleId, "card_num"..i)
	    	local sale_price = CCCommonUtilsForLua:call("getPropById", self.m_saleId, "sale_price"..i)
	    	local show_price = CCCommonUtilsForLua:call("getPropById", self.m_saleId, "show_price"..i)
	    	local sale_num = CCCommonUtilsForLua:call("getPropById", self.m_saleId, "sale_num"..i)
	    	local buy_count = 0
	    	if i == 1 and self.m_fragmentInfo.buyCountType_1 then
	    		buy_count = self.m_fragmentInfo.buyCountType_1
    		elseif i == 2 and self.m_fragmentInfo.buyCountType_2 then
	    		buy_count = self.m_fragmentInfo.buyCountType_2
			elseif i == 3 and self.m_fragmentInfo.buyCountType_3 then
	    		buy_count = self.m_fragmentInfo.buyCountType_3
			elseif i == 4 and self.m_fragmentInfo.buyCountType_4 then
	    		buy_count = self.m_fragmentInfo.buyCountType_4
			end
	    	table.insert(self.m_data, {itemId = tonumber(self.m_fragmentID), card_Num = card_num, sale_Price=sale_price, show_Price=show_price, buy_Count = tonumber(buy_count), sale_Num=sale_num})
    	end  
    else
    	MyPrint("HeroBuyFragmentView: self.m_saleSum is null")
    end
	dump(self.m_data,"self.m_data: ")
	self:setTableViewData()

	local x = 1
end

function HeroBuyFragmentView:setTableViewData()
	self:removeWaitInterface()
	if self._tableviewList then
		self._tableviewList:reloadData()
	else
		local listViewSize = self.m_infoList:getContentSize()
		local cellSize = HeroBuyFragmentCellSize
		if self.m_bIsPad then
			cellSize = HeroBuyFragmentCellHDSize
		end 

		local function createFunc(index)
	        local item = HeroBuyFragmentCell.new()
	        return item:create({
	            itemId = self.m_fragmentID,
	            heroId = self.m_heroId,
	            card_num = self.m_data[index + 1].card_Num,
	            sale_price = self.m_data[index + 1].sale_Price,
	            show_price = self.m_data[index + 1].show_Price,
	            sale_num = self.m_data[index + 1].sale_Num,
	            buyCountType = index + 1,
	            buy_count = self.m_data[index + 1].buy_Count,
	            isLimit = self.m_isLimit
	        })
	    end

	    local function refreshFunc(cell, index)
	        cell:refresh({
	        	itemId = self.m_fragmentID,
	            heroId = self.m_heroId,
	            card_num = self.m_data[index + 1].card_Num,
	            sale_price = self.m_data[index + 1].sale_Price,
	            show_price = self.m_data[index + 1].show_Price,
	            sale_num = self.m_data[index + 1].sale_Num,
	            buyCountType = index + 1,
	            buy_count = self.m_data[index + 1].buy_Count,
	            isLimit = self.m_isLimit
	        	})
	    end

		self._tableviewList = require("game.utility.TableViewExt").new({
	        size        = listViewSize,
	        direction   = kCCScrollViewDirectionVertical,
	        createFunc  = createFunc,
	        refreshFunc = refreshFunc,
	        cellNum     = #self.m_data,
	        cellSize    = cellSize,
	    })
	    self.m_infoList:addChild(self._tableviewList)
	    self.listViewSize = listViewSize
	end
end

function HeroBuyFragmentView:refreshData()
	self:setTableViewData()
	
	local fragmentTable = HeroManager.HeroFragmentTable
	if fragmentTable == nil then
		MyPrint("HeroBuyFragmentView fragmentTable is nil")
	else
		self.m_fragmentInfo = {}
		for i,v in ipairs(fragmentTable) do
			if tonumber(v.hero_Id) == tonumber(self.m_heroId) then
				self.m_fragmentInfo = v.fragment_Info
			end
		end
		if self.m_fragmentInfo == nil then
			MyPrint("HeroBuyFragmentView m_fragmentInfo fail with heroId "..tostring(self.m_heroId))
			return
		end
	end
	
	local heroTable = HeroManager.getHeroInfo()
	if heroTable == nil then
		MyPrint("HeroBuyFragmentView getHeroInfoTable is nil")
		return
	end

	if heroTable[self.m_heroId] == nil then
		MyPrint("HeroBuyFragmentView getHeroInfo fail with heroId "..tostring(self.m_heroId))
		return
	end

	self.heroInfo = heroTable[self.m_heroId]
end

function HeroBuyFragmentView:onEnter()
	MyPrint("HeroBuyFragmentView:onEnter")
	local function onRefresh( ref )
		MyPrint("HeroBuyFragmentView:onRefresh")
		if fragmentNum ~= "" and fragmentName ~= "" then
			LuaController:flyHint("", "", getLang("169732",fragmentNum,fragmentName))
		end
		self:refreshView()
	end
	
    local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_fregment_refresh")
	local function onBuyCellRefresh( ref )
  		self:addWaitInterface()
	end	
	local handler3 = t:registerHandler(onBuyCellRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, MSG_BUY_CELL)
	MyPrint("HeroBuyFragmentView:onEnter registerScriptObserver")
end

function HeroBuyFragmentView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_fregment_refresh")
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_BUY_CELL)
end

function HeroBuyFragmentView:onTouchBegan(x, y)
	return false
end

function HeroBuyFragmentView:onTouchMoved(x, y)
end

function HeroBuyFragmentView:onTouchEnded(x, y)

end

function HeroBuyFragmentView:onClickBuyBtn( )
	PopupViewController:call("removeAllPopupView")
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("HeroTowerHomeView"), "name")
    LuaController:call("openPopViewInLua", dict)

end

function HeroBuyFragmentView:addWaitInterface()
	local touchSize = self.m_infoList:getContentSize()
	self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.m_infoList)
	self.m_waitInterface:setPosition(ccp(touchSize.width / 2, touchSize.height / 2))
end

function HeroBuyFragmentView:removeWaitInterface( )
	if (self.m_waitInterface ~= nil) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
end
return HeroBuyFragmentView







