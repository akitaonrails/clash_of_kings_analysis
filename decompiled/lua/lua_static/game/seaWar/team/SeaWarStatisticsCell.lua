-- 新海域阵营统计详情cell
local SeaWarStatisticsCell = class("SeaWarStatisticsCell", function() return cc.Layer:create() end)

function SeaWarStatisticsCell:create()
    local view = SeaWarStatisticsCell.new()
    Drequire("game.seaWar.team.SeaWarStatisticsCell_ui"):create(view)
    view:initCell()
    return view
end

function SeaWarStatisticsCell:initCell()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
end

function SeaWarStatisticsCell:refreshCell( data, idx )
    self.ui.m_sprIsland:setVisible(data.type == 2)
    if data.type == 2 then
        local score = self.swCtrl:getClientShowPoint(tonumber(data.score))
        local name = self.swCtrl:getCampNameById(data.campId)
        self.swCtrl:updateCampOccupyNode(data.campId, data.unionId, nil, self.ui.m_sprIsland)
        self.ui.m_lblName:setString(name)
        self.ui.m_scoreTxt:setString(getLang("682239", CC_ITOA_K(score)))
    else
        self.ui.m_lblName:setString(string.format("(#%s)%s", data.sid, data.u_info.name))
        self.ui.m_scoreTxt:setString(getLang("45000809", CC_ITOA_K(atoi(data.score))))
    end
end

function SeaWarStatisticsCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if touchInside(self.ui.m_bg, x, y) then
        return true
    end
    return false
end

return SeaWarStatisticsCell