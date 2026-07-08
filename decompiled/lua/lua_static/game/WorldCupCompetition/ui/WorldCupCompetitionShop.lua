local WorldCupCompetitionShop = class("WorldCupCompetitionShop", function()
    return CCNode:create()
end)
local WorldCupCompetitionCtl = require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance()



local TournamentControllerInst = TournamentControllerInst

function WorldCupCompetitionShop:ctor()
	
end
   

function WorldCupCompetitionShop:create(height)
    local view = WorldCupCompetitionShop.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionShop_ui"):create(view, 0)
    if view:initView(height) then return view end
end

function WorldCupCompetitionShop:onEnter()
    registerScriptObserver(self, self.getBuyDataBack, "buyShopItemNotify")
    registerScriptObserver(self, self.onBuyClicked, "on_unstable_shop_buy")
	gNotifierCenter:listen("getShopItemNotify", self.onGetShopData, self)
	--gNotifierCenter:listen("buyShopItemNotify", self.onGetShopData, self)
    scheduleUpdate(self, function(_, dt)
        if tolua.isnull(self) then
            return
        end
        self:update(dt)
    end)

    WorldCupCompetitionCtl:getInstance():getSellItem(147)
end

function WorldCupCompetitionShop:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function WorldCupCompetitionShop:onExit()
	gNotifierCenter:ignore("getShopItemNotify", self.onGetShopData, self)
	--gNotifierCenter:ignore("buyShopItemNotify", self.onGetShopData, self)
    unregisterScriptObserver(self, "on_unstable_shop_buy")
    unregisterScriptObserver(self, "buyShopItemNotify")
	unscheduleUpdate(self)
end

function WorldCupCompetitionShop:initView(height)
	self.m_data = {}
    local offset = (height -  self.ui.m_rootNode:getContentSize().height)
    self.ui.m_listNode:setContentSize(cc.size( self.ui.m_listNode:getContentSize().width, self.ui.m_listNode:getContentSize().height + offset ))
    self.m_cmd = require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance():getCmd()
    
   
    --self:setContentSize(cc.size(640, 772))

    
    return true
end

function WorldCupCompetitionShop:onBuyClicked( dict )
    local shopId = dict:objectForKey("shopId"):getCString()
    local count = dict:objectForKey("count"):getValue()
    if shopId and count and count > 0 then
        local function confirmBuy(  )
            WorldCupCompetitionCtl:getInstance():buyShopItem(shopId, count)
        end
        local shopData = table.find(self.m_data, function(cur)
            return cur.m_info.targetId == shopId
        end)
        local itemName = utils.getItemNameByItemId(shopData:getCurrencyId())
        local costNum = count * tonumber(shopData:getItemSellPrice())
        local _tips = getLang("52045671", costNum, itemName)
        YesNoDialog:call("showYesNoFun", _tips, cc.CallFunc:create(confirmBuy),getLang("confirm"), nil, getLang("cancel_btn_label"))
    end
end

function WorldCupCompetitionShop:onGetShopData(params)
    local shopTbl = WorldCupCompetitionCtl:getInstance():getShopItemInfo()
    self.m_data = shopTbl
    local v_sz = self.ui.m_listNode:getContentSize()
    local param = {data = shopTbl, viewSize = v_sz, cellClass = Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionShopCell")}
    local content_node = self.m_contentRoots
	if not content_node then
		content_node = Drequire("game.shop.UnstableShop.UnstableShopLayer"):create(param)
		self.m_contentRoots = content_node
		content_node:setScale(1)
		self.ui.m_listNode:addChild(content_node)
    else
        content_node:refreshView(param)
	end
    self.m_endTime = WorldCupCompetitionCtl:getInstance():getActivityEndTime()

    self:UpdateConsumeItemIconAndCount()

    self:update(0)
end

function WorldCupCompetitionShop:refreshData(tbl)
    self.m_data = tbl or {}
   
    self:update(0)
end

function WorldCupCompetitionShop:getBuyDataBack()
    WorldCupCompetitionCtl:getInstance():getSellItem(147)
    self:UpdateConsumeItemIconAndCount()
end

function WorldCupCompetitionShop:UpdateConsumeItemIconAndCount()

    local count = 0
    local toolInfo = ToolController:call("getToolInfoForLua", atoi("36014026"))
    if toolInfo then
        count = toolInfo:call("getCNT")
        --self.ui.m_toolIcon:setSpriteFrame(CCLoadSprite:call("loadResource", toolInfo:getProperty("icon") .. ".png"))
    end
    self.ui.m_toolNumLab:setString(count)
    self.ui.m_toolIcon:setPositionX(self.ui.m_toolNumLab:getPositionX() - self.ui.m_toolNumLab:getContentSize().width - 5)
end

function WorldCupCompetitionShop:update(dt)
    if tolua.isnull(self) then
        return
    end
 
    local nowTime = getTimeStamp()

    local endT = tonumber(self.m_endTime) or 0
    if self.ui.m_activityTimeLab and not tolua.isnull(self.ui.m_activityTimeLab) then
        if endT > nowTime then
            self.ui.m_activityTimeLab:setString(getLang("140485")..format_time(endT - nowTime))
        else
            self.ui.m_activityTimeLab:setString(getLang("140485")..format_time(0))
        end
    end

    
end



return WorldCupCompetitionShop