-- 怀旧服新成长基金
local GreenServerBp2026View = class("GreenServerBp2026View", cc.Node)

local GreenServerBp2026Controller = require("game.GreenServerNewBp.GreenServerBp2026Controller").getInstance()

function GreenServerBp2026View:create(id, viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NABP_face")
    CCLoadSprite:call("loadDynamicResourceByName", "GreenServerNewBp_face")
    CCLoadSprite:call("loadDynamicResourceByName", "GreenServer2026Bp_face")
    local view = GreenServerBp2026View.new()
    Drequire("game.GreenServerNewBp.GreenServerBp2026View_ui"):create(view, 1, viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function GreenServerBp2026View:onEnter()
    GreenServerBp2026Controller:reqUIData()
    gNotifierCenter:listen("GreenServerBp2026View_refresh", self.refreshUI, self)
    registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshUI, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.buyLevel, "MsgGreenServerBp2026BuyLevel")
   
   --GreenServerBp2026Controller:saveRedPoint()
end

function GreenServerBp2026View:onExit()
	gNotifierCenter:ignore("GreenServerBp2026View_refresh", self.refreshUI, self)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    unregisterScriptObserver(self, "MsgGreenServerBp2026BuyLevel")

    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

function GreenServerBp2026View:initView()
    self:getReward()

    self.m_activityId = GreenServerBp2026Controller:getActivityId()

    self.m_levelData = {}

    --self:refreshUI()

    local desc = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "desc"))
    self.ui.m_des:setString(_lang_1("9461722", ""))
    self.ui.m_lblBuyLv:setString(getLang("52689937"))
    self.ui.m_level:setString(getLang("500113"))
    self.ui.m_pLevelUpProgress = tolua.cast(self.ui.m_pLevelUpProgress, "cc.ProgressTimer")
    self.ui.m_pLevelUpProgress:setPercentage(0)

    return true
end

function GreenServerBp2026View:createItemNode(itemData)
    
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
    if GreenServerBp2026Controller:isGiftBuy() then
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


function GreenServerBp2026View:getReward()
    local levelData = GreenServerBp2026Controller:getLevelInfo()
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

function GreenServerBp2026View:refreshUI(params)
    self.m_giftId = GreenServerBp2026Controller:getGiftId()
    self.m_giftData = LiBaoController.getInstance():getGoldExchangeItemById(self.m_giftId)

    local levelData = GreenServerBp2026Controller:getLevelInfo()
    self.m_levelData = levelData
    self:updateLevelUpProgress()
    self:updateBuyLevelButtonState(levelData)
    
    local canGetReward = self:checkCanGetRewardAll()
    self:updateGetNodeAndTableView(canGetReward)
    
    self:updateCellCurLevel(levelData)
    self.ui:setTableViewDataSource("m_tableView", levelData)

    local needScrollToNotRewardCell = type(params) == "table" and params.scrollToNotRewardCell == true
    if not self.m_hasScrollToFirst or self.m_scrollToRewardAfterBuyLevel or needScrollToNotRewardCell then
        self:scrollToNotRewardCell()
        self.m_hasScrollToFirst = true
        self.m_scrollToRewardAfterBuyLevel = false
    end

    if GreenServerBp2026Controller:isGiftBuy() then
        if self.ui.m_discountNode then
            self.ui.m_discountNode:setVisible(false)
        end
        local spBox = CCLoadSprite:call("getSF", "jijin_icon_baoxiang2.png")
        if spBox then
            self.ui.m_box:setSpriteFrame(spBox)
        end
        self.ui.m_box:setVisible(true)
        self:showBoxSpine(false)
        self.ui.m_lockSp:setVisible(false)
    else
        local hasGiftData = self.m_giftData ~= nil
        if self.ui.m_discountNode then
            self.ui.m_discountNode:setVisible(hasGiftData)
        end
        local spBox = CCLoadSprite:call("getSF", "jijin_icon_baoxiang1.png")
        if spBox then
            self.ui.m_box:setSpriteFrame(spBox)
        end
        self.ui.m_box:setVisible(false)
        self:showBoxSpine(true)
        if self.ui.m_discount then
            self.ui.m_discount:setString(tostring(hasGiftData and self.m_giftData.percent or 0).."%")
        end
        self.ui.m_lockSp:setVisible(true)
        self.ui.m_lockSp:setPositionX(self.ui.m_buyTitle:getPositionX() + self.ui.m_buyTitle:getContentSize().width + 10)
    end

    -- 剩余时间
    self.v_endTime = GreenServerBp2026Controller:getEndTime()
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        local view = self
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) view:updateStamp() end, 1, false)
    end
end

function GreenServerBp2026View:updateLevelUpProgress()
    local ctrl = GreenServerBp2026Controller
    self.m_curLevel = ctrl.m_curLevel or 0
    self.ui.m_pLevelLabel:setString("Lv."..tostring(self.m_curLevel))

    if self.ui.m_pLevelUpProgress then
        self.ui.m_pLevelUpProgress:setPercentage(ctrl.m_bpPercent or 0)
    end
    if self.ui.m_pProgressLabel then
        if ctrl.m_bpIsMax then
            self.ui.m_pProgressLabel:setString("Max")
        else
            self.ui.m_pProgressLabel:setString(string.format("%d/%d", ctrl.m_bpProgressPoints or 0, ctrl.m_bpNeedPoints or 0))
        end
    end
end

function GreenServerBp2026View:updateBuyLevelButtonState(levelData)
    if not self.ui.m_btnBuyLv then
        return
    end

    if not CCCommonUtilsForLua:isFunOpenByKey("build_bp_2026_fun_buy_exp") then
        self.ui.m_btnBuyLv:setVisible(false)
        self.ui.m_btnBuyLv:setEnabled(false)
        self.ui.m_lblBuyLv:setVisible(false)
        return
    end

    self.ui.m_lblBuyLv:setVisible(true)
    self.ui.m_btnBuyLv:setVisible(true)
    local maxLevel = 0
    for i, info in ipairs(levelData or {}) do
        maxLevel = math.max(maxLevel, tonumber(info.level) or i)
    end

    if maxLevel > 0 and (tonumber(self.m_curLevel) or 0) >= maxLevel then
        self.ui.m_btnBuyLv:setEnabled(false)
    else
        self.ui.m_btnBuyLv:setEnabled(true)
    end
end

function GreenServerBp2026View:updateCellCurLevel(levelData)
    if not levelData then
        return
    end
    for i, info in ipairs(levelData) do
        info.curLevel = self.m_curLevel
    end
end

function GreenServerBp2026View:updateGetNodeAndTableView(canGetReward)
    if self.ui.m_getAllBtn then
        self.ui.m_getAllBtn:setEnabled(canGetReward)
    end
    if self.ui.m_getNode then
        self.ui.m_getNode:setVisible(canGetReward)
    end

    local tableView = self.ui.m_tableView
    if not tableView then
        return
    end

    if not self.m_originTableViewSize then
        local viewSize = tableView:getViewSize()
        self.m_originTableViewSize = cc.size(viewSize.width, viewSize.height)
        self.m_originTableViewPos = cc.p(tableView:getPositionX(), tableView:getPositionY())
    end

    local addHeight = 0
    if not canGetReward and self.ui.m_getNode then
        addHeight = self.ui.m_getNode:getContentSize().height
        if addHeight <= 0 then
            addHeight = 100
        end
    end

    tableView:setViewSize(cc.size(self.m_originTableViewSize.width, self.m_originTableViewSize.height + addHeight))
    tableView:setPosition(cc.p(self.m_originTableViewPos.x, self.m_originTableViewPos.y - addHeight))
end

function GreenServerBp2026View:showBoxSpine(bShow)
    if not self.m_spine then
        self.m_spine = utils.createSpine("GreenServerNewBpBox", "animation")
        if self.m_spine then
            self.ui.m_box:getParent():addChild(self.m_spine)
            self.m_spine:setPosition(self.ui.m_box:getPosition())
            self.m_spine:setLocalZOrder(-1)
        end
    end
    if self.m_spine then
        self.m_spine:setVisible(bShow)
    end
end

function GreenServerBp2026View:checkCanGetRewardAll()
    if not GreenServerBp2026Controller:checkBPOneClick() then 
        return false
    end
    for i = 1, #self.m_levelData do
        local info = self.m_levelData[i]
        local level = tonumber(info.level) 
        local receivesArr = GreenServerBp2026Controller:getRewardStateByLevel(level)
        for index, rewardState in ipairs(receivesArr) do
            if rewardState == GreenServerBp2026Controller.RewardStateDefine.Yes then
                return true
            end  
        end
    end
    return false
end

function GreenServerBp2026View:playTBAction(startY,endY,tableview)
    local time = math.abs( startY - endY ) * 1/1000
    local action =  cc.ActionFloat:create(time,startY,endY,function ( pro )
        tableview:setContentOffset(ccp(0,pro))
	end)
	tableview:stopAllActions()
	tableview:runAction(action)
end

function GreenServerBp2026View:onClickTip()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local tbl = {}
    local name = GreenServerBp2026Controller:getObjName()
    tbl.title = name
    tbl.info = GreenServerBp2026Controller:getActDesc()
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(tbl)
    PopupViewController:addPopupView(view)
end

function GreenServerBp2026View:onGetAllClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_getAllBtn:setEnabled(false)
    GreenServerBp2026Controller:reqTaskReward(-1)
end

function GreenServerBp2026View:onClickBuy()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- LiBaoController.getInstance():callPayment(self.m_giftId)
    if not GreenServerBp2026Controller:isGiftBuy() then
        local view = Drequire("game.GreenServerNewBp.GreenServerBp2026ShowPayView"):create()
        if view then
            PopupViewController:addPopupView(view)
        end
    end
end

function GreenServerBp2026View:onBtnBuyLevelClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if not CCCommonUtilsForLua:isFunOpenByKey("build_bp_2026_fun_buy_exp") then
        return
    end

    local sourceLevelData = self.m_levelData or GreenServerBp2026Controller:getLevelInfo() or {}
    local levelInfo = {}
    local maxLevel = 0
    for i = 1, #sourceLevelData do
        local info = sourceLevelData[i] or {}
        local level = tonumber(info.level) or i
        maxLevel = math.max(maxLevel, level)
        levelInfo[level] = info
        levelInfo[level].need_gold = GreenServerBp2026Controller:getBuyLevelGold(info, level)
    end

    if maxLevel == 0 then
        maxLevel = 5
        for level = 1, maxLevel do
            levelInfo[level] = {
                need_gold = level * 100,
                freeReward = "45055229",
                payReward = "45055243",
            }
        end
    end

    local curLevel = self.m_curLevel or FunBuildController:call("getMainCityLv")
    curLevel = math.min(curLevel, maxLevel)
    if curLevel >= maxLevel then
        return
    end

    local params = {
        maxLevel = maxLevel,
        curLevel = curLevel,
        levelInfo = levelInfo,
        unlockBP1 = GreenServerBp2026Controller:isGiftBuy(),
        moneyIcon = "ui_gold.png",
    }
    local view = Drequire("game.GreenServerNewBp.GreenServerBp2026BuyLevelView"):create(params)
    PopupViewController:addPopupView(view)
end

function GreenServerBp2026View:buyLevel(param)
    if not param then
        return
    end
    local level = tolua.cast(param, "CCInteger"):getValue()
    self.m_scrollToRewardAfterBuyLevel = true
    GreenServerBp2026Controller:reqBuyLevel(level)
end

function GreenServerBp2026View:onAddExpClicked()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local params = {}
    local funOn = GreenServerBp2026Controller:getJumpType()
    if funOn == "1" then
        params.firstViewKey = "integrateDailyActive"
    else
        params.firstViewKey = "integrateDailyActive2025"
    end
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
    PopupViewController:addPopupInView(view)
end

function GreenServerBp2026View:paySuccess(ref)
	local id = ref and ref:getCString()
	if id and id == self.m_giftId then
        GreenServerBp2026Controller:reqUIData()
	end
end

function GreenServerBp2026View:onClickBox()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if not GreenServerBp2026Controller:isGiftBuy() then
        local view = Drequire("game.GreenServerNewBp.GreenServerBp2026ShowPayView"):create()
        if view then
            PopupViewController:addPopupView(view)
        end
    end
end

function GreenServerBp2026View:scrollToNotRewardCell()
    local tableView = self.ui.m_tableView
    if not tableView or not self.m_levelData then
        return
    end

    local targetIdx = -1
    for i, info in ipairs(self.m_levelData) do
        local level = tonumber(info.level)
        local receivesArr = GreenServerBp2026Controller:getRewardStateByLevel(level)
        for index, rewardState in ipairs(receivesArr) do
            if rewardState == GreenServerBp2026Controller.RewardStateDefine.Yes then
                targetIdx = i - 1
                break
            end
        end
        if targetIdx ~= -1 then
            break
        end
    end

    if targetIdx < 0 then
        local curLevel = tonumber(self.m_curLevel) or 0
        for i, info in ipairs(self.m_levelData) do
            if (tonumber(info.level) or 0) > curLevel then
                targetIdx = i - 1
                break
            end
        end
    end

    if targetIdx >= 0 then
        local minY = math.min(tableView:getViewSize().height - tableView:getContentSize().height, 0)
        local cellHeight = 150
        local endY = minY + targetIdx * cellHeight
        endY = math.max(math.min(endY, 0), minY)
        tableView:stopAllActions()
        tableView:setContentOffset(ccp(0, endY))
    end
end

function GreenServerBp2026View:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        self.ui.m_des:setString(getLang("9461722")..format_time(_time))
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

return GreenServerBp2026View