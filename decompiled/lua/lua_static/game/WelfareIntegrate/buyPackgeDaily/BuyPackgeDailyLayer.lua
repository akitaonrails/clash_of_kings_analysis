-- @Author:fenghaibin 
-- @Date: 2019-12-25
-- @Description: 日进斗金主页面
local BuyPackgeDailyLayer = class("BuyPackgeDailyLayer", function() return cc.Layer:create() end, utils.getAutoManageClass())

function BuyPackgeDailyLayer:create(_actID)
    local view = BuyPackgeDailyLayer.new()
    Drequire("game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyLayer_ui"):create(view, 0)
    view.ctl = require("game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyMgr").getInstance(_actID)
    view:initParticle()
    view:refreshView()
    return view
end

function BuyPackgeDailyLayer:initParticle( )
    self.ui.m_particle:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    local particles={"richangfulibaoxiang3_star","richangfulibaoxiang3fx4"}
    for k,v in pairs(particles) do
        local particle = ParticleController:call("createParticleForLua", plistPath..v..".plist")
        if particle then 
            self.ui.m_particle:addChild(particle)
        end
    end
end

function BuyPackgeDailyLayer:refreshView()
    self:pushUpdateTipCountMsg()
    self.ctl:initLocalData()
    self.nowLevel = tonumber(self.ctl.m_data.myLevel)
    self.maxLevel = tonumber(self.ctl.m_data.maxLevel)

    local dialogTbl = {"9461275","9461276","9461277","9461278","9461279",}
    local maxLevelData = self.ctl:getLocalDataByLevel(self.ctl.m_data.maxLevel)
    self.ui.m_buyOverTxt:setVisible( false )
    if self.nowLevel <= self.maxLevel then
        local nowLevelData = self.ctl:getLocalDataByLevel(self.ctl.m_data.myLevel)
        local cntLevel = self.maxLevel - self.nowLevel
        self.ui.m_buyPackgeDes:setString(getLang("9461262", cntLevel, maxLevelData.discount))
        if self.nowLevel == self.maxLevel then
            self.ui.m_buyPackgeDes:setString(getLang("9461265", maxLevelData.discount))
            self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", "BuyPackgeDaily_BG2.png"))
        end
        self.ui.m_discountTxt:setString(getLang("9461264",nowLevelData.discount))

        local exchangeData = self.ctl:getExchangeDataByLevel(self.ctl.m_data.myLevel)
        -- utils.dump( exchangeData, "BuyPackgeDailyLayer:refreshView" )
        if not table.isNilOrEmpty( exchangeData ) then
            self.exchangeId = exchangeData.exchangeId
            local itemData = LiBaoController.getInstance():getGoldExchangeItemById(self.exchangeId)
            local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)  -- 支付价格
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, newPrice)
        end
        self.ui.m_headText:setString(getLang(dialogTbl[self.nowLevel+1]))
    else
        self.ui.m_buyLeftTimeNode:setVisible( false )
        self.ui.m_topBuyDesNode:setVisible( false )
        self.ui.m_bottomDesNode:setVisible( false )
        self.ui.m_btnBuy:setVisible( false )
        self.ui.m_buyOverTxt:setVisible( true )
        self.ui.m_discountTxt:setString(getLang("9461264",maxLevelData.discount))
        self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", "BuyPackgeDaily_BG2.png"))
        self.ui.m_headText:setString(getLang(dialogTbl[self.maxLevel+1]))
    end

    self:update()
end

function BuyPackgeDailyLayer:refreshCell(info, idx)
    self:refreshView()
end

-- 购买后刷新
function BuyPackgeDailyLayer:refreshIAP(ref)
    self.ctl:reqData()
end

function BuyPackgeDailyLayer:onEnter()
    registerScriptObserver(self, self.refreshIAP, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshView, "BuyPackgeDailyLayer_refresh")
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function BuyPackgeDailyLayer:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "BuyPackgeDailyLayer_refresh")
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function BuyPackgeDailyLayer:update( dt )
    local nowtime = getWorldTime()
    if not self.ctl.endTime then 
    	return 
    end

    local endtime = self.ctl.endTime
    local actLeftTime = format_time(endtime - nowtime)
    self.ui.m_timeActTxt:setString(getLang("4249502",actLeftTime))

    nowtime = getTimeStamp()
    local nextFreeTime = tonumber(self.ctl.m_data.nextFreeTime) / 1000
    if nextFreeTime > nowtime then
        -- self.isCanGetFree = false
        self.ui.m_freeBoxOpen:setVisible( true )
        self.ui.m_freeBoxClosed:setVisible( false )
        self.ui.m_particle:setVisible( false )
        self.ui.m_FreeBoxBtn:setEnabled( false )
        self.ui.m_pLabelGetFree:setString(getLang("101312"))
        -- local leftTime = format_time(nextFreeTime - nowtime)
        -- self.ui.m_pLabelGetFree:setString(leftTime)
    else
        -- self.isCanGetFree = true
        self.ui.m_freeBoxOpen:setVisible( false )
        self.ui.m_freeBoxClosed:setVisible( true )
        self.ui.m_particle:setVisible( true )
        self.ui.m_FreeBoxBtn:setEnabled( true )
        self.ui.m_pLabelGetFree:setString(getLang("137702"))
    end

    if self.nowLevel > self.maxLevel then
        return
    end

    local nextBuyTime = tonumber(self.ctl.m_data.nextBuyTime) / 1000
    if nextBuyTime > nowtime then
        -- self.isCanBuyPackge = false
        local leftTime = format_time(nextBuyTime - nowtime)
        self.ui.m_timeBuyLabel:setString(leftTime)
        self.ui.m_buyLeftTimeNode:setVisible( true )
        self.ui.m_topBuyDesNode:setVisible( true )
        self.ui.m_btnBuy:setEnabled( false )
    else
        -- self.isCanBuyPackge = true
        self.ui.m_buyLeftTimeNode:setVisible( false )
        self.ui.m_topBuyDesNode:setVisible( false )
        self.ui.m_btnBuy:setEnabled( true )
    end
end

function BuyPackgeDailyLayer:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateBuyPackgeDaily"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

-- 点击购买
function BuyPackgeDailyLayer:onClickBtnBuy( )
    if string.isNilOrEmpty( self.exchangeId ) then 
        return 
    end
    LiBaoController.getInstance():callPayment(self.exchangeId)
end

function BuyPackgeDailyLayer:onFreeBoxBtn( )
	self.ctl:reqFreeGift()
end

function BuyPackgeDailyLayer:onBtnBoxPreview( )
    local exchangeList = {}
    if self.nowLevel > self.maxLevel then
        local exchangeData = self.ctl:getExchangeDataByLevel(self.ctl.m_data.maxLevel)
        table.insert(exchangeList, exchangeData) 
    else
        local exchangeData = self.ctl:getExchangeDataByLevel(self.ctl.m_data.myLevel)
        table.insert(exchangeList, exchangeData) 
    end
    local view = Drequire("game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyPreview"):create(exchangeList)
    PopupViewController:addPopupView(view)
end

function BuyPackgeDailyLayer:onBtnPreview( )
    local exchangeData = self.ctl.m_data.configArray
    -- utils.dump( exchangeData, "BuyPackgeDailyPreview:onBtnPreview" )
    local view = Drequire("game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyPreview"):create(exchangeData)
    PopupViewController:addPopupView(view)
end

function BuyPackgeDailyLayer:onShowDesBtn()
    local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461263")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return BuyPackgeDailyLayer