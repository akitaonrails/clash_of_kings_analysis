local FightForThroneEndCell = class("FightForThroneEndCell", cc.TableViewCell)

function FightForThroneEndCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"FightForThroneEndCell.ccbi",0,nil,true,{"onClickRank"})
    self:initCell()
end

function FightForThroneEndCell:initCell()
    self.ctrl = require("game.WelfareIntegrate.FightForThrone.FightForThroneController").getInstance()
    self.m_info = self.ctrl:getInfo()
end

function FightForThroneEndCell:refreshCell(infoData, idx )
    self.m_data = infoData

    local info = self.m_info.occupyDetail
    if not info then return end
    self.ui.m_lbOccupyDesc:setString(getLang("52793413"))
    self.ui.m_occupyTxt:setString(getLang("52793425"))
    self.ui.m_occupyName:setString(info.name)
    self.ui.m_kingdomTxt:setString(getLang("52793440"))
    local occupyAllianceStr = ""
    if info.currentOccupy then
        occupyAllianceStr = string.format("#%s %s", info.currentOccupy.serverId, info.currentOccupy.abbr)
    end
    self.ui.m_occupyAlliance:setString(occupyAllianceStr)
    local headNode = self.ui.m_headNode
    headNode:removeAllChildren()
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, info.pic, info.picfraId, info.picVer, 100)
    headNode:addChild(head)
    local rankStr = atoi(self.m_info.myRank)
    self.ui.m_endRewardTip:setVisible(rankStr <= 0)
    if rankStr <= 0 then
        rankStr = getLang("52793456")
    else
        self:checkRewardId()
    end
    self.ui.m_endRankNum:setString(rankStr)
    local numPosX = self.ui.m_endRankTxt:getPositionX() + self.ui.m_endRankTxt:getContentSize().width + 5
    self.ui.m_endRankNum:setPositionX(numPosX)
end

function FightForThroneEndCell:checkRewardId()
    local rId = self.m_info.myReward
    if not rId then return end
    local reward = GlobalData:call("getCachedRewardData", rId)
    if reward == nil then
        GlobalData:call("requestRewardData", rId)

        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if rId and rId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(rId))
                local rwdData = arrayToLuaTable(reward)
                self:refreshRewardView(rwdData)
            end
        end
    
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        local rwdData = arrayToLuaTable(reward)
        self:refreshRewardView(rwdData)
    end
end

function FightForThroneEndCell:refreshRewardView(rwdData)
    local rewardData = {}
    if rwdData then
        for k, v in pairs(rwdData) do
            rewardData[#rewardData + 1] = v
        end	
    end

    self.ui.m_layerReward:removeAllChildren()
    local width = #rewardData * 100
    if width > 460 then
        width = 460
    end

    local tn = utils.getMultiRewardNode(rewardData,{width,"icon_kuang.png",
    94,100,0.85,{cc.c3b(255, 255, 255),16},8})
    self.ui.m_layerReward:addChild(tn)
end

function FightForThroneEndCell:onClickRank()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.WelfareIntegrate.FightForThrone.FightForThroneRankView"):create()
    PopupViewController:addPopupView(view)
end

return FightForThroneEndCell