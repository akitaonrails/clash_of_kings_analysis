-- 怀旧服新成长基金
local GreenServerNewBpView = class("GreenServerNewBpView", cc.Node)

local GreenServerNewBpController = require("game.GreenServerNewBp.GreenServerNewBpController").getInstance()

function GreenServerNewBpView:create(id, viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NABP_face")
    CCLoadSprite:call("loadDynamicResourceByName", "GreenServerNewBp_face")
    local view = GreenServerNewBpView.new()
    Drequire("game.GreenServerNewBp.GreenServerNewBpView_ui"):create(view, 1, viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function GreenServerNewBpView:onEnter()
    GreenServerNewBpController:reqUIData()
    gNotifierCenter:listen("GreenServerNewBpView_refresh", self.refreshUI, self)
    registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshUI, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
   
   --GreenServerNewBpController:saveRedPoint()
end

function GreenServerNewBpView:onExit()
	gNotifierCenter:ignore("GreenServerNewBpView_refresh", self.refreshUI, self)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function GreenServerNewBpView:initView()
    self:getReward()

    self.m_activityId = GreenServerNewBpController:getActivityId()

    self.m_levelData = {}

    --self:refreshUI()

    local desc = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "desc"))
    self.ui.m_des:setString(desc)

    self.m_payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_price ,hideNodeName = "m_price",parent = self.ui,fontSize = 18})


    return true
end

function GreenServerNewBpView:initGiftList()
    if self.m_scrollView then
        self.m_scrollView:getContainer():removeAllChildren()
    end

	self.m_scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_giftList:getContentSize()
    self.m_scrollView:setViewSize(viewSize)
    self.m_scrollView:ignoreAnchorPointForPosition(true)
    self.m_scrollView:setPosition(cc.p(0,0))
    self.m_scrollView:setScale(1.0)
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_scrollView:setBounceable(false)
    self.ui.m_giftList:addChild(self.m_scrollView)

    local dataList = GreenServerNewBpController:getGiftItemList()

    local width = #dataList * 80
    if width < viewSize.width then
        width = viewSize.width
    end

    self.m_scrollView:setContentSize(cc.size(width, viewSize.height))

    for i = 1, #dataList do
        local node = self:createItemNode(dataList[i])
        node:setPosition(cc.p(80 * (i - 1) + 10, 10))
        self.m_scrollView:addChild(node)
    end
end

function GreenServerNewBpView:createItemNode(itemData)
    
    local iconCellWidth = 60
    local baseNode = cc.Node:create()
    local nodeSize = cc.size(iconCellWidth, iconCellWidth)
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    itemkuang:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)
    -- 物品node
    local iconNode = cc.Node:create()
    iconNode:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    iconNode:setTag(2)
    baseNode:addChild(iconNode)
    local bg = CCLoadSprite:call("createScale9Sprite", "frame_03.png")
    bg:setAnchorPoint(cc.p(0, 0))
    bg:setContentSize(cc.size(176, 22))
    local scale = iconCellWidth / bg:getContentSize().width
    bg:setScaleX(-scale)
    bg:setPosition(cc.p(nodeSize.width, 0))
    -- bg:setFlipX(true)
    baseNode:addChild(bg)
    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 15, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(nodeSize.width-5, 2))
    numLabel:setAnchorPoint(cc.p(1, 0))
    numLabel:setTag(4)
    baseNode:addChild(numLabel)
    LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, 60, nil, numLabel, nil, true)
    --baseNode:setScale(0.84)
    local headBG2 = CCLoadSprite:createSprite("BG_zhuangbeiwaikuang.png")
    headBG2:setScale(0.65)
    headBG2:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(headBG2)
    if GreenServerNewBpController:isGiftBuy() then
        local spDuigou = CCLoadSprite:createSprite("ICON_duihao.png")
        baseNode:addChild(spDuigou)
        spDuigou:setPosition(30, 30)
        local color = cc.LayerColor:create()
        color:setOpacity(100)
        color:setColor(cc.c3b(0, 0, 0))
        color:setContentSize(cc.size(60, 60))
        baseNode:addChild(color)
    end
    return baseNode
end


function GreenServerNewBpView:getReward()
    local levelData = GreenServerNewBpController:getLevelInfo()
    local list = {}
    for i, v in ipairs(levelData) do
        local rewards1 = GlobalData:call("getCachedRewardData", v.freeReward)
        if not rewards1 then
           table.insert(list, v.freeReward)
        end
        local rewards2 = GlobalData:call("getCachedRewardData", v.payReward)
        if not rewards2 then
           table.insert(list, v.payReward)
        end
    end
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    end
end

function GreenServerNewBpView:refreshUI()
    self.m_giftId = GreenServerNewBpController:getGiftId()
    self.m_giftData = LiBaoController.getInstance():getGoldExchangeItemById(self.m_giftId)

    self:initGiftList()

    local levelData = GreenServerNewBpController:getLevelInfo()
    self.m_levelData = levelData
    self.m_curLevel = FunBuildController:call("getMainCityLv")
    if self.m_curLevel == 30 then
        self.m_curLevel = self.m_curLevel + FunBuildController:call("getMainCityHonorLv")
    end

    self.ui.m_level:setString("Lv."..tostring(self.m_curLevel))
    
    local canGetReward = self:checkCanGetRewardAll()
    self.ui.m_getAllBtn:setEnabled(canGetReward)
    self.ui.m_getNode:setVisible(true)
    
    self.ui:setTableViewDataSource("m_tableView", levelData)

    if not self.m_hasScrollToFirst then
        self:scrollToNotRewardCell()
        self.m_hasScrollToFirst = true
    end

    if GreenServerNewBpController:isGiftBuy() then
        --CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn, getLang("169108"))
        self.ui.m_price:setString(getLang("169108"))
        if self.m_payButton then 
            self.m_payButton:setString(getLang("169108"), false)
        end 
        self.ui.m_buyBtn:setEnabled(false)
        self.ui.m_discountNode:setVisible(false)
        local spBox = CCLoadSprite:call("getSF", "jijin_icon_baoxiang2.png")
        if spBox then
            self.ui.m_box:setSpriteFrame(spBox)
        end
        self.ui.m_box:setVisible(true)
        self:showBoxSpine(false)
        self.ui.m_lockSp:setVisible(false)
    else
        local newPrice = LuaController:call("getDollarString", self.m_giftData.dollar, self.m_giftData.product_id)
        --CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn, newPrice)
        self.ui.m_price:setString(newPrice)

        if self.m_payButton then 
            local bullionPrice = math.ceil(tonumber( self.m_giftData.dollar or 0))
            self.m_payButton:setString(bullionPrice)
        end 

        self.ui.m_buyBtn:setEnabled(true)
        self.ui.m_discountNode:setVisible(true)
        local spBox = CCLoadSprite:call("getSF", "jijin_icon_baoxiang1.png")
        if spBox then
            self.ui.m_box:setSpriteFrame(spBox)
        end
        self.ui.m_box:setVisible(false)
        self:showBoxSpine(true)
        self.ui.m_discount:setString(tostring(self.m_giftData.percent).."%")   
        self.ui.m_lockSp:setVisible(true)
        self.ui.m_lockSp:setPositionX(self.ui.m_buyTitle:getPositionX() + self.ui.m_buyTitle:getContentSize().width + 10)
    end
end

function GreenServerNewBpView:showBoxSpine(bShow)
    if not self.m_spine then
        self.m_spine = utils.createSpine("GreenServerNewBpBox", "animation")
        if self.m_spine then
            self.ui.m_box:getParent():addChild(self.m_spine)
            self.m_spine:setPosition(self.ui.m_box:getPosition())
            self.m_spine:setLocalZOrder(-1)
        end
    end
    self.m_spine:setVisible(bShow)
end

function GreenServerNewBpView:checkCanGetRewardAll()
    if not GreenServerNewBpController:checkBPOneClick() then 
        return false
    end
    for i = 1, #self.m_levelData do
        local info = self.m_levelData[i]
        local level = tonumber(info.level) 
        local receivesArr = GreenServerNewBpController:getRewardStateByLevel(level)
        for index, rewardState in ipairs(receivesArr) do
            if rewardState == GreenServerNewBpController.RewardStateDefine.Yes then
                return true
            end  
        end
    end
    return false
end

function GreenServerNewBpView:playTBAction(startY,endY,tableview)
    local time = math.abs( startY - endY ) * 1/1000
    local action =  cc.ActionFloat:create(time,startY,endY,function ( pro )
        tableview:setContentOffset(ccp(0,pro))
	end)
	tableview:stopAllActions()
	tableview:runAction(action)
end

function GreenServerNewBpView:onClickTip()
    local tbl = {}
    local name = GreenServerNewBpController:getObjName()
    tbl.title = name
    tbl.info = GreenServerNewBpController:getActDesc()
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(tbl)
    PopupViewController:addPopupView(view)
end

function GreenServerNewBpView:onGetAllClick()
    self.ui.m_getAllBtn:setEnabled(false)
    GreenServerNewBpController:reqTaskReward(-1)
end

function GreenServerNewBpView:onClickBuy()
    -- self.ui.m_buyBtn:setEnabled(false)
    -- LiBaoController.getInstance():callPayment(self.m_giftId)
    if not GreenServerNewBpController:isGiftBuy() then
        local view = Drequire("game.GreenServerNewBp.GreenServerNewBpShowPayView"):create()
        PopupViewController:addPopupView(view)
    end
end

function GreenServerNewBpView:paySuccess(ref)
	local id = ref and ref:getCString()
	if id and id == self.m_giftId then
        GreenServerNewBpController:reqUIData()
	end
end

function GreenServerNewBpView:onClickBox()
    if not GreenServerNewBpController:isGiftBuy() then
        local view = Drequire("game.GreenServerNewBp.GreenServerNewBpShowPayView"):create()
        PopupViewController:addPopupView(view)
    end
end

function GreenServerNewBpView:scrollToNotRewardCell()
    local tableView = self.ui.m_tableView
    if not tableView or not self.m_levelData then
        return
    end

    local firstNotFinishedIdx = -1
    for i, info in ipairs(self.m_levelData) do
        local level = tonumber(info.level)
        local receivesArr = GreenServerNewBpController:getRewardStateByLevel(level)
        for index, rewardState in ipairs(receivesArr) do
            if rewardState == GreenServerNewBpController.RewardStateDefine.Yes then
                firstNotFinishedIdx = i - 1
                break
            end
        end
        if firstNotFinishedIdx ~= -1 then
            break
        end
    end

    if firstNotFinishedIdx >= 0 then
        local minY = tableView:getViewSize().height - tableView:getContentSize().height
        local cellHeight = 150
        local endY = minY + firstNotFinishedIdx * cellHeight
        endY = math.max(endY, minY)
        local startY = tableView:getContentOffset().y
        self:playTBAction(startY, endY, tableView)
    end
end

return GreenServerNewBpView