-- 士兵技能洗练Cell
local ArmySkillRefineCell = class("ArmySkillRefineCell",
    function()
        return cc.Layer:create()
    end
)

ArmySkillRefineCell.__index = ArmySkillRefineCell

function ArmySkillRefineCell:create(data)
    local ret = ArmySkillRefineCell.new()
	Drequire("game.army.ArmySkillRefineCell_ui"):create(ret)
	if ret:initView(data) then
		return ret
    end
    return nil
end

function ArmySkillRefineCell:initView(data)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function ArmySkillRefineCell:refreshCell(data, idx)
    -- dump(data, "ArmySkillRefineCell:refreshCell", 10)
    -- type 0:自己的属性，1:重训属性  2:箭头
    self.ui.m_node1:setVisible(data.type ~= 2)
    self.ui.m_node2:setVisible(data.type == 2)
    self.ui.m_nodeLock:setVisible(data.type == 0)
    self.data = data
    self.type = data.type
    self.armyType = data.armyType
    if self.type ~= 2 then 
        self.ui.m_lblDes1:setString(data.name or "")
        self.ui.m_lblDes2:setString(data.maxDes or "")
        self.ui.m_sprLock1:setVisible(data.isLock == "1")
        self.ui.m_sprLock2:setVisible(data.isLock == "0")
    end
end

function ArmySkillRefineCell:onTouchBegan(x, y)
    if self.isAutoChoose == 1 then
        return false
    end
    if isTouchInsideVis(self.ui.m_sprLockBg, x, y) 
    and self.type == 0 then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function ArmySkillRefineCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end    
    self.ui.m_sprLock1:setVisible(not self.ui.m_sprLock1:isVisible())
    self.ui.m_sprLock2:setVisible(not self.ui.m_sprLock2:isVisible())
    ArmyController:reqSeniorRedefineLockData(self.armyType, self.data.effectId)
end

function ArmySkillRefineCell:updateAutoRedefineStatus(dict)
    local tbl = dictToLuaTable(dict)
    self.isAutoChoose = atoi(tbl.isAutoChoose)
end

function ArmySkillRefineCell:onEnter()
    registerScriptObserver(self, self.updateAutoRedefineStatus, "MsgArmySkillAutoRefine")
end

function ArmySkillRefineCell:onExit()
    unregisterScriptObserver(self, "MsgArmySkillAutoRefine")
end

return ArmySkillRefineCell
