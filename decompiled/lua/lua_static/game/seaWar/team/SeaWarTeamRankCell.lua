-- 新海域阵营排行cell
local SeaWarTeamRankCell = class("SeaWarTeamRankCell",
    function()
        return cc.Layer:create()
    end
)

SeaWarTeamRankCell.__index = SeaWarTeamRankCell

function SeaWarTeamRankCell:create(data)
    local ret = SeaWarTeamRankCell.new()
	Drequire("game.seaWar.team.SeaWarTeamRankCell_ui"):create(ret)
	if ret:initView(data) then
		return ret
    end
    return nil
end

function SeaWarTeamRankCell:initView(data)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function SeaWarTeamRankCell:refreshCell(data, idx)
    -- dump(data, "SeaWarTeamRankCell:refreshCell", 10)
    self.data = data
    self.parent = data.parent
    local pos = atoi(data.pos) + 1
    local config = self.swCtrl.camConfig[pos]
    self.ui["m_spr9Bgk"]:setVisible(false)
    for k=1, 8 do
        self.ui["m_spr9Bg" .. k]:setVisible(false)
    end

    local tag = string.sub(data.unionId, 6, 6)
    self.ui["m_spr9Bg" .. tag]:setVisible(true)
    
    self.ui.m_lbl1:setString(getLang(config.name))
    self.ui.m_lbl2:setString(self.data.size)
    self.ui.m_lbl3:setString(CC_CMDITOA(tonumber(self.data.power)))
    self.isKing = self.data.unionId == "fk_u_k"
    self.ui.m_sprKing1:setVisible(self.isKing)
    self.ui.m_sprKing2:setVisible(not self.isKing)
    self.ui.m_sprOwn:setVisible(self.data.isSelfCamp)
    self.ui.m_lblTeamName:setString(self.swCtrl:getUnionNameById(self.data.unionId))
    if self.m_tableNode then
        self.m_tableNode:removeFromParent()
        self.m_tableNode=nil 
    end
end

function SeaWarTeamRankCell:onEnter()
    
end

function SeaWarTeamRankCell:onExit()
    
end

function SeaWarTeamRankCell:onTouchBegan(x, y)
    self.m_touchPoint = cc.p(x, y)
    
    if self.parent:isVisible() 
    and isTouchInsideVis(self.ui.m_touchLayer, x, y)
    and not self.isKing 
    and self.data.isSelfCamp 
    and self.swCtrl.curSub2 == "ksvsks_prepare" 
    and self.data.carry1v7 then 
        local curView = PopupViewController:call("getCurrentPopupView")
        if curView and not self.m_tableNode then
            local params = {
                campId = self.data.campId,
                unionId = self.data.unionId,
                muid = self.data.muid,
            }
            self.m_tableNode = Drequire("game.seaWar.team.SeaWarChooseTeamTable"):create(params)
            curView:addChild(self.m_tableNode)
            local newPos = curView:convertToNodeSpace(cc.p(x, y))
            self.m_tableNode:setPosition(newPos)
            self.m_tableNode:setVisible(true)
        end
        return true
    else
        if self.m_tableNode then
            self.m_tableNode:removeFromParent()
            self.m_tableNode=nil 
        end
    end

    return false
end

function SeaWarTeamRankCell:onTouchMoved(x, y)
end

function SeaWarTeamRankCell:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if isTouchInsideVis(self.ui.m_touchLayer, x, y)  then
        
        -- SeaWarChooseTeamTable
    end
end

return SeaWarTeamRankCell
