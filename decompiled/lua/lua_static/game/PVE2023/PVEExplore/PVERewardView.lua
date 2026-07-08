--pve探索出奖励
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local PVERewardView = class("PVERewardView",
    function ( )
        return PopupBaseView:create()
    end)

PVERewardView.__index = PVERewardView


function PVERewardView:create(data)
    local view = PVERewardView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"PVERewardView.ccbi",0,nil,true,{"onClickBtnReward"})
    if view:initView(data) then
        return view
    end
end

function PVERewardView:initView(data)
    self.ctrl = require("game.PVE2023.PVEExplore.PVEExploreCtl")
    local eventConfig = self.ctrl:getEventConfig(data.eventId)
    self.ui.m_lb1:setString(getLang(eventConfig.result_dialog))
    self.ui.m_lbTitle:setString(getLang(eventConfig.name))
    --描述
    self.ui.m_lbDesc:setString(getLang(eventConfig.description))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1,getLang("623211"))
    --可能获得的奖励
    TableViewSmoker:createView(self.ui, "m_nodeTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
    self.rewardId = data.configId
    self:getRewardBack()
    return true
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
-- 领奖
function PVERewardView:onClickBtnReward()
    self.ctrl:reqExploreFinish(1)
    PopupViewController:call("removePopupView", self)
end
function PVERewardView:onEnter()
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
    registerScriptObserver(self, self.getRewardBack, 'MSG_GET_REWARD_DETAIL_BACK')  
end
function PVERewardView:onExit()
    CCCommonUtilsForLua:call("setHardExitEnabled", true)
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end
return PVERewardView