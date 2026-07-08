-- 周年庆阶段活动新兵种
local Anniversary11BPNAView = class("Anniversary11BPNAView", cc.Node)

function Anniversary11BPNAView:create(id, viewSize) 
    local view = Anniversary11BPNAView.new()
    Drequire("game.anniversary11.BP.Anniversary11BPNAView_ui"):create(view, 1, viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function Anniversary11BPNAView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NABP_face")
    self.ctrl = require("game.anniversary11.BP.Anniversary11BPNACtl").getInstance()
    self:getReward()

    self.curLevel = 0 
	self.curExp = 0
	self.curMaxExp = 0
    self.lastPro = 0
    --活动倒计时
	local et = ActivityController.getInstance():getActRangeTime(self.ctrl.activityId)
	if et then
		et = et - GlobalDataCtr.timeZone*60*60
        utils.attachCDForLabel( self.ui.m_labelStamp, et,nil,nil,nil,'4250152')
	end
    self.m_levelData = {}
    self.giftIds = self.ctrl:getGiftIds()
    self.viewRefSize = self.ui.m_nodup:getContentSize()
    self:refreshUI()

    self.ui.m_getBtn:setVisible(not string.isNilOrEmpty(self.ctrl:getGoPara()))
    -- 一键领取button
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getAllBtn, getLang("164205"))

    return true
end

function Anniversary11BPNAView:onClickBtnBuy(pSender)
    local tag = pSender:getTag()
    if tag < 1 or tag > 2 then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui["m_btnBuy"..tag]:setEnabled(false)
    LiBaoController.getInstance():callPayment( self.giftIds[tag])
end

function Anniversary11BPNAView:paySuccess(ref)
	local id = ref and ref:getCString()
	if id then
        for i=1,2 do
            local tempId = self.giftIds[i]
            if tempId == id then
                self.ctrl:reqUIData()
                break
            end
        end
	end
end

function Anniversary11BPNAView:getReward()
    local levelData = self.ctrl:getBPLevelConfigs()
    local list = {}
    for i,v in ipairs(levelData) do
        local rewards1 = GlobalData:call("getCachedRewardData", v.reward)
        if not rewards1 then
           table.insert(list,v.reward)
        end
        local rewards2 = GlobalData:call("getCachedRewardData", v.pay_reward)
        if not rewards2 then
           table.insert(list,v.pay_reward)
        end
        local rewards3 = GlobalData:call("getCachedRewardData", v.super_pay_reward)
        if not rewards3 then
           table.insert(list, v.super_pay_reward)
        end
    end
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    end
end

function Anniversary11BPNAView:refreshUI(tbl)
    local levelData = self.ctrl:getBPLevelConfigs()
    self.m_levelData = levelData
    self.curLevel = self.ctrl.curLevel
    self.curExp = self.ctrl.curExp
    self.curMaxExp = self.ctrl.curMaxExp

    local maxLv = self.ctrl:getMaxLv()
    --达到最大等级30级以后， 进度条显示30级数据
    local curPro = self.curExp/self.curMaxExp
    if  self.curLevel >= maxLv then
        curPro = 1
        self.ui.m_labelProcess:setString(getLang("52666031"))
    else
        self.ui.m_labelProcess:setString(getLang("176193", self.curExp, self.curMaxExp))
    end
    self.ui.m_labelLevel:setString("LV."..  self.curLevel)
    
    --积分进度条动画
    if self.lastPro ~= curPro then
       self:playBarAction(self.lastPro,curPro,self.ui.m_sprProcess)
       self.lastPro = curPro
    else
        self.ui.m_sprProcess:setScaleX(curPro)
    end

    local canGetReward = self:checkCanGetRewardAll()
    self.ui.m_getAllBtn:setEnabled(canGetReward)
    self.ui.m_getNode:setVisible(canGetReward)
    local size = canGetReward and cc.size(self.viewRefSize.width, self.viewRefSize.height-115) or self.viewRefSize
    self.ui.m_nodup:setContentSize(size)
    self.ui.m_tableViewLevel:setViewSize(size)
    local offest = self.ui.m_tableViewLevel:getContentOffset()
    
    self.ui:setTableViewDataSource("m_tableViewLevel",  levelData)
    if offest.y < 0 then
        self.ui.m_tableViewLevel:setContentOffset(offest)
    end
    if offest.y > 0 then
        --首次进入是显示到当前等级附近 播放动作
        local minY =  self.ui.m_tableViewLevel:getViewSize().height - self.ui.m_tableViewLevel:getContentSize().height
        local pos = math.max(self.curLevel-1,0)
        local y =  math.min(minY + 150 * pos,-1) 
        local startY = math.max(y - 150*2,minY)
        if startY < y then
            self:playTBAction(startY,y,self.ui.m_tableViewLevel)
        else
            self.ui.m_tableViewLevel:setContentOffset(ccp(0,y))
        end
    end
end

function Anniversary11BPNAView:checkCanGetRewardAll()
    if not self.ctrl:checkBPOneClick() then 
        return false
    end
    for i = 1, #self.m_levelData do
        local info = self.m_levelData[i]
        local level = not info.isLoop and tonumber(info.level) or i
        local receivesArr = self.ctrl:getRewardStateByLevel(level)
        for index, rewardState in ipairs(receivesArr) do
            if rewardState == BPRewardStatus.REWARD_STATUS_YES then
                return true
            end  
        end
    end
    return false
end

function Anniversary11BPNAView:playBarAction(startPro,endPro,bar)
	local time = math.abs( endPro - startPro ) * 1
	local action =   cc.ActionFloat:create(time,startPro,endPro,function ( pro )
        bar:setScaleX(pro)
	end)
	bar:stopAllActions()
	bar:runAction(action)
end

function Anniversary11BPNAView:playTBAction(startY,endY,tableview)
    local time = math.abs( startY - endY ) * 1/1000
    local action =   cc.ActionFloat:create(time,startY,endY,function ( pro )
        tableview:setContentOffset(ccp(0,pro))
	end)
	tableview:stopAllActions()
	tableview:runAction(action)
end

function Anniversary11BPNAView:onEnter()
    self.ctrl:reqUIData()
    gNotifierCenter:listen("msg_Anniversary11BPNA_refresh", self.refreshUI, self)
    registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshUI, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.showPayView, "Msg_Anniversary11BPNAOpenPayView")
    
    self.ctrl:saveRedPoint()
end

function Anniversary11BPNAView:onExit()
	gNotifierCenter:ignore("msg_Anniversary11BPNA_refresh", self.refreshUI, self)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    unregisterScriptObserver(self, "Msg_Anniversary11BPNAOpenPayView")
end

function Anniversary11BPNAView:onClickTip()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local params = {}
    params.title = getLang("102271")
    params.info = self.ctrl:getActDesc()
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function Anniversary11BPNAView:onGetAllClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_getAllBtn:setEnabled(false)
    self.ctrl:reqTaskReward(-1)
end

function Anniversary11BPNAView:onClickGetBtn()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local para2 = self.ctrl:getGoPara()
    if para2 ~= "" then
        local param = string.split(para2,",")
        CCCommonUtilsForLua.jumpToTarget(unpack(param))
    end
end

-- 显示购买令牌界面
function Anniversary11BPNAView:showPayView()
	local exchangeArray = self.ctrl.giftInfo or {}
    if #exchangeArray >= 2 then
        local view = Drequire("game.civilization.BlessingNew.ActivityBlessingPayView").create(exchangeArray)
        PopupViewController:addPopupView(view)
    end
end

return Anniversary11BPNAView