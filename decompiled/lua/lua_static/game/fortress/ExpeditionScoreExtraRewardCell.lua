-- 远征积分额外奖励cell
local ExpeditionScoreExtraRewardCell = class("ExpeditionScoreExtraRewardCell",
	function()
		return cc.Layer:create()
	end
)


function ExpeditionScoreExtraRewardCell:create(idx)
	local cell = ExpeditionScoreExtraRewardCell.new()
	Drequire("game.fortress.ExpeditionScoreExtraRewardCell_ui"):create(cell)
	return cell
end

function ExpeditionScoreExtraRewardCell:refreshCell(info, idx)
	self.ui.m_desLabel1:setColor(cc.c3b(255,255,255))
	self.ui.m_desLabel2:setColor(cc.c3b(255,255,255))
	self.ui.m_desLabel1:setString("")
	self.ui.m_desLabel2:setString("")
	self.ui.m_iconNode:removeAllChildren()

	local value = info.value
	if value then
		self.ui.m_desLabel1:setString(getLang("624936", info.star)) 
		if info.maxStar < info.star then
			self.ui.m_desLabel1:setColor(cc.c3b(255,255,255))
			self.ui.m_desLabel2:setColor(cc.c3b(255,255,255))
		else
			self.ui.m_desLabel1:setColor(cc.c3b(255,226,65))
			self.ui.m_desLabel2:setColor(cc.c3b(255,226,65))
		end
		local colorStr = CCCommonUtilsForLua:call("getToolBgByColor", tonumber(CCCommonUtilsForLua:call("getPropById", tostring(value.id), "color")) or 0)
		local colorSpr = CCLoadSprite:call("createSprite", colorStr)
		local icon = CCCommonUtilsForLua:call("getIcon", tostring(value.id))
		local spr = CCLoadSprite:call("createSprite", icon)
		spr:setAnchorPoint(cc.p(0.5, 0.5))
		CCCommonUtilsForLua:call("setSpriteMaxSize", colorSpr, 38, true)
		CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 38, true)
		self.ui.m_iconNode:addChild(colorSpr)
		self.ui.m_iconNode:addChild(spr)
		local dialog = CCCommonUtilsForLua:call("getPropById", tostring(value.id), "name")
		self.ui.m_desLabel2:setString(string.format("%s X %s", getLang(dialog), value.num or ""))
	end
end

function ExpeditionScoreExtraRewardCell:onEnter( ... )

end

function ExpeditionScoreExtraRewardCell:onExit( ... )

end

return ExpeditionScoreExtraRewardCell