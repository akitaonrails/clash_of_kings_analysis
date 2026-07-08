local cellSizeWidth = 550
local cellSizeHeight = 40
-------------------------------------------- CivilizationPrestigeBuffCell Start --------------------------------------------
local CivilizationPrestigeBuffCell = class("CivilizationPrestigeBuffCell", function()
    return cc.Layer:create()
end)

function CivilizationPrestigeBuffCell:create(idx)
    local ret = CivilizationPrestigeBuffCell.new()
    Drequire("game.civilization.prestige.CivilizationPrestigeBuffCell_ui"):create(ret)
    ret.startY = ret.ui.m_desNode:getPositionY()
    return ret
end

function CivilizationPrestigeBuffCell:refreshCell(info , idx)
	local feature = info.feature
	local nums = #feature
	local cellSize = cc.size(cellSizeWidth, cellSizeHeight * nums)
	self:setContentSize(cellSize)

	-- dump(info.reputationData, "CivilizationPrestigeBuffCell:refreshCell reputationData")
	local curLevel = feature[1].reputation_level
	local data = nil
	for _, v in pairs(info.reputationData) do
		if v.reputation_level == curLevel then
			data = v
		end
	end
	if data == nil then
		return
	end
	local title = ""
	if data.value then
        title = (getLang(data.dialog) .. getLang(data.value))
    else
        title = getLang(data.dialog)
    end
    local color = CivilizationController:getTitleColorByLevel(tonumber(curLevel))
    self.ui.m_desLabel:setString(title)
    self.ui.m_desLabel:setColor(color)
    self.ui.m_desLabel1:setString(title)
    self.ui.m_baseNode:setPositionY(cellSizeHeight * (nums - 1))
    self.ui.m_desNode:setPositionY(self.startY - cellSizeHeight * (nums-1) / 2)
	
	if curLevel == info.curLevel then
		self.ui.m_curBgsprite:setVisible(true)
		self.ui.m_curBgsprite:setContentSize(cellSize)
		self.ui.m_bgSprite:setVisible(false)
	elseif curLevel % 2 == 1 then
		self.ui.m_bgSprite:setVisible(false)
		self.ui.m_curBgsprite:setVisible(false)
		-- self.ui.m_curBgsprite:setContentSize(cellSize)
	else
		self.ui.m_bgSprite:setVisible(true)
		self.ui.m_bgSprite:setContentSize(cellSize)
		self.ui.m_curBgsprite:setVisible(false)
	end
	-- local baseNode = cc.Node:create()
	local offset = -170
	self.ui.m_iconNode:removeAllChildren()
	for index, buff in pairs(feature) do
		local baseNode = cc.Node:create()
        local spr = CCLoadSprite:createSprite(buff.effect_icon..".png")
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, cellSizeHeight, true)
        spr:setPositionX(offset - 24)
        baseNode:addChild(spr)
        -- local tmp = string.split(buff.effect, ";")
        buffText = getLang(buff.effect_dialog, buff.effectValue)
        
		-- local buffContent = cc.Label:createWithSystemFont(buffText, "Helvetica", 20, cc.size(0.0,0))
		local buffContent = cc.Marquee:createFull(buffText, {x=0, y=0, width=320, height=25}, 20, 10, cc.MARQUEE_STYLE_LEFT, cc.c3b(0, 0, 0), cc.TEXT_ALIGNMENT_LEFT, "Helvetica")
        buffContent:setColor(cc.c3b(0, 0, 0))
        buffContent:setAnchorPoint(cc.p(0, 0.5))
		buffContent:setPositionX(offset)
        baseNode:addChild(buffContent)

        self.ui.m_iconNode:addChild(baseNode)
        baseNode:setPositionY(cellSizeHeight * (1 - index))
	end
end

function CivilizationPrestigeBuffCell:onEnter()
end

function CivilizationPrestigeBuffCell:onExit()
end

-------------------------------------------- CivilizationPrestigeBuffCell End --------------------------------------------

return CivilizationPrestigeBuffCell