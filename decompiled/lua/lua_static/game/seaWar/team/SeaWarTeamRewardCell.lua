-- -- 新海域分组海王奖励展示cell
local SeaWarTeamRewardCell = class("SeaWarTeamRewardCell", function() 
    return cc.Layer:create() 
end)

function SeaWarTeamRewardCell:create(tid, idx)
    local view = SeaWarTeamRewardCell.new()
    Drequire("game.seaWar.team.SeaWarTeamRewardCell_ui"):create(view)
    view:initCell(tid, idx)
    return view
end

function SeaWarTeamRewardCell:initCell(tid, idx)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
    self:refreshCell(tid, idx)
end

function SeaWarTeamRewardCell:refreshCell( data, idx )
    self.data = data
    self.type = atoi(data.type)
    self.ui.m_node1:setVisible(self.type == 1)
    self.ui.m_node2:setVisible(self.type == 2)
    self.ui.m_node3:setVisible(self.type == 3)
    
    if self.type == 1 then
        self.ui.m_nameLabel1:setString(getLang(data.title))
        self.ui.m_nodeReward:removeAllChildren()
        local n1 = utils.getMultiRewardNode(data.reward,{500,"icon_kuang.png",
                80,100,1,{cc.c3b(255, 255, 255),18} , 6})
        self.ui.m_nodeReward:addChild(n1)   
    elseif  self.type == 3 then
        self.ui.m_nameLabel3:setString(getLang("140782", data.rank))
        self.ui.m_nodeReward3:removeAllChildren()

        local function doRefresh(rwdData, rewardId)
            if rewardId == data.reward then
                local n1 = utils.getMultiRewardNode(rwdData,{500,"icon_kuang.png",
                80,100,1,{cc.c3b(255, 255, 255),18} , 6})
                self.ui.m_nodeReward3:addChild(n1)   
            end
        end

        XEvtTimer:getRewardById(data.reward, function (rwdData, rewardId)
            doRefresh(rwdData, rewardId)
        end)
    end
end

return SeaWarTeamRewardCell