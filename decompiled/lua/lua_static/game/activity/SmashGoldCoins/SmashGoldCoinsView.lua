-- @Author:fenghaibin 
-- @Date: 2022-02-14
-- @Description: 砸金币活动 主页面

local SmashGoldCoinsView = class("SmashGoldCoinsView", PopupBaseView)
local SKIP_ANIM_SAVE_KEY = 'SmashGold_Skip_Anim'
function SmashGoldCoinsView:ctor()

    
  
    -- utils.getExtendClass( "Template_ui" ):create(self,"SmashGoldCoinsView.ccbi",0,nil,true,
    -- {"onClickBtnFaq","onClickLibao","onClickShop","onClickOnePush","onClickTenPush","onBtnSkipAnim"})
	
end
function SmashGoldCoinsView:create()
    local view = SmashGoldCoinsView.new()
    local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.SmashGoldCoins.SmashGoldCoinsView_ui"
	GlobalDataCtr.LoadLayerByCokPayment(path,view,0,winSize,66,"m_RootNode")
    view:initView()
    return view
 end 

 function SmashGoldCoinsView:onCleanup()
   
 end 

function SmashGoldCoinsView:initView()
   

    local skip_anim = cc.UserDefault:getInstance():getIntegerForKey(SKIP_ANIM_SAVE_KEY, 0)
    self.m_skip_anim = skip_anim == 1
    self.ui.m_selectedIconSkipAnim:setVisible(self.m_skip_anim)
    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    self:getMgrIns():getEvent('pushCoinsBack'):add(self.onPushCoinsBack,self)
    self.ui.m_freeTxtNode:setVisible(false)
    self:initStaticTxt()
    self:initAnimAndParNode()
    self:getMgrIns():reqData()
    utils.attachBackFrom(self,self:getMgrIns():getActId())
    return true
end

function SmashGoldCoinsView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_skipAnimDes, getLang('52511227')},
        {self.ui.m_pushOneTxt, getLang('52511221')},
        {self.ui.m_freePushTxt, getLang('52511223')},
        {self.ui.m_shopText, getLang('52511224')},
        {self.ui.m_libaoShopText, getLang('52511225')},
        {self.ui.m_desTxt, getLang('52511226')},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    local buttonTextArr = {
        {self.ui.m_btnOnePush, getLang('52511221')},
        {self.ui.m_btnTenPush, getLang('52511222')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end

function SmashGoldCoinsView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.SmashGoldCoins.SmashGoldCoinsMgr").getInstance()
    end
    return self.m_mgrIns
end

--特殊特效动画在这里添加
function SmashGoldCoinsView:initAnimAndParNode( )
    self.ui.m_animNode:removeAllChildren()
    local animaObj = utils.createSpine( 'SmashGoldCoinsAnim_face' )
    if animaObj then
        self.ui.m_animNode:addChild(animaObj)
        animaObj:registerSpineEventHandler(function(event) self:animCompleteHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
    end
    self.m_animaObj = animaObj
end

function SmashGoldCoinsView:refreshView(data)
    if not table.isNilOrEmpty(data) then
        self.m_data = data
    end
    if not self.m_hadInit then
        self.m_hadInit = true
        self:resetTicketIcon()
    end
    self:resetTicketNum()

    if self:getMgrIns():checkCanFreePush() then
        self.ui.m_freeTxtNode:setVisible(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOnePush, '')
    else
        self.ui.m_freeTxtNode:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOnePush, getLang('52511221'))
    end
end

function SmashGoldCoinsView:resetTicketIcon()
    local costItemId = self:getMgrIns():getCurDataMem('costItem')
    utils.resetItemIcon(self.ui.m_costSpr,costItemId)
    local rewardItemId = self:getMgrIns():getCurDataMem('rewardItem')
    utils.resetItemIcon(self.ui.m_rewardItemSpr,rewardItemId)
end

function SmashGoldCoinsView:resetTicketNum()
    local rewardItemId = self:getMgrIns():getCurDataMem('rewardItem')
    local currComp1 = utils.getExtendClass( "currencyComponent" ):create(nil, '3' ,rewardItemId)
    self.ui.m_rewardICoinNum:setString('x'..currComp1:getNum())
    local costItemId = self:getMgrIns():getCurDataMem('costItem')
    local currComp2 = utils.getExtendClass( "currencyComponent" ):create(nil, '3' ,costItemId)
    self.ui.m_costCoinNum:setString('x'..currComp2:getNum())
    self.m_boxComp = currComp2
    return currComp1:getNum(), currComp2:getNum()
end

function SmashGoldCoinsView:onCleanup()
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
    self:getMgrIns():getEvent('pushCoinsBack'):remove(self.onPushCoinsBack,self)
end

function SmashGoldCoinsView:animCompleteHandler(event)
    local view = Drequire("game.activity.SmashGoldCoins.SmashGoldCoinsConfirm"):create(self.m_lastData,self)
    PopupViewController:addPopupView(view)
    self:initAnimAndParNode( )
end

function SmashGoldCoinsView:onPushCoinsBack(data)
    self.m_lastData = data
    if not self.m_skip_anim then
        local specialNum = self:getMgrIns():getCurDataMem("specialNum")
        if self:checkPushMulitTimes() then
            self.m_animaObj:setAnimation(0, "ani2_many_ghostanimal", false)
        elseif atoi(data.addNum) >= atoi(specialNum) then
            self.m_animaObj:setAnimation(0, "ani2_many", false)
        else
            self.m_animaObj:setAnimation(0, "ani1_less", false)
        end
    else
        self:animCompleteHandler()
    end
    self:refreshView()
end

function SmashGoldCoinsView:onEnter()
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    local nameId = luaXmlController:getPropByIdGroup("activity_panel", self:getMgrIns():getActId(), "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "52511230"
    end
    self.ui.m_titleTxt:setString(getLang(nameId))
    UIComponent:call("showPopupView", 1)
    self:updateTimer()
end

function SmashGoldCoinsView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function SmashGoldCoinsView:payFinished()
    self:getMgrIns():reqData()
end

function SmashGoldCoinsView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("52511233")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function SmashGoldCoinsView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 140485=活动倒计时:
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("140485") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(strTmp)
        else
            self.ui.m_timeActTxt:setString(strTmp .. format_time(last))
        end
    end)
end

function SmashGoldCoinsView:onClickLibao(pSender, event)
    if utils.delayClickBtn( pSender, 1.5 ) then
        return
    end
    self:showBuyLibao()
end

function SmashGoldCoinsView:onClickShop(pSender, event)
    if utils.delayClickBtn( pSender, 1.5 ) then
        return
    end
    local view = Drequire("game.activity.SmashGoldCoins.SmashGoldCoinsNewShop"):create()
    PopupViewController:addPopupView(view)
end

function SmashGoldCoinsView:onClickOnePush(pSender, event)
    if utils.delayClickBtn( pSender, 1.5 ) then
        return
    end
    self:tryPushGold(1)
end

function SmashGoldCoinsView:onClickTenPush(pSender, event)
    if utils.delayClickBtn( pSender, 1.5 ) then
        return
    end
    self:tryPushGold(10)
end

function SmashGoldCoinsView:onBtnSkipAnim(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self.m_skip_anim = not self.m_skip_anim
    self.ui.m_selectedIconSkipAnim:setVisible(self.m_skip_anim)
    cc.UserDefault:getInstance():setIntegerForKey(SKIP_ANIM_SAVE_KEY, self.m_skip_anim and 1 or 0)
end

function SmashGoldCoinsView:showBuyLibao()
    local libaoIds = self:getMgrIns():getCurDataMem('exchangeIds')
    local exchangeTbl = string.split(libaoIds, ',')
    local view = Drequire("game.activity.SmashGoldCoins.SmashGoldCoinsLibao"):create(exchangeTbl)
    PopupViewController:addPopupView(view)
end

function SmashGoldCoinsView:delayShowConfimPush()
    local tAct = utils.getDelayAction( 0.01, function (  )
        local pushTimes = self.m_pushMultiTimes and self.m_pushMultiTimes or 1
        self:tryPushGold(pushTimes)
    end )
    self:runAction(tAct)
end

function SmashGoldCoinsView:tryPushGold( num )
    if not self.m_boxComp then
        return
    end
    self.m_pushMultiTimes = nil
    if self.m_boxComp:getNum() >= num or (self:getMgrIns():checkCanFreePush() and num == 1) then
        self:getMgrIns():reqPush(num)
        self.m_pushMultiTimes = num
    else
        self:showBuyLibao()
    end
end

function SmashGoldCoinsView:checkPushMulitTimes()
    return self.m_pushMultiTimes and self.m_pushMultiTimes > 1
end

return SmashGoldCoinsView
