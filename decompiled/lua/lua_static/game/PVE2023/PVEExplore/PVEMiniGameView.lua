--pve探索出小游戏
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local PVEMiniGameView = class("PVEMiniGameView",
    function ( )
        return PopupBaseView:create()
    end)

PVEMiniGameView.__index = PVEMiniGameView
local GAME_TYPE = {
    HIT_BALL = "2",
    BALL = "1",
}
function PVEMiniGameView:create(data)
    local view = PVEMiniGameView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"PVEMiniGameView.ccbi",0,nil,true,{"onClickBtnGo","onClickBtnGiveUp"})
    if view:initView(data) then
       return view
    end
end

function PVEMiniGameView:initView(data)
    registerTouchHandler(self)
    self.ctrl = require("game.PVE2023.PVEExplore.PVEExploreCtl")
    self.config = self.ctrl:getEventConfig(data.eventId)
    self.data = data
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1,getLang("9461628"))--前往
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2,getLang("132200"))--放弃
    self.ui.m_lb1:setString(getLang(self.config.result_dialog))
    self.ui.m_lb2:setString(getLang("164838"))
    self.ui.m_lbTitle:setString(getLang(self.config.name))
     --描述
     self.ui.m_lbDesc:setString(getLang(self.config.result_dialog))
    --小游戏图片
    local pngName =  (self.config.pic or "")..".png"
    self.ui.m_nodeMonster:removeAllChildren()
    self.ui.m_nodeMonster:addChild(  CCLoadSprite:call("createSprite",pngName))
   
    --可能获得的奖励
    self.rewardId = self:getRewardId()
    TableViewSmoker:createView(self.ui, "m_nodeTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
    self:getRewardBack()
    return true
end
function PVEMiniGameView:getRewardId()
    if not  self.config then
        return 
    end
    if  self.config.reward then
        return self.config.reward 
    end
    if  self.config.para1 == GAME_TYPE.BALL then
        --小球游戏
        local PVEBallGameCtl = require("game.PVE2023.PVEExplore.pveBallGame.PVEBallGameCtl").getInstance()
        local ballGameconfig = PVEBallGameCtl:getGameConfig()
        local levelConfig = ballGameconfig:getLevelConfigByLv( self.data.configId)
        return levelConfig.reward
    end
end
function PVERewardView:getRewardBack()
    if not self.rewardId  or   self.rewardId  == "" then return end
    local rwdData = GlobalData:call("getCachedRewardData",  self.rewardId )
    rwdData = arrayToLuaTable(rwdData)  
    if  table.isNilOrEmpty(rwdData) and  not self.isReqReward then
        GlobalData:call("checkAndRequestRewardData", self.rewardId)
        self.isReqReward = true
        return
    end
    TableViewSmoker:refreshTableView(self.ui, "m_nodeTableView", rwdData)
end
--放弃
function PVEMiniGameView:onClickBtnGiveUp( )
    self.ctrl:reqExploreFinish(0)
    PopupViewController:call("removePopupView", self)
end
--前往
function PVEMiniGameView:onClickBtnGo()
    if self.config.para1 == GAME_TYPE.HIT_BALL then
       require("game.PVE2023.PVEExplore.pveHitBall.PVEHitBallCtr"):getInstance():openMainView(self.data)
    elseif self.config.para1 == GAME_TYPE.BALL then
        require("game.PVE2023.PVEExplore.pveBallGame.PVEBallGameCtl"):getInstance():openMainView(self.data)
    end
    PopupViewController:call("removePopupView", self)
end
function PVEMiniGameView:onEnter()
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
    registerScriptObserver(self, self.getRewardBack, 'MSG_GET_REWARD_DETAIL_BACK')  
end
function PVEMiniGameView:onExit( ... )
	-- body
    CCCommonUtilsForLua:call("setHardExitEnabled", true) 
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function PVEMiniGameView:onTouchBegan(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        return true
    end

    return false
end

function PVEMiniGameView:onTouchMoved(x, y)

end

function PVEMiniGameView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        -- self:call("closeSelf")
    end
end

return PVEMiniGameView