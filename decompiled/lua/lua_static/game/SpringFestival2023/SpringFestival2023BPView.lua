--春节主题页2023 积分领奖界面
local  SpringFestival2023BPCtl = require("game.SpringFestival2023.SpringFestival2023BPCtl").getInstance()
local  SpringFestival2023Ctl = require("game.SpringFestival2023.SpringFestival2023Ctl").getInstance()
local SpringFestival2023BPView = class("SpringFestival2023BPView",
    function ( )
        return PopupBaseView:create()
    end)

SpringFestival2023BPView.__index = SpringFestival2023BPView

function SpringFestival2023BPView:create()
    local view = SpringFestival2023BPView.new()
    Drequire("game.SpringFestival2023.SpringFestival2023BPView_ui"):create(view, 1)
    
    if view:initView() then
       return view
    end
end

function SpringFestival2023BPView:initView()
    self:getReward()
    self:initSpine()
    SpringFestival2023BPCtl:reqUIData()
    self.lastPro = 0
    	--活动倒计时
	local et = ActivityController.getInstance():getActRangeTime(SpringFestival2023BPCtl.activityId)
	if et then
		et = et - GlobalDataCtr.timeZone*60*60
	    utils.attachCDForLabel( self.ui.m_labelTime, et)
	end
    self.curLevel = 0
    self.m_levelData = {}
    self.giftIds = SpringFestival2023BPCtl:getGiftIds()
    self:refreshUI()
    self:initToutu()

    --一键领取button
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getAllBtn, getLang("164205"))
  
    return true
end
function   SpringFestival2023BPView:initToutu()
    local liangAni = nil--= utils.createSpine( "sk_2024BP","animation")
    local ret = SpringFestival2023Ctl:getConfig():checkUseNewActCfg()
    if ret and tonumber(ret) == 1 then
        self.ui.m_toutu:setVisible(false)
		liangAni = utils.createSpine("sk_BPToutu","animation","sk_BPToutu")
    else
        self.ui.m_toutu:setVisible(true)
        self.ui.m_toutu:setAnchorPoint(0.5,1)
        self.ui.m_toutu:setPosition(0,-85)
        -- liangAni = utils.createSpine("sk_SpringFestivalBP_toutu","animation","sk_SpringFestivalBP_toutu")
	end
    if liangAni then
        liangAni:setToSetupPose()
        liangAni:setZOrder(-2)
        if ret and tonumber(ret) == 1 then
            liangAni:setAnimation(0, "animation", true)
            liangAni:setAnchorPoint(0.5,1)
            liangAni:setPosition(0,-195)
        else
            liangAni:setAnimation(0, "caizhi", true)
            liangAni:setAnchorPoint(0.5,1)
            liangAni:setPosition(-320,-300)
        end
        self.ui.m_pNode57:addChild(liangAni) 
    end
end

function SpringFestival2023BPView:initSpine()
    -- local params = {}
    -- params.tblParticles = {"bp-xingkong-lizi.plist"}
    -- params.tblPositions = {cc.p(0,0)}
    -- params.isCreateNewParNode = true
    -- local par = createParticlesNode(params)
    -- self.ui.m_nodePar:addChild(par)

    local params = {}
    params.tblParticles = {"bp-dengjitishi1.plist","bp-dengjitishi2.plist"}
    params.tblPositions = {cc.p(0,0),cc.p(0,0)}
    params.isCreateNewParNode = true
    local par1 = createParticlesNode(params)
    self.ui.m_nodeEffect:addChild(par1)    
end
function SpringFestival2023BPView:onClickBtnBuy(pSender)
    local tag = pSender:getTag()
    if tag < 1 or tag > 2 then
        return
    end
    self.ui["m_btnBuy"..tag]:setEnabled(false)
    LiBaoController.getInstance():callPayment( self.giftIds[tag])
end


function SpringFestival2023BPView:paySuccess(ref)
	local id = ref and ref:getCString()
	if id then
        for i=1,2 do
            local tempId = self.giftIds[i]
            if tempId == id then
                SpringFestival2023BPCtl:reqUIData1()
                break
            end
        end
	end
end

function SpringFestival2023BPView:getReward()
    local levelData = SpringFestival2023BPCtl:getBPLevelConfigs()
    local list = {}
    for i,v in ipairs(levelData) do
        local rewards1 = GlobalData:call("getCachedRewardData", v.free_reward)
        if not rewards1 then
           table.insert(list,v.free_reward)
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
function SpringFestival2023BPView:refreshUI()
    local levelData = SpringFestival2023BPCtl:getBPLevelConfigs()
    self.m_levelData = levelData
    local curLevel,curExp,maxExp = SpringFestival2023BPCtl:getCurLevelData()
    self.curLevel = curLevel
    local maxLv = SpringFestival2023BPCtl:getMaxLv()
    --达到最大等级30级以后， 进度条显示30级数据
    if curLevel + 1 > maxLv then
        -- curLevel = maxLv
        -- maxExp = levelData[maxLv].exp - levelData[maxLv - 1].exp
        -- curExp = maxExp
        self.ui.m_labelProcess:setString(getLang("52666031"))
    else
        self.ui.m_labelProcess:setString(getLang("176193", curExp, maxExp))
    end
    self.ui.m_labelLevel:setString("LV.".. curLevel)
    
    local curPro = curExp/maxExp
    --积分进度条动画
    if self.lastPro ~= curPro then
       self:playBarAction(self.lastPro,curPro,self.ui.m_sprProcess)
       self.lastPro = curPro
    else
        self.ui.m_sprProcess:setScaleX(curPro)
    end
    local offest = self.ui.m_tableViewLevel:getContentOffset()
    
    self.ui:setTableViewDataSource("m_tableViewLevel",  levelData)
    if offest.y < 0 then
        self.ui.m_tableViewLevel:setContentOffset(offest)
    end
    if offest.y > 0 then
        --首次进入是显示到当前等级附近 播放动作
        local minY =  self.ui.m_tableViewLevel:getViewSize().height - self.ui.m_tableViewLevel:getContentSize().height
        local pos = math.max(curLevel-1,0)
        local y =  math.min(minY + 150 * pos,-1) 
        local startY = math.max(y - 150*2,minY)
        if startY < y then
            self:playTBAction(startY,y,self.ui.m_tableViewLevel)
        else
            self.ui.m_tableViewLevel:setContentOffset(ccp(0,y))
        end
    end
    local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
    for i=1,2 do
        local giftId = self.giftIds[i]
        local giftItem = GoldExchangeList[giftId]
        local  isBuy = SpringFestival2023BPCtl:isGiftBuy(giftId)
        self.ui["m_btnBuy"..i]:setEnabled(not isBuy)
        local price = (giftItem and not isBuy) and   LuaController:call("getDollarString", giftItem.dollar, giftItem.product_id)   or getLang("50030115")
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnBuy"..i], price)
    end
    local len = #levelData
    self.ui.m_lbDesc1:setString(getLang("52665626",levelData[len].exp))

    --开关需要换，等服务器开启
    if CCCommonUtilsForLua:isFunOpenByKey("the_spring_festival_2024_bp_okr_open") then
        local levels = self:getRewardLevels()
        self.ui.m_getNode:setVisible(levels ~= "")
    end

end

function SpringFestival2023BPView:getRewardLevels()
    local curLevel = self.curLevel
    local levels = ""
    local count = 1
  
    for i = 1, #self.m_levelData - 1, 1 do
        local info = self.m_levelData[i]
        local level = not info.isLoop and tonumber(info.level) or  i 
        --是否已经购买礼包
        local giftIds = SpringFestival2023BPCtl:getGiftIds()
        --奖励
        local rewardIds = {info.free_reward,info.pay_reward,info.super_pay_reward}
        for j,rewardId in ipairs(rewardIds) do
            local isCanReward =  curLevel >= level
            if j > 1 then
                local giftId = giftIds[j-1]
                local isBuy = SpringFestival2023BPCtl:isGiftBuy(giftId)
                isCanReward = isCanReward and isBuy
            end
     
            local rewardState = SpringFestival2023BPCtl:getRewardState(level,j)
            if isCanReward and rewardState == false and count <= 15 then
                levels = (levels == "" and "" or (levels..";")) .. level 
                count = count + 1
                break
            end                    
        end
    end
    return levels
end

function SpringFestival2023BPView:playBarAction(startPro,endPro,bar)
	local time = math.abs( endPro - startPro ) * 1
	local action =   cc.ActionFloat:create(time,startPro,endPro,function ( pro )
        bar:setScaleX(pro)
	end)
	bar:stopAllActions()
	bar:runAction(action)
end
function SpringFestival2023BPView:playTBAction(startY,endY,tableview)
    local time = math.abs( startY - endY ) * 1/1000
    local action =   cc.ActionFloat:create(time,startY,endY,function ( pro )
        tableview:setContentOffset(ccp(0,pro))
	end)
	tableview:stopAllActions()
	tableview:runAction(action)
end
function SpringFestival2023BPView:onEnter()
    local name = SpringFestival2023BPCtl:getActName()
    self.ui.m_titleTxt:setString(name)
    gNotifierCenter:listen("msg_SpringFestival2023BP_refresh", self.refreshUI, self)
    registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshUI, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
function SpringFestival2023BPView:onExit( ... )
	gNotifierCenter:ignore("msg_SpringFestival2023BP_refresh", self.refreshUI, self)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function SpringFestival2023BPView:onClickHelp()
	local desc = SpringFestival2023BPCtl:getActDesc()
    local params = {}
    params.title = getLang("672870")
    params.info = desc
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
	-- local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(desc)
	-- PopupViewController:addPopupView(view)
end

function SpringFestival2023BPView:onGetAllClick()
    local taskIds = self:getRewardLevels()
    SpringFestival2023BPCtl:reqTasksAllReward(taskIds)
end

return SpringFestival2023BPView