--结果界面
local BallGameResultView = class('BallGameResultView', PopupBaseView)
local BallGameCtl = require("game.BallGame.BallGameCtl").getInstance()

function BallGameResultView:create(isWin)
    local view = BallGameResultView.new(isWin)
    Drequire("game.BallGame.BallGameResultView_ui"):create(view, 0)
   
    if view:initView() then
        return view
    end
end
function BallGameResultView:ctor(isWin)
   self.gameConfig = BallGameCtl:getGameConfig()
   self.isWin = isWin
end
function BallGameResultView:initView()
    local levelConfig = self.gameConfig:getLevelConfigByLv(BallGameCtl.curLevel)
    if not levelConfig then return false end
    if self.isWin then
        BallGameCtl:reqReward(BallGameCtl.curLevel)
        self:refreshWinUI(levelConfig)
    else
        self:refreshFailedUI()
    end
    --结果动画
    local aniName =  self.isWin and "victory" or "deffat"
    local ani = utils.createSpine( 'lianmengjiesuan')
    if  ani then
        self.ui.m_nodeAni:addChild( ani)
        ani:setAnimation(0, aniName, false)
        ani:setScale(0.75)
    end

    return true
end

function BallGameResultView:refreshWinUI(levelConfig)
    self.ui.m_nodeWin:setVisible(self.isWin)
    self.rewardId = levelConfig.reward
    self:getRewardBack()
    --按钮文字 ,判断是否有下一关
    local nextlevelConfig = self.gameConfig:getNextLevelConfig(levelConfig)
    self.ui.m_btn2:setVisible(nextlevelConfig ~= nil)
    if not nextlevelConfig then
       self.ui.m_btn1:setPositionX(0)
       return
    end
    --下一关按钮是否解锁显示
    local isNextUnlock,unlockData = self.gameConfig:getIsLevelUnlock(nextlevelConfig)
    self.ui.m_lbUnlock:setVisible(not isNextUnlock)
    local unlockDesc = self.gameConfig:getLvUnlockDesc(nextlevelConfig)
    self.ui.m_lbUnlock:setString(unlockDesc)
    self.ui.m_btn2:setEnabled(isNextUnlock)
    self.nextUnlockId =  levelConfig.unlockid
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2,getLang("52396228"))
end
function BallGameResultView:refreshFailedUI()
    self.ui.m_lbFailed:setVisible(not self.isWin)
    self.ui.m_lbFailed:setString(getLang("52396229"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2,getLang("52396232"))
end
function BallGameResultView:getRewardBack(ref)
	if not self.rewardId or self.rewardId == "" then return end
    if ref and ref:getCString() ~= self.rewardId then
        return
    end
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData",self.rewardId)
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

function BallGameResultView:onClickBtn1()
    if self.isWin then
        --胜利下一关 
        BallGameCtl.curLevel = self.nextUnlockId
    end
    --返回主界面
    PopupViewController:call("removePopupView", self)
    CCSafeNotificationCenter:postNotification("MSG_BALL_GAME_CLOSE")
end
function BallGameResultView:onClickBtn2()
    if self.isWin then
       --胜利下一关 
       BallGameCtl.curLevel = self.nextUnlockId
    end
    PopupViewController:call("removePopupView", self)
    CCSafeNotificationCenter:postNotification("MSG_BALL_GAME_REFRESH")
end

function BallGameResultView:onEnter() 
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
end

function BallGameResultView:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

return BallGameResultView
