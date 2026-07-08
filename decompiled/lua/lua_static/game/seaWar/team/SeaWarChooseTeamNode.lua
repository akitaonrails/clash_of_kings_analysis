-- 新海域阵营node
local SeaWarChooseTeamNode = class("SeaWarChooseTeamNode", function()
    return cc.Layer:create()
end)

function SeaWarChooseTeamNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self, "SeaWarChooseTeamNode.ccbi", 0, nil, true,
    nil)
    self:initNode()
end

function SeaWarChooseTeamNode:refreshCell( info, idx )
    self.info = info 
    self.type = info.type
    self.idx = idx
    local name = self.swCtrl:getUnionNameById(self.info.unionId)
    self.ui.m_lblTeamName:setString(name)
    self.ui.m_sprSelected:setVisible(info.isSelfCamp)
end

function SeaWarChooseTeamNode:initNode()
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
end

function SeaWarChooseTeamNode:onTouchBegan(x, y)
    -- self.m_isMove = false
    self.touchPoint = ccp(x, y)
    if touchInside(self.ui.m_sprKing2, x, y) then
        return true
    end
    return false
end

function SeaWarChooseTeamNode:onTouchMoved(x, y)
    
end

function SeaWarChooseTeamNode:onTouchEnded(x, y)
    if  isTouchInside(self.ui.m_sprKing2, x, y) 
    and ccpDistance(self.touchPoint, ccp(x, y)) <= 10 
    and not self.info.isSelfCamp then
        if self.info.muid ~= utils.getSelfUid() then
            LuaController:flyHint("", "", getLang("146002")) 
        else
            local function confirm()
                local params = {
                    toUnion = self.info.unionId
                }
                self.swCtrl:reqFightKingChangeCampUnion(params)
            end
            local unionName = self.swCtrl:getUnionNameById(self.info.unionId)
            YesNoDialog:show(getLang("52045247") .. unionName , confirm)
        end
    end
end

return SeaWarChooseTeamNode