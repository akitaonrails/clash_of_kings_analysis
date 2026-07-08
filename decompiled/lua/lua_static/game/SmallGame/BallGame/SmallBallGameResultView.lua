--结果界面
local SmallBallGameResultView = class('SmallBallGameResultView', PopupBaseView)
local BallGameCtl = require("game.SmallGame.BallGame.SmallBallGameCtl").getInstance()
local Utils = Drequire('game.formationTrain.utils.Utils')
function SmallBallGameResultView:create(isWin)
    local view = SmallBallGameResultView.new(isWin)
    Drequire("game.SmallGame.BallGame.SmallBallGameResultView_ui"):create(view, 0)
   
    if view:initView() then
        return view
    end
end
function SmallBallGameResultView:ctor(isWin)
   self.gameConfig = BallGameCtl:getGameConfig()
   self.isWin = isWin
end
function SmallBallGameResultView:initView()
    local levelConfig = self.gameConfig:getLevelConfigByLv(BallGameCtl.curLevel)
    if not levelConfig then return false end
    self.ui.m_btn1:setVisible(false)
    if self.isWin then
        --BallGameCtl:reqReward(BallGameCtl.curLevel)
        self:refreshWinUI(levelConfig)
    else
        self:refreshFailedUI()
    end
    --结果动画
    local aniName =  self.isWin and "victory" or "deffat"
    local ani =  Utils.createSpineLocal("Spine/smallGame/lianmengjiesuan", "show","smallGame/sk_lianmengjiesuan")
    --utils.createSpine( 'lianmengjiesuan')
    if  ani then
        self.ui.m_nodeAni:addChild( ani)
        ani:setAnimation(0, aniName, false)
        ani:setScale(0.75)
    end

    return true
end

function SmallBallGameResultView:refreshWinUI(levelConfig)
   -- self.ui.m_nodeWin:setVisible(self.isWin)
    -- self.rewardId = levelConfig.reward
    -- self:getRewardBack()
    --按钮文字 ,判断是否有下一关
    self.nextlevel =  BallGameCtl:getNextCurId()

    --下一关按钮是否解锁显示
    -- local isNextUnlock,unlockData = self.gameConfig:getIsLevelUnlock(nextlevelConfig)
    -- self.ui.m_lbUnlock:setVisible(not isNextUnlock)
    -- local unlockDesc = self.gameConfig:getLvUnlockDesc(nextlevelConfig)
    -- self.ui.m_lbUnlock:setString(unlockDesc)
    -- self.ui.m_btn2:setEnabled(isNextUnlock)
    -- self.nextUnlockId =  levelConfig.unlockid
    -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2,getLang("52396228"))
end
function SmallBallGameResultView:refreshFailedUI()
    self.ui.m_lbFailed:setVisible(not self.isWin)
    self.ui.m_lbFailed:setString(getLang("52396229"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2,getLang("52396232"))
end
function SmallBallGameResultView:getRewardBack(ref)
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

function SmallBallGameResultView:onClickBtn1()
    if self.isWin then
        --胜利下一关 
        BallGameCtl.curLevel =  self.nextlevel
    end
    --返回主界面
    PopupViewController:call("removePopupView", self)
    CCSafeNotificationCenter:postNotification("MSG_BALL_GAME_CLOSE")
end
function SmallBallGameResultView:onClickBtn2()
    if self.isWin then
       --胜利下一关 
       BallGameCtl.curLevel = self.nextlevel
    end

    if  not BallGameCtl.curLevel then 
        
        require("game.guide.LuaGuideController").getInstance():setProcessKey()
        LogController:sendBiEvent("new_user_process_order", {flag = "index_6_end"})
        PopupViewController:call("removePopupView", self)
        PopupViewController:call("forceClearAll", true)
        SceneController:call("gotoScene", SCENE_ID_MAIN)  
        return 
    end 
    PopupViewController:call("removePopupView", self)
    CCSafeNotificationCenter:postNotification("MSG_BALL_GAME_REFRESH")
end

function SmallBallGameResultView:onEnter() 
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
end

function SmallBallGameResultView:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

return SmallBallGameResultView
