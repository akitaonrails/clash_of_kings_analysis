-- 新海域阵营统计积分界面cell
local SeaWarStatisticsPointsCell = class("SeaWarStatisticsPointsCell", function() 
    return cc.Layer:create() 
end)

function SeaWarStatisticsPointsCell:create()
    local view = SeaWarStatisticsPointsCell.new()
    Drequire("game.seaWar.team.SeaWarStatisticsPointsCell_ui"):create(view)
    view:initCell()
    return view
end

function SeaWarStatisticsPointsCell:initCell()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
end

function SeaWarStatisticsPointsCell:refreshCell( data, idx )
    self.data = data
    self.ui.m_nodeTeam:removeAllChildren()
    local posXS = - (#data.camps - 1) * 50 / 2
    self.ui.m_nodeTeam:removeAllChildren()
    for k, v in ipairs(data.camps or {}) do
        self:createCampNode(data.unionId, v, posXS, k)
    end
    self.ui.m_lbl1:setString(idx+1)
    self.ui.m_lbl2:setString(CC_CMDITOA(tonumber(data.score)))
end

function SeaWarStatisticsPointsCell:createCampNode(unionId, campId, posXS, k)
    local node = cc.Node:create()
    local occupySpr1 = CCLoadSprite:createSprite("blank.png")
    local occupySpr2 = CCLoadSprite:createSprite("blank.png")
    self.swCtrl:updateCampOccupyNode(campId, unionId, occupySpr1, occupySpr2)
    node:addChild(occupySpr1)
    node:addChild(occupySpr2)
    node:setScale(0.5)
    node:setPositionX(posXS + (k-1)*50)
    self.ui.m_nodeTeam:addChild(node)
end

return SeaWarStatisticsPointsCell