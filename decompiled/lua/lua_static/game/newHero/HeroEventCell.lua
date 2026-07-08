--HeroEventCell

local HeroEventCell = class("HeroEventCell",
	function ()
		return cc.Node:create()
	end)

HeroEventCell.__index = HeroEventCell


function HeroEventCell:create(heroId,idx)
	local node = HeroEventCell.new()
	self.m_heroId = heroId
	self.m_idx = idx
	require("game.newHero.HeroEventCell_ui"):create(node,1)

	if node:initView(data,heroId) then
		return node

	else
		return nil
	end
end


function HeroEventCell:initView()	
	local info HeroController:call("getInstance"):call("getHeroInfoByHeroId",self.m_heroId)
	if info==nil then
		return false
	end
	local minfo = HeroController:call("getInstance"):call("getMyHeroInfoByGroup",info:call("getGroupId"))
	if minfo == nil then return false end

	local einfo = info:call("getUpEventInfoByIdx",self.m_idx)
	if einfo == nil then
		return false
	end

	local label1=""
	local left = minfo:call("getEventLeftCntByIdx",self.m_idx)
	local total = einfo:call("getCount")
	local low = total - left
	now = math.max(0,now)
	lobel1 = CC_ITOA(total)
	self.ui.m_proLabel:setString(label1)

    local w1 = self.ui.m_desLabel:getContentSize().width * self.ui.m_desLabel:getScaleX()
    local w2 = self.m_proLabel:getContentSize().width * self.ui.m_proLabel:getScaleX()

    local tw = w1+w2
    self.ui.m_desLabel:setPositionX(-tw * 0.5 +w1)
    self.ui.m_desLabel:setPositionX(self.ui.m_desLabel:getPositionX())

    if left > 0 then
    	self.ui.m_proLabel:setColor(cc.c3b(236, 39, 0))
    else
    	self.ui.m_proLabel:setColor(cc.c3b(241, 196, 94))
    end

	return true
end

return HeroEventCell
