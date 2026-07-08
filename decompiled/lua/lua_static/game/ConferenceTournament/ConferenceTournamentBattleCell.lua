-- 联盟锦标赛战斗cell
local ConferenceTournamentBattleCell = class("ConferenceTournamentBattleCell",
	function()
		return cc.Layer:create()
	end
)

function ConferenceTournamentBattleCell:create(data, idx)
	local cell = ConferenceTournamentBattleCell.new()
	Drequire("game.ConferenceTournament.ConferenceTournamentBattleCell_ui"):create(cell)
	cell:initView(data, idx)
	return cell
end

function ConferenceTournamentBattleCell:initView(data, idx)
	self.ctCtrl = require("game.ConferenceTournament.ConferenceTournamentController").getInstance()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
	self:refreshCell(data, idx)
end

function ConferenceTournamentBattleCell:refreshCell(data, idx)
	self.data = data
	self.idx = idx
	self.ui.m_node1:setVisible(idx == 1)
	self.ui.m_node2:setVisible(idx ~= 1)
	self.ui.m_bBg:setVisible(idx % 2 ~= 0)
	self.ui.m_sBg:setVisible(idx % 2 ~= 0)
	self.ui.m_bOwnBg1:setVisible(false)
	self.ui.m_sOwnBg1:setVisible(false)
	self.ui.m_bOwnBg2:setVisible(false)
	self.ui.m_sOwnBg2:setVisible(false)
	
	local allianceStr1, allianceStr2 = "", ""
	local power1, power2 = "", ""
	if not table.isNilOrEmpty(data[1]) then
		allianceStr1 = string.format("%s.    %s", data[1].index, data[1].name or "")
		power1 = data[1].power or ""
		self.ui.m_bOwnBg1:setVisible(utils.getSelfUid() == data[1].uid)
		self.ui.m_sOwnBg1:setVisible(utils.getSelfUid() == data[1].uid)
	end

	if not table.isNilOrEmpty(data[2]) then
		allianceStr2 = string.format("%s.    %s", data[2].index, data[2].name or "")
		power2 = data[2].power or ""
		self.ui.m_bOwnBg2:setVisible(utils.getSelfUid() == data[2].uid)
		self.ui.m_sOwnBg2:setVisible(utils.getSelfUid() == data[2].uid)
	end

	self.ui.m_lblBDes1:setString(allianceStr1)
	self.ui.m_lblBDes2:setString(allianceStr2)
	self.ui.m_lblBDes3:setString(power1)
	self.ui.m_lblBDes4:setString(power2)
	self.ui.m_lblSDes1:setString(allianceStr1)
	self.ui.m_lblSDes2:setString(allianceStr2)
	self.ui.m_sprB:setVisible(power1 ~= "")
	self.ui.m_sprS:setVisible(power2 ~= "")

	self.ui.m_node1:setScale(1.0)
	self.ui.m_node1:stopAllActions()
	if idx == 1 then
		local sc1 = cc.ScaleTo:create(0.2, 1.1)
		local sc2 = cc.ScaleTo:create(0.1, 1.0)
		self.ui.m_node1:runAction(cc.Sequence:create(sc1, sc2))
	end
end

function ConferenceTournamentBattleCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
	if (self.ui.m_node1:isVisible() 
	    and (isTouchInside(self.ui.m_bOwnBg1, x, y) 
	       or isTouchInside(self.ui.m_bOwnBg2, x, y)))
	  or (self.ui.m_node2:isVisible() 
		and (isTouchInside(self.ui.m_sOwnBg1, x, y) 
			or isTouchInside(self.ui.m_sOwnBg2, x, y))) then
        return true
	end
	
    return false
end

function ConferenceTournamentBattleCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function ConferenceTournamentBattleCell:onTouchEnded(x, y)
	if self.touchMoved then
        return
	end

	if (self.ui.m_node1:isVisible() 
		and isTouchInside(self.ui.m_bOwnBg1, x, y))
	or (self.ui.m_node2:isVisible() 
		and isTouchInside(self.ui.m_sOwnBg1, x, y))  then
		self:openRoleInfoView(1)
	elseif (self.ui.m_node1:isVisible() 
		and isTouchInside(self.ui.m_bOwnBg2, x, y))
	or (self.ui.m_node2:isVisible() 
		and isTouchInside(self.ui.m_sOwnBg2, x, y)) then
		self:openRoleInfoView(2)
	end
end

function ConferenceTournamentBattleCell:openRoleInfoView(index)
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("RoleInfoView"), "name")
	dict:setObject(CCString:create(self.data[index] and self.data[index].uid), "uid")
	LuaController:call("openPopViewInLua", dict)
end

function ConferenceTournamentBattleCell:onEnter( ... )

end

function ConferenceTournamentBattleCell:onExit( ... )

end

return ConferenceTournamentBattleCell