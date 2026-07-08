local KnightActAchInfoView = class("KnightActAchInfoView",PopupBaseView)

function KnightActAchInfoView:ctor(info)
    utils.getExtendClass( "Template_ui" ):create(self,"KnightActAchInfoView.ccbi",0,nil,true,{"onClickBtnClose","onClickRwdBtn"})
    self.m_info = info
    self:initView()
end

function KnightActAchInfoView:initView()
    -- dump(self.m_info,"hxq info is ")    
    self.controller = require("game.knightActivity.knightLevel.KnightActLevelController"):getInstance()
    local canRwd =  not self.m_info.isReward and self.m_info.state
    self.ui.m_rewardBtn:setEnabled(canRwd)
    if self.m_info.isReward then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("682186"))
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("682185"))
    end
    

    local function setLblKV(key,keyStr,value,valueStr)
        local pos_x = 0
        if key then
            key:setString(keyStr)
            pos_x = key:getContentSize().width + key:getPositionX()
        end
        if value then
            value:setString(valueStr)
            value:setPositionX(pos_x + 20)
        end
    end
    self.ui.m_labelTitle:setString(getLang(self.m_info.name))
    setLblKV(self.ui.m_achLbl1,getLang("682181"),self.ui.m_achLbl1_1,getLang(self.m_info.name))
    setLblKV(self.ui.m_achLbl2,getLang("682182"),self.ui.m_achLbl2_1,getLang(self.m_info.condition_desc))
    local effectValue = ""
    for k,v in pairs(self.m_info.effect or {}) do
        effectValue = v
    end
    setLblKV(self.ui.m_achLbl3,getLang("682183"),self.ui.m_achLbl3_1,getLang(self.m_info.effect_desc,effectValue))
    setLblKV(self.ui.m_achLbl4,getLang("682184"))

    local listReward = Drequire("game.CommonPopup.RewardTblView"):create(self.m_info.rewardId,5)
    listReward:setCellBGVisible(false)
    local reward = GlobalData:call("getCachedRewardData", self.m_info.rewardId)
    local rewardData = arrayToLuaTable(reward)
    local rewardNum = #rewardData > 0 and #rewardData or 5
    listReward:setPositionX(-85*rewardNum/2 - 10)
    listReward:setPositionY(-47)        
    self.ui.m_rewardNode:addChild(listReward)
end

function KnightActAchInfoView:onEnter( )
    registerScriptObserver(self,self.onGetRewardDetailBack,"MSG_GET_REWARD_DETAIL_BACK")
end

function KnightActAchInfoView:onExit( )
    unregisterScriptObserver(self,"MSG_GET_REWARD_DETAIL_BACK")
end

function KnightActAchInfoView:onClickBtnClose()
	self:call("closeSelf")
end

function KnightActAchInfoView:onGetRewardDetailBack(ref)
    local rewardId = ""
    if ref then rewardId = ref:getCString() end  
    if rewardId == self.m_info.rewardId then
        self.ui.m_rewardNode:removeAllChildren()
        local listReward = Drequire("game.CommonPopup.RewardTblView"):create(rewardId,5)
        listReward:setCellBGVisible(false)
        local reward = GlobalData:call("getCachedRewardData", rewardId)
        local rewardData = arrayToLuaTable(reward)
        local rewardNum = #rewardData > 0 and #rewardData or 5
        listReward:setPositionX(-85*rewardNum/2 - 10)
        listReward:setPositionY(-47)
        self.ui.m_rewardNode:addChild(listReward)
    end
end

function KnightActAchInfoView:onClickRwdBtn()
    self.ui.m_rewardBtn:setEnabled(false)
    if self.m_info.award_ceremony == "1" then
        local view = Drequire("game.knightActivity.knightLevel.KnightActHonourView").new(self.m_info)
        if view then
            self:call("closeSelf")
            PopupViewController:addPopupInView(view)
        end
    else
        if not self.m_info.isReward and self.m_info.state then
            self.controller:getAchievementRwd(self.m_info.id)
        end
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("682186"))
    end
end


return KnightActAchInfoView