

local AuctionHouseView = class("AuctionHouseView", PopupBaseView,
    utils.getExtendClass("adaptXSBottomClass")
    )
AuctionHouseView.__index =  AuctionHouseView

function AuctionHouseView:create()
 local view = AuctionHouseView.new()
    Drequire("game.CommonPopup.AuctionHouse.AuctionHouseView_ui"):create(view, 4)
    if view:initView() then
        return view
    end
    return false
end

function AuctionHouseView:initView()
	-- dump("AuctionHouseView:initView+++")
    self.timeCount = 0
    self:setTitleName(getLang("9440888"))
    self.ui.m_pLabelBackMoney:setString(getLang("9440931"))
    self.ui.m_pLabelBackMoneyCount:setString("0")
    self.ui.m_pNodeIcon:removeAllChildren()
    self.ui.m_pLabelNotice:setVisible(false)
    self.ui.m_pLabelNotice:setString(getLang("9441233"))
    self.ui.m_pNodeSupItem:setVisible(false)
    self.ui.m_pNodetable4:setVisible(false)
    
    -- 设置半透明层位置
    self:call("setModelLayerPosition", self.ui.m_baseNode:getPosition())

    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local iconName = "AuctionHouseBg.png"
    local spr = nil
    local icon = CCLoadSprite:call("getSF", iconName)
    if icon ~= nil then 
        spr = CCLoadSprite:call("createSprite",iconName)
    else
        -- dump("error:auction house bg icon is not found+++ "..iconName)
        spr = CCLoadSprite:call("createSprite","banner.png")
    end
    self.ui.m_pNodeIcon:addChild(spr)

    self.isAuction4FunOpen = CCCommonUtilsForLua:isFunOpenByKey("auction_4")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang("9440881"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnPersonalRecord, getLang("9440885"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAcutionRecord, getLang("9440884"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAcutionHonor, getLang("137401")) -- 137401=成就

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab1, getLang("139509")) -- 139509=资源
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab2, getLang("151435")) -- 151435=加速
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab3, getLang("176017")) -- 176017=增益
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab4, getLang("176018")) -- 176018=其他
    
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)

    
    if CCCommonUtilsForLua:isFunOpenByKey("auction_3") then
        self.ui.m_pNodeTabBtn:setVisible(true)
        self.ui.m_pNodetable1:setVisible(true)
        self.ui.m_pNodetable:setVisible(false)

        self.ui.m_btnAcutionHonor:setVisible(true)
        self.ui.m_btnAcutionRecord:setPositionX(320)
        self.ui.m_btnPersonalRecord:setPositionX(515)

        self:setTag(AuctionType.RES)

        self.ui.m_pNodetable1:setVisible(not self.isAuction4FunOpen)
        self.ui.m_pNodeSupItem:setVisible(self.isAuction4FunOpen)
        self.ui.m_pNodetable4:setVisible(self.isAuction4FunOpen)
        if self.isAuction4FunOpen then 
            local y = self.ui.m_pNodetable4:getPositionY() + 35
            self.ui.m_pNodeTabBtn:setPositionY(y)
        end
    else
        self.ui.m_pNodeTabBtn:setVisible(false)
        self.ui.m_pNodetable1:setVisible(false)
        self.ui.m_pNodetable:setVisible(true)

        self.ui.m_btnAcutionHonor:setVisible(false)
    end

    local ano = AuctionHouseController:getAnonmous()
    if ano and ano ~= 0 then 
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAnomous, getLang("9440887"))
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAnomous, getLang("9440886"))
    end
    self:updateGlobalAucCell()

    self:adaptForXS({{node=self.ui.m_btnPersonalRecord,offy=Cocos_iPhoneXBottomSpace},
                {node=self.ui.m_btnAcutionRecord,offy=Cocos_iPhoneXBottomSpace},
                {node=self.ui.m_btnAcutionHonor,offy=Cocos_iPhoneXBottomSpace},
                {node=self.ui.m_pSprite91,offy=Cocos_iPhoneXBottomSpace},},
        {{node=self.ui.m_pScale9Sprite78,addH=Cocos_iPhoneXBottomSpace}})

    self.m_switchIdx = 1
    self.ui.m_switchLabel1:setString(getLang("9900432"))
    self.ui.m_switchLabel2:setString(getLang("9900434"))
    self.ui.m_titleTxt:setString(getLang("9440888"))
    local diamondCurrency = utils.getExtendClass('diamondCurrency',true):create(AuctionHouseController:getDiamondChangeEvent())
    self.ui.m_currencyNode:addChild(diamondCurrency)
    --打开界面打点
    local now = getWorldTime()
    return true
end

function AuctionHouseView:onEnter()
    -- dump("AuctionHouseView:onEnter+++") 
    UIComponent:call("showPopupView", 4)
    registerScriptObserver(self, self.onGetAuctionViewDataBack, AuctionGetViewDataBack)
    registerScriptObserver(self, self.onAuctionGivePriceDataBack, AuctionGivePriceDataBack)
    registerScriptObserver(self, self.onAuctionAddPriceDataBack, AuctionAddPriceDataBack)
    registerScriptObserver(self, self.onAuctionWithdrawDataBack, AuctionWithdrawDataBack)
    registerScriptObserver(self, self.onAuctionListViewDataChanged, AuctionListViewDataChanged)
    registerScriptObserver(self, self.onAuctionAckGrivePriceNow, AuctionAckGrivePriceNow)

    if self.isAuction4FunOpen then
        registerScriptObserver(self, self.onGlobalAuctionDataIsChanged, GlobalAuctionDataIsChangedMsg)
        self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
        self:update(0)
    end

    self:refrehView()
end

function AuctionHouseView:onExit()
    unregisterScriptObserver(self, AuctionGetViewDataBack)
    unregisterScriptObserver(self, AuctionGivePriceDataBack)
    unregisterScriptObserver(self, AuctionAddPriceDataBack)
    unregisterScriptObserver(self, AuctionWithdrawDataBack)
    unregisterScriptObserver(self, AuctionListViewDataChanged)
    unregisterScriptObserver(self, AuctionAckGrivePriceNow)
    if self.isAuction4FunOpen then 
        unregisterScriptObserver(self, GlobalAuctionDataIsChangedMsg)
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
    CCSafeNotificationCenter:postNotification(AuctionViewOnExit)
end

function AuctionHouseView:refrehView()
    if self.m_switchIdx == 1 then
        self:setTag(AuctionType.OTHER)
    end
	self.ui.m_switchBtn1:setHighlighted(self.m_switchIdx == 1)
    self.ui.m_switchBtn2:setHighlighted(self.m_switchIdx == 2)
    self.ui.m_titleNode:setVisible(self.m_switchIdx == 1)
    UIComponent:call("showPopupView",self.m_switchIdx == 1 and 1 or 4)
    local itemType = AuctionHouseController:getCurType(self.m_switchIdx)
    local sf = AuctionHouseController:getCurIcon(itemType)
    self.ui.m_refundIcon:setSpriteFrame(sf)
    self.ui.m_pSpriteGlobalCurPrice:setSpriteFrame(sf)
    self.ui.m_pSpriteGlobalAddPrice:setSpriteFrame(sf)
end

function AuctionHouseView:onTouchBegan(x, y)
    return true
end

function AuctionHouseView:onTouchMoved(x, y)
end

function AuctionHouseView:onTouchEnded(x, y)
end

function AuctionHouseView:onGlobalAuctionDataIsChanged()
    dump("AuctionHouseView:onGlobalAuctionDataIsChanged+++")
    self:updateGlobalAucCell()
end

function AuctionHouseView:update(dt)
    local itemType = AuctionHouseController:getCurType(self.m_switchIdx)
    local info = AuctionHouseController:getGlobalAucInfo(itemType)
    if not info then 
        return
    end
    local curTime = GlobalData:call("getTimeStamp")
    local endTime = info.endTime/1000
    if endTime - curTime >= 0 then 
        local time = format_time( endTime - curTime)
        self.ui.m_pLabelTime:setString(time)
    else
        if self.timeCount and self.timeCount >= 60*3 then
            self.timeCount = 0
        else
            if self.timeCount == 0 then
                AuctionHouseController:pullAuctionHouseViewData(false)
            end
            self.timeCount = self.timeCount+1
        end
    end
end

function AuctionHouseView:updateGlobalAucCell()
    if not self.isAuction4FunOpen then 
        return
    end
    local isInActivity = AuctionHouseController:isInActivity()
    self.ui.m_pSpriteGlobalTimer:setVisible(isInActivity)
    self.ui.m_btnTakePrice:setVisible(isInActivity)
    self.ui.m_pLabelPrice:setVisible(isInActivity)
    self.ui.m_pLabelRaisePrice:setVisible(isInActivity)
    self.ui.m_pSpriteGlobalCurPrice:setVisible(isInActivity)
    self.ui.m_pSpriteGlobalAddPrice:setVisible(isInActivity)
    
    self.ui.m_labelGlobalAuc:setString(getLang("176363"))   --176363=全服竞拍
    self.ui.m_pLabelPrice:setString(getLang("176265"))      --176265=当前价格
    self.ui.m_pLabelRaisePrice:setString(getLang("9440883"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTakePrice, getLang("176264"))   --176264=竞价
    local itemType = AuctionHouseController:getCurType(self.m_switchIdx)
    local info = AuctionHouseController:getGlobalAucInfo(itemType)
    self.ui.m_pLabelTime:setVisible(not table.isNilOrEmpty(info))
    self.ui.m_pSpriteGlobalTimer:setVisible(not table.isNilOrEmpty(info))
    self.ui.m_pNodeItemIcon:removeAllChildren()
    if not info then 
        self.ui.m_pLabelPriceNum:setString("")
        self.ui.m_pLabelPriceNum:setString("")
        self.ui.m_pLabelRaisePriceNum:setString("")
        self.ui.m_labelNum:setString("")
        self.ui.m_pLabelItemName:setString("")
        self.ui.m_btnTakePrice:setEnabled(false)
        return
    end
    local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil, info.itemType)
    local rwdType = item_cp:getRewardType()
    local spr = LibaoCommonFunc.createRewardItemInfo(
        {type=rwdType or "7", value={id=tostring(info.itemId),num=tostring(info.num)} },
         self.ui.m_pNodeItemIcon, 100, nil, nil, true, true, nil)
    self.ui.m_pLabelPriceNum:setString(info.price)
    self.ui.m_pLabelRaisePriceNum:setString(info.add)
    self.ui.m_labelNum:setString(CC_CMDITOA(info.num))
    local name = CCCommonUtilsForLua:getPropById(tostring(info.itemId), "name")
    self.ui.m_pLabelItemName:setString(getLang(name))
    if info.selfAuctioned == "0" then 
        self.ui.m_btnTakePrice:setEnabled(true)
    else
        self.ui.m_btnTakePrice:setEnabled(false)
    end
    self:updateGoldInAcutionHouse()
end

--全服竞价
function AuctionHouseView:onGivePriceClicked()
    AuctionHouseController.curAuctionCellInfo = nil
    AuctionHouseController.curGlobalAuctionCellInfo = nil
    local itemType = AuctionHouseController:getCurType(self.m_switchIdx)
    local info = AuctionHouseController:getGlobalAucInfo(itemType)
    if not info then 
        return
    end
    if self:isAuctionTimeOver() then 
        LuaController:flyHint("", "", getLang("9440925")) 
        return
    end

    local minNum = 0
    local maxNum = 0
    local selectViewUseType = 0
    if itemType and itemType == "2" then
        selectViewUseType = 6
        local diamondInAuction = tonumber(AuctionHouseController:getDiamondCountInAuction())
        local item_cp = utils.getExtendClass("currencyComponent"):create(nil,itemType)
        local totalDiamond = item_cp:getNum() + diamondInAuction
        minNum = tonumber(info.add) + tonumber(info.price)
        maxNum = totalDiamond
        if maxNum < minNum then 
            LuaController:flyHint("", "", getLang("9900431")) --9900431=钻石不足
            -- local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
            -- PopupViewController:call("addPopupView", view)
            return
        end
    else
        selectViewUseType = 5
        local currencyInAuction = tonumber(AuctionHouseController:getGoldCountInAuction())  
        local totalGold = currencyInAuction + GlobalDataCtr.getPlayerGold()
        minNum = tonumber(info.add) + tonumber(info.price)
        maxNum = totalGold
        if maxNum < minNum then 
            LuaController:flyHint("", "", getLang("104912")) --104912=领主大人，您的金币不足，赶快去购买一些吧！
            return
        end
    end

    -- 176263=请输入您的竞拍加价！  
    -- 176264=竞价
    AuctionHouseController.curGlobalAuctionCellInfo = info 
    local NewToolNumSelectView = Drequire("game.CommonPopup.NewToolNumSelectView")
    local view = NewToolNumSelectView:create(nil, minNum, maxNum, nil, selectViewUseType, "176263" , "176264" , nil , AuctionAckGrivePriceNow , nil)
    local name = CCCommonUtilsForLua:getPropById(tostring(info.itemId), "name")
    view.auctionGoodsName = getLang(name)
    PopupViewController:addPopupView(view)
end

function AuctionHouseView:isAuctionTimeOver(  )
    local itemType = AuctionHouseController:getCurType(self.m_switchIdx)
    local info = AuctionHouseController:getGlobalAucInfo(itemType)
    if not table.isNilOrEmpty(info) then
        local curTime = GlobalData:call("getTimeStamp")
        local endTime = info.endTime/1000
        if endTime - curTime >= 0 then 
            return false
        end
    end
    return true
end

function AuctionHouseView:updateView()
    local currencyInAuction = 0
    if self.m_switchIdx == 1 then
        currencyInAuction = AuctionHouseController:getDiamondCountInAuction()
    else
        currencyInAuction = AuctionHouseController:getGoldCountInAuction()
    end
    self.ui.m_pLabelBackMoneyCount:setString(currencyInAuction)
    --self.ui:setTableViewDataSource("m_pTableView", AuctionHouseController:getAuctionHouseViewData())
    self:refreshTableView()
    self:updateGlobalAucCell()

    local enableBtn = AuctionHouseController:isInActivity()
    self.ui.m_btnAnomous:setEnabled(enableBtn)
    self.ui.m_btnAcutionRecord:setEnabled(enableBtn)
    self.ui.m_btnPersonalRecord:setEnabled(enableBtn)
    self.ui.m_pLabelNotice:setVisible(not enableBtn)
    self.ui.m_pNodeTabBtn:setVisible(enableBtn)
    self.ui.m_btnGet:setEnabled(currencyInAuction~="0") 
end

function AuctionHouseView:onGlobalAuctionAckGrivePriceNow( dict )
    if not dict then 
        return
    end
    local tbl = dictToLuaTable(dict)
    -- dump(tbl,"tbl2+++")
    -- dump(AuctionHouseController.curAuctionCellInfo,"cell info2+++")
    local myPrice = tbl.num --我的出价
    local uuid = AuctionHouseController.curGlobalAuctionCellInfo.uuid
    local price = tonumber(AuctionHouseController.curGlobalAuctionCellInfo.price) --当前价格
    local ano = AuctionHouseController:getAnonmous()
    AuctionHouseController:globalAuction(uuid, price, myPrice, ano)
    AuctionHouseController.curGlobalAuctionCellInfo = nil
end

function AuctionHouseView:onAuctionAckGrivePriceNow( dict )
    -- dump("AuctionHouseView:onAuctionAckGrivePriceNow+++")
    if self.isAuction4FunOpen and AuctionHouseController.curGlobalAuctionCellInfo then 
        self:onGlobalAuctionAckGrivePriceNow(dict)
        return
    end

    if not dict or not AuctionHouseController.curAuctionCellInfo then 
        return
    end
    local tbl = dictToLuaTable(dict)
    -- dump(tbl,"tbl+++")
    -- dump(AuctionHouseController.curAuctionCellInfo,"cell info+++")
    local myPrice = tbl.num --我的出价
    local uuid = AuctionHouseController.curAuctionCellInfo.uuid
    local price = tonumber(AuctionHouseController.curAuctionCellInfo.price) --当前价格
    local ano = AuctionHouseController:getAnonmous()
    AuctionHouseController:addPrice(uuid, price, myPrice-price, ano)
    AuctionHouseController.curAuctionCellInfo = nil
end

function AuctionHouseView:refreshTableView()
    local itemType = AuctionHouseController:getCurType(self.m_switchIdx)
    local data = AuctionHouseController:getAuctionHouseViewData()
    local showData = {}
    if CCCommonUtilsForLua:isFunOpenByKey("auction_3") then
        for i, v in pairs(data) do
            if tonumber(v.auctionType) == self.m_tag and v.currType == itemType then
                table.insert(showData, v)
            end
        end
        if self.isAuction4FunOpen then 
            self.ui:setTableViewDataSource("m_pTableView4", showData)
        else
            self.ui:setTableViewDataSource("m_pTableViewNew", showData)
        end
    else
        for i, v in pairs(data) do
            if v.currType == itemType then
                table.insert(showData, v)
            end
        end
        self.ui:setTableViewDataSource("m_pTableView", showData)
    end
end

function AuctionHouseView:onAuctionListViewDataChanged( )
    -- dump("AuctionHouseView:onAuctionListViewDataChanged+++")
    self:refreshTableView()
end

function AuctionHouseView:onGetAuctionViewDataBack( )
    -- dump("AuctionHouseView:onGetAuctionViewDataBack+++")
    self:updateView()
end

function AuctionHouseView:onAuctionGivePriceDataBack()
    -- dump("AuctionHouseView:onAuctionGivePriceDataBack+++")
    self:updateView()
end

function AuctionHouseView:onAuctionAddPriceDataBack(  )
    -- dump(allAuctionAddPriceCmdBackData, "AuctionHouseView:onAuctionAddPriceDataBack+++")
    self:updateView()
end

function AuctionHouseView:setTag(idx)
    self.m_tag = idx

    self.ui.m_btnTab1:setEnabled(idx ~= 1)
    self.ui.m_btnTab2:setEnabled(idx ~= 2)
    self.ui.m_btnTab3:setEnabled(idx ~= 3)
    self.ui.m_btnTab4:setEnabled(idx ~= 4)
end

function AuctionHouseView:onTabClick1(pSender, event)
    self:setTag(AuctionType.RES)
    self:refreshTableView()
end

function AuctionHouseView:onTabClick2(pSender, event)
    self:setTag(AuctionType.SPEED_UP)
    self:refreshTableView()
end

function AuctionHouseView:onTabClick3(pSender, event)
    self:setTag(AuctionType.GAIN)
    self:refreshTableView()
end

function AuctionHouseView:onTabClick4(pSender, event)
    self:setTag(AuctionType.OTHER)
    self:refreshTableView()
end

function AuctionHouseView:onAcutionHonorClicked(pSender, event)
    Drequire ("game.role.WallOfHonor")
    local openType = 0
    local view = WallOfHonor:create(openType)
    PopupViewController:call("addPopupInView", view)
end

function AuctionHouseView:updateGoldInAcutionHouse(  )
    local currencyInAuction = 0
    if self.m_switchIdx == 1 then
        currencyInAuction = AuctionHouseController:getDiamondCountInAuction()
    else
        currencyInAuction = AuctionHouseController:getGoldCountInAuction()
    end
    if not currencyInAuction then 
        return 
    end
    self.ui.m_pLabelBackMoneyCount:setString(currencyInAuction)
    self.ui.m_btnGet:setEnabled(currencyInAuction~="0")
end

function AuctionHouseView:onAuctionWithdrawDataBack(  )
    -- dump(allAuctionAddPriceCmdBackData, "AuctionHouseView:onAuctionWithdrawDataBack+++")
    self:updateGoldInAcutionHouse()
end

function AuctionHouseView:onHelpButtonClick()
    LuaController:call("showFAQ","45284")
end

function AuctionHouseView:onSupHelpButtonClick()
    local params = {}
    params.title = getLang("102271")
    params.info = self.m_switchIdx == 1 and getLang("9900433") or getLang("176364") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

--拍卖行交易纪录
function AuctionHouseView:onAcutionRecordClicked()
    local itemType = AuctionHouseController:getCurType(self.m_switchIdx)
    local viewClass = Drequire("game.CommonPopup.AuctionHouse.AuctionHouseRecordView")
    local view = viewClass:create(Auction_House_Record_All, itemType)
    PopupViewController:addPopupView(view)
end

--个人交易纪录
function AuctionHouseView:onPersonalRecordClicked()
    local itemType = AuctionHouseController:getCurType(self.m_switchIdx)
    local viewClass = Drequire("game.CommonPopup.AuctionHouse.AuctionHouseRecordView")
    local view = viewClass:create(Auction_House_Record_Personal, itemType)
    PopupViewController:addPopupView(view)
end

--领取
function AuctionHouseView:onBtnGetMoneyBackClicked()
    local currencyInAuc = 0
    if self.m_switchIdx == 1 then
        currencyInAuc = AuctionHouseController:getDiamondCountInAuction()
    else
        currencyInAuc = AuctionHouseController:getGoldCountInAuction()
    end
    if currencyInAuc==nil or currencyInAuc == "" or tonumber(currencyInAuc) == nil or tonumber(currencyInAuc) <= 0 then 
        LuaController:flyHint("", "", getLang("E000000"))
        return
    end
    local nNumInput = tonumber(currencyInAuc)
    AuctionHouseController:getMoneyBack(nNumInput, self.m_switchIdx)
end

--匿名拍卖
function AuctionHouseView:onBtnAnymousAuctionClicked()
    if AuctionHouseController:getAnonmous() == 0 then
        AuctionHouseController:setAnonmous(1)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAnomous, getLang("9440887"));
    else
        AuctionHouseController:setAnonmous(0)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAnomous, getLang("9440886"));
    end
end

function AuctionHouseView:onSwitch1Click( )
    self.m_switchIdx = 1
    self:refrehView()
    self:updateView()
end

function AuctionHouseView:onSwitch2Click( )
    self.m_switchIdx = 2
    self:refrehView()
    self:updateView()
end

return AuctionHouseView



