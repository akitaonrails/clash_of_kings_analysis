--每日登录有礼界面
local BTN_NUM = 3
local BG_PIC_STR = "LoginGift_bg"
local LoginGiftActView = class("LoginGiftActView", function()
        return PopupBaseView:create()
    end)

function LoginGiftActView:ctor()
     self.ctrl = require("game.activity.LoginGiftAct.LoginGiftActCtr"):getInstance()
    
end
function LoginGiftActView:create(data)
    local view = LoginGiftActView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "57672_face")

    local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.LoginGiftAct.LoginGiftActView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,1,winSize,66,"m_rootNode")

    --Drequire("game.activity.LoginGiftAct.LoginGiftActView_ui"):create(view, 1)
    if view:initView(data) then return view end
end
function LoginGiftActView:initView(data)
    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_lbBtn ,hideNodeName = "m_lbBtn",parent = self.ui})
    self.ui.m_titleTxt:setString(getLang("9461805"))
     --外显
    local itemId =  CCCommonUtilsForLua:getPropByIdGroup("activity_panel",  self.ctrl.m_actId, "para1")
    local iconStr = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(itemId), "icon")..".png"
    local sf = CCLoadSprite:call("getSF", iconStr) 
    self.ui.m_sprAvatar:setSpriteFrame(sf)
    self:initParticle()
    self.ctrl:reqData()
    return true
end


function LoginGiftActView:onCleanup()
end 
function LoginGiftActView:initParticle()
    self.ui.m_nodePar:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    for index = 1,8 do
        local particle = ParticleController:call("createParticleForLua", plistPath..'fangzhenlp_'..index)
        if particle then
            particle:setDuration(-1)
            particle:setLife(2)
            particle:setContentSize( cc.size(9999, 9999) )
            self.ui.m_nodePar:addChild(particle)
        end
    end
end

function LoginGiftActView:setCurTag()
    if not  self.ctrl:isBuy() then
        self.curTag  = 1
        return
    end
    --筛选第一个可领取的按钮
   local target = 0
   for i,v in ipairs(self.ctrl.daysData) do
        if self.ctrl:isCanReward(v) then
            target = i
            break
        end
    end
    if target == 0 then
        local curday =  math.ceil((getTimeStamp() - self.ctrl:getCDEndTime(1) )/86400)
        target = curday <= 3 and curday or 1
    end
    self.curTag = target
end
function LoginGiftActView:refreshUI()
    if not self.curTag then
        self:setCurTag()
    end
    --第几天页签切换
    for i = 1, BTN_NUM do
        self.ui["m_btn"..i]:setEnabled(i ~= self.curTag)
    end
    --背景
    local bgPic = BG_PIC_STR..self.curTag
    local sf = CCLoadSprite:call("getSF",  bgPic..".png") 
    if sf then
        self.ui.m_sprBG:setSpriteFrame(bgPic..".png")
    end
   
   
    self:getRewardBack()
    --奖励按钮
    self:refreshBtn()
end
function LoginGiftActView:refreshBtn()
    local btnData = self.ctrl.daysData[self.curTag]
    self.ui.m_lbOldPrice:setString("")
    self.ui.m_btnReward:setEnabled(true)
    local btnTxt = ""
    if  not self.ctrl:isBuy() and self.curTag == 1 then
        --没有购买 && 第一天
        local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
        local giftItem = GoldExchangeList[self.ctrl.giftId]
        if giftItem then
             local oldPrice = LuaController:call("getDollarString", giftItem.oldprice, "")
             self.ui.m_lbOldPrice:setString(getLang("9461813")..oldPrice)
             local newPrice = LuaController:call("getDollarString", giftItem.dollar, giftItem.product_id)
             btnTxt = newPrice
             if self.payButton then
                self.payButton:setString(math.ceil(tonumber( giftItem.dollar or 0)))
            end 
        end
    else
        self.ui.m_btnReward:setEnabled(self.ctrl:isCanReward(btnData) )
        local CDEndTime = self.ctrl:getCDEndTime(self.curTag)
        if btnData.isReceive == "1" then
            --已领取
            btnTxt= getLang("4249121")
        elseif CDEndTime and CDEndTime > getTimeStamp() then
            --冷却倒计时
            if not self.entryBtn then
                self.entryBtn = tonumber(self:getScheduler():scheduleScriptFunc(
                function(dt)
                     self:updateBtnTime(dt)
                end, 1, false))
            end
            self:updateBtnTime(0)
        else
            --领取
            btnTxt= getLang("164234")
        end

        if self.payButton then
            self.payButton:setString(btnTxt,false)
        end 
    end
    if btnTxt ~= "" then
        self.ui.m_lbBtn:setString(btnTxt)
        
    end
    local txt = self.ctrl:isBuy() and "152214" or "9461809"
    self.ui.m_lbGet:setString(getLang(txt))
end
function LoginGiftActView:getRewardBack(ref)
    local btnData = self.ctrl.daysData[self.curTag]
    local rewardId = btnData.rewardId
	if not rewardId or rewardId == "" then return end
    if ref and ref:getCString() ~= rewardId then
       return
    end
    local reward = GlobalData:call("getCachedRewardData", rewardId)
    if reward == nil then
        GlobalData:call("requestRewardData",rewardId)
	else
		local rewardData = arrayToLuaTable(reward)
        for i, v in ipairs(rewardData) do
            v.scale = 1.1
            v.posy = 35
        end
        if not table.isNilOrEmpty(rewardData) then
            self.ui:setTableViewDataSource("m_listTableView",rewardData)
        end
    end
end
--按钮倒计时
function LoginGiftActView:updateBtnTime(dt)
    local CDEndTime = self.ctrl:getCDEndTime(self.curTag)
    if not CDEndTime then
        return
    end
    local leftTime = CDEndTime -  getTimeStamp() 
    if leftTime > 0 then
        self.ui.m_lbBtn:setString(CC_SECTOA(leftTime))
    else
        self:refreshBtn()
        if self.entryBtn then
            self:getScheduler():unscheduleScriptEntry(self.entryBtn)
            self.entryBtn = nil
        end
    end
end
---活动倒计时
function LoginGiftActView:updateTime(dt)
	if not self.ctrl.endTime then return end
	   local leftTime = self.ctrl.endTime -  getWorldTime()
	if leftTime > 0 then
		self.ui.m_lbTime:setString(getLang("41576279", CC_SECTOA(leftTime)))
	else
		self.ui.m_lbTime:setString(getLang("41576280"))
	end
end
function LoginGiftActView:onClickBtnReward()
    self.ui.m_btnReward:setEnabled(false)
    if  self.curTag == 1 and not self.ctrl:isBuy() then
        local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById( self.ctrl.giftId)
        if exchangeData then
            LiBaoController.getInstance():callPayment(exchangeData.id)
        end
    else
        self.ctrl:reqRewardData(self.curTag)
    end
end
function LoginGiftActView:payFinished(ref)
    if ref and ref:getCString() == self.ctrl.giftId then
        --直接领取第一天奖励
        self.ctrl:reqRewardData(1)
        --更新购买礼包时间
        self.ctrl.buyTime = getTimeStamp()
    end
end
function LoginGiftActView:onClickBtn(pSender, event)
    local tag = pSender:getTag()
    if tag < 1 or tag > BTN_NUM then return end
    if tag ~= self.curTag then
        self.curTag = tag
        self:refreshUI()
    end
end
function LoginGiftActView:onClickHelp()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("9461814"))
	PopupViewController:addPopupView(view)
end
function LoginGiftActView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function LoginGiftActView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "LoginGiftAct_refresh")
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
    if self.entryBtn then
        self:getScheduler():unscheduleScriptEntry(self.entryBtn)
    end
end

function LoginGiftActView:onEnter()
    self:setTitleName(getLang("50030101"))
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshUI, "LoginGiftAct_refresh")
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
       self:updateTime(dt)
           end, 1, false))
     self:updateTime(0)
end
return LoginGiftActView
