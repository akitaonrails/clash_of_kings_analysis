--结果界面
local PVEBallGameResultView = class('PVEBallGameResultView', PopupBaseView)
local PVEBallGameCtl = require("game.PVE2023.PVEExplore.pveBallGame.PVEBallGameCtl").getInstance()

function PVEBallGameResultView:create(isWin)
    local view = PVEBallGameResultView.new(isWin)
    Drequire("game.BallGame.BallGameResultView_ui"):create(view, 0)
   
    if view:initView() then
        return view
    end
end
function PVEBallGameResultView:ctor(isWin)
   self.gameConfig = PVEBallGameCtl:getGameConfig()
   self.isWin = isWin
end
function PVEBallGameResultView:initView()
    local levelConfig = self.gameConfig:getLevelConfigByLv(PVEBallGameCtl.curLevel)
    if not levelConfig then return false end
    if self.isWin then
        require("game.PVE2023.PVEExplore.PVEExploreCtl").getInstance():reqExploreFinish(1)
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

function PVEBallGameResultView:refreshWinUI(levelConfig)
    self.ui.m_nodeWin:setVisible(self.isWin)
    self.rewardId = levelConfig.reward
    self:getRewardBack()
    self.ui.m_btn2:setVisible(false)
    self.ui.m_btn1:setPositionX(0)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1,getLang("682038"))
end
function PVEBallGameResultView:refreshFailedUI()
    self.ui.m_lbFailed:setVisible(not self.isWin)
    self.ui.m_lbFailed:setString(getLang("52396229"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1,getLang("682038"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2,getLang("52396232"))
end
function PVEBallGameResultView:getRewardBack(ref)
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

function PVEBallGameResultView:onClickBtn1()
    if not self.isWin then
        require("game.PVE2023.PVEExplore.PVEExploreCtl").getInstance():reqExploreFinish(0)
    end
  
    PopupViewController:call("removeAllPopupView")
end
function PVEBallGameResultView:onClickBtn2()
    --重新开始
    PopupViewController:call("removePopupView", self)
    CCSafeNotificationCenter:postNotification("MSG_BALL_GAME_REFRESH")
end

function PVEBallGameResultView:onEnter() 
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
end

function PVEBallGameResultView:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

return PVEBallGameResultView
