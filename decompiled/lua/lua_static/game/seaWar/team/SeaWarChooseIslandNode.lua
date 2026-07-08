-- 新海域海岛tab node
local SeaWarChooseIslandNode = class("SeaWarChooseIslandNode", function()
    return cc.Layer:create()
end)

function SeaWarChooseIslandNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self, "SeaWarChooseIslandNode.ccbi", 0, nil, true,
    nil)
    self:initNode()
end

function SeaWarChooseIslandNode:refreshCell( info, idx )
    self.info = info
    self.idx = idx + 1

    self.ui.m_spr2:setVisible(info.sIdx == self.idx)
    self.ui.m_sprIsland:setVisible(info.type ~= 1)
    local name = ""
    if info.type == 1 then
        name = getLang("80000283")
    else
        name = self.swCtrl:getCampNameById(self.info.campId)
        local icon = self.swCtrl:getCampPicById(self.info.campId)
        self.swCtrl:updateCampOccupyNode(self.info.campId, self.info.unionId, nil, self.ui.m_sprIsland)
    end
    
    self.ui.m_lblName:setString(name)
    self.canTouch = info.sIdx ~= self.idx
end

function SeaWarChooseIslandNode:initNode()
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
end

function SeaWarChooseIslandNode:onTouchBegan(x, y)
    self.m_isMove = false
    self.m_touchPos = ccp(x, y)
    if self.canTouch and touchInside(self.ui.m_spr1, x, y) then
        return true
    end
    return false
end

function SeaWarChooseIslandNode:onTouchMoved(x, y)
    if self.canTouch and isTouchInside(self.ui.m_spr1, x, y) then
		local dis = math.abs(self.m_touchPos.x - x)
		if dis > 10 then
    		self.m_isMove = true
    	end
    end
end

function SeaWarChooseIslandNode:onTouchEnded(x, y)
    if  self.canTouch 
    and isTouchInside(self.ui.m_spr1, x, y) 
    and not self.m_isMove then
        local sIdx = self.idx
        local tbl = {
            sIdx = sIdx
        }
        gNotifierCenter:trigger("MsgUpdateSeaWarStatisticsTab", tbl)
    end
end

return SeaWarChooseIslandNode