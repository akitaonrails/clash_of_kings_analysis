---昔日巨龙王者排行榜
local FestivalActDragonRankView = class("FestivalActDragonRankView", function()
    return PopupBaseView:create()
end)

function FestivalActDragonRankView:ctor(type,actId)
    Drequire("game.FestivalActivities.FestivalActDragonRankView_ui"):create(self, 0)
	self.controller = require("game.FestivalActivities.FestivalActDragonCtr").getInstance()
	self.actId = actId
    self.type = type
end

function FestivalActDragonRankView:create(type,actId)
	local node = FestivalActDragonRankView.new(type,actId)
	if node:initNode() then return node end

end

function FestivalActDragonRankView:initNode( )
   
    self.ui.m_textTitle2:setString(getLang(self.type == "OldDragonSearch" and "52044938" or "52044939"))
    --宝箱特效
    local particle = ParticleController:call("createParticle", "Feedback_1")
	particle:setContentSize(cc.size(1000, 1000))
	particle:setPositionType(1)
    self.ui.m_nodeEffect:addChild(particle)
    local uid = PlayerInfoController:getUid()
    self.controller:requestRankInfo(self.type,uid,"group")
    
    return true
end


function FestivalActDragonRankView:refreshUI()
 
     local selfRank = self.controller.rankData.selfRank
     self.ui.m_rankText:setString(tonumber(selfRank) == -1 and getLang("169098") or selfRank)
     local offest = self.ui.m_pTableView:getContentOffset()
     self.ui:setTableViewDataSource("m_pTableView", self.controller.rankData.rankList )
     if offest.y <= 0 then
        self.ui.m_pTableView:setContentOffset(cc.p(offest.x, offest.y))
     end
end
function FestivalActDragonRankView:onClickBack()
     PopupViewController:call("removePopupView", self)
end
function FestivalActDragonRankView:onClickBtnReward()
    if not self.rewardlist then
        self.rewardlist = {}
        local para = self.type == "OldDragonSearch" and "para1" or "para2"
        local para1 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,para)
        --para1 = "108100;256394|108100;256394|108100;256394"
        local tbl =  string.split(para1,"|")
        for i, v in ipairs(tbl) do
            local rewardStr = string.split(v,";")
            if #rewardStr >1 then
                local cellData = {title = getLang(rewardStr[1]),rewardId = rewardStr[2]}
                table.insert(self.rewardlist,cellData)
            end
        end
    end

    local data = {title = "176896",subTitle = "42600017",list = self.rewardlist}
    local view =  Drequire("game.FestivalActivities.FestivalActDragonRewardView"):create(data)
    PopupViewController:addPopupView(view)
end
function FestivalActDragonRankView:onEnter( )
    registerScriptObserver(self, self.refreshUI, "FestivalActDragonRank_refresh") 
end

function FestivalActDragonRankView:onExit( )
    self.controller:clearRankData()
     unregisterScriptObserver(self, "FestivalActDragonRank_refresh")
end

return FestivalActDragonRankView