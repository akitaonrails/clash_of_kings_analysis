local superClass = Drequire("game.activity.toNewServer.ReturnLoginActivity.KingReturnLoginActivityFestStoreView")

local MasterArcherShop = class("MasterArcherShop",superClass)


function MasterArcherShop:create(params)
	local view = MasterArcherShop.new()
	view.initView = self.initView
	view.onEnter = self.onEnter
	view.onClickRecord = self.onClickRecord
    view.getDataBack = self.getDataBack
    view.onDefaultButtonClick = self.onDefaultButtonClick
    view.onLuxuryButtonClick = self.onLuxuryButtonClick
    view.onLuxuryButtonClick1 = self.onLuxuryButtonClick1
    view.onLuxuryButtonClick2 = self.onLuxuryButtonClick2
    view.showDetail = self.showDetail
	view.UpdateConsumeItemIconAndCount = self.UpdateConsumeItemIconAndCount

	local ret = Drequire("game.activity.MasterArcher.MasterArcherShop_ui"):create(view, 8)
	if view:initView(params) then
		return view
	end
end

function MasterArcherShop:initView(params)
	self:registerTouchFuncs()
	self.ShopMallController = Drequire("game.shop.ShopMallController").new(106)
	self.activityId = params.activityId


	-- self.ui.m_buttonNode:setVisible(false)

    self.m_toggleBtnArr = {
        self.ui.m_defaultButton,
        self.ui.m_luxuryButton,
        self.ui.m_luxuryButton1,
        self.ui.m_luxuryButton2,
    }

    self.m_tableViewList = {
        self.ui.m_listTableView_Default,
        self.ui.m_listTableView_Luxury,
        self.ui.m_listTableView_Luxury1,
        self.ui.m_listTableView_Luxury2,
    }

    cclog("m_tableViewList is %s",#self.m_tableViewList)

	local off_y = 0--60
	local ui_arr = {self.ui.m_bannerNode,self.ui.m_itemNode,self.ui.m_timeNode}
	for k,v in ipairs(ui_arr) do
		v:setPositionY(v:getPositionY() + off_y)
	end

	self:makeTableViewInc(off_y)

	self.ui.m_recordBtn:setVisible(false)

    self:onDefaultButtonClick()
	return true
end

function MasterArcherShop:makeTableViewInc( off_y )
	local ori_size = self.ui.m_listNode:getContentSize()
	local after_size = cc.size(ori_size.width,ori_size.height + off_y)
	self.ui.m_listNode:setContentSize(after_size)
	self.ui.m_listTableView_Default:setViewSize(after_size)
	self.ui.m_listTableView_Default:reloadData()
end

function MasterArcherShop:onEnter(  )
  	superClass.onEnter(self)

  	if not self.m_setPic then
  		self.m_setPic = true
		self.ui.m_picNode:getChildren()[1]:getChildren()[1]:setSpriteFrame(CCLoadSprite:call("getSF", "ma_sh_01.png"))
		self.ui.m_picNode:setScaleY(1.22)
	end
end

function MasterArcherShop:onClickRecord()
    local text = getLang("4250196")
    YesNoDialog:show(text)
end

function MasterArcherShop:getDataBack()
    local shopTbl = self.ShopMallController:getShopItemInfo()
    local defaultShopData = {}
    local luxuryShopData = {}
    local luxuryShopData1 = {}
    local luxuryShopData2 = {}
    self.ui.m_timeNode:setVisible(true)
    for key, shopItem in pairs(shopTbl) do
    	if shopItem.m_info.currType == 3 then
    		if shopItem.m_info.currId == "36001350" then
    			table.insert(defaultShopData,shopItem)
    			if not self.defaultItemID then
    				self.defaultItemID = shopItem:getCurrencyId()
    			end
    		elseif shopItem.m_info.currId == "36001351" then
    			table.insert(luxuryShopData,shopItem)
    			if not self.luxuryItemID then
    				self.luxuryItemID = shopItem:getCurrencyId()
    			end
    		elseif shopItem.m_info.currId == "36001352" then
    			table.insert(luxuryShopData1,shopItem)
    			if not self.luxuryItemID1 then
    				self.luxuryItemID1 = shopItem:getCurrencyId()
    			end
    		elseif shopItem.m_info.currId == "36001353" then
    			table.insert(luxuryShopData2,shopItem)
    			if not self.luxuryItemID2 then
    				self.luxuryItemID2 = shopItem:getCurrencyId()
    			end
    		end

    	end
    end
    self.m_comsumeIdArr = {self.defaultItemID,self.luxuryItemID,self.luxuryItemID1,self.luxuryItemID2}
    -- 设置列表显示内容

    self.ui:setTableViewDataSource("m_listTableView_Default", defaultShopData)
    self.ui:setTableViewDataSource("m_listTableView_Luxury", luxuryShopData)
    self.ui:setTableViewDataSource("m_listTableView_Luxury1", luxuryShopData1)
    self.ui:setTableViewDataSource("m_listTableView_Luxury2", luxuryShopData2)

    self:UpdateConsumeItemIconAndCount()
end

function MasterArcherShop:onDefaultButtonClick()
    self.m_toggleIdx = 1
    self:showDetail()    
    self:UpdateConsumeItemIconAndCount()
end

function MasterArcherShop:onLuxuryButtonClick()
    self.m_toggleIdx = 2
    self:showDetail()
    self:UpdateConsumeItemIconAndCount()
end

function MasterArcherShop:onLuxuryButtonClick1()
    self.m_toggleIdx = 3
    self:showDetail()
    self:UpdateConsumeItemIconAndCount()
end

function MasterArcherShop:onLuxuryButtonClick2()
    self.m_toggleIdx = 4
    self:showDetail()
    self:UpdateConsumeItemIconAndCount()
end


function MasterArcherShop:showDetail()
    -- dump(isDefaultOrLuxury, "MasterArcherShop:showDetail isDefaultOrLuxury is:")
    -- if (isDefaultOrLuxury) then
    --     self.ui.m_defaultButton:setEnabled(true)
    --     self.ui.m_luxuryButton:setEnabled(false)
    -- else
    --     self.ui.m_defaultButton:setEnabled(false)
    --     self.ui.m_luxuryButton:setEnabled(true)
    -- end

    -- if(isDefaultOrLuxury) then
    --     self.ui.m_listTableView_Default:setVisible(false)
    --     self.ui.m_listTableView_Luxury:setVisible(true)
    -- else
    --     self.ui.m_listTableView_Default:setVisible(true)
    --     self.ui.m_listTableView_Luxury:setVisible(false)
    -- end

    local nowIdx = self.m_toggleIdx
    cclog("showDetail,,,%s",nowIdx)
    for i,v in ipairs(self.m_toggleBtnArr) do
        v:setEnabled(i ~= nowIdx)
    end

    for i,v in ipairs(self.m_tableViewList) do
        v:setVisible(i == nowIdx)
    end

    for i,v in ipairs(self.m_tableViewList) do
        cclog("after showDetail %s,%s %s (%s,%s,%s)",i,v:isVisible(),self.ui.m_listNode:isVisible(),v:getContentSize().width,v:getContentSize().height ,
            #(v:getChildren()[1]:getChildren()))
        -- v:setVisible(i == nowIdx)
    end

    if not self.m_hadSetAdd then

        local act = ActivityController:call("getActObj", self.activityId)

        -- 活动图
        if act then
            self.m_hadSetAdd = true
            local sf = act:getAdFrame()
            if sf ~= nil then
                spr = cc.Sprite:createWithSpriteFrame(sf)
            else
                spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
            end
            local size = self.ui.m_picNode:getContentSize()

            local clipNode = CCClipNode:call("create", size.width, size.height)
            clipNode = tolua.cast(clipNode, "cc.Node")

            self.ui.m_picNode:addChild(clipNode)

            spr:setPosition(cc.p(size.width * 0.5, size.height * 0.5))
            clipNode:addChild(spr)
        end
        
        -- 两个按钮的文字
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_defaultButton, getLang("9900101"))
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_luxuryButton, getLang("9900102"))
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_luxuryButton1, getLang("9900103"))
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_luxuryButton2, getLang("9900104"))
    end
end

function MasterArcherShop:UpdateConsumeItemIconAndCount()
    local consumItemID = self.m_comsumeIdArr and self.m_comsumeIdArr[self.m_toggleIdx]
    if consumItemID == nil then
        return
    end

    comumeItemID = tonumber(consumItemID)
    if comumeItemID > 0 then
        self.ui.m_itemPicNode:removeAllChildren()
        local pic = CCCommonUtilsForLua:call("getIcon", tostring(comumeItemID))
        
        local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 36, true)
        self.ui.m_itemPicNode:addChild(icon)

        local tinfo = ToolController:call("getToolInfoForLua", comumeItemID)
        if tinfo == nil then
            return
        end

        local count = tinfo:call("getCNT")
        self.ui.m_itemNumLabel:setString('X' .. count)
    end
end

return MasterArcherShop
