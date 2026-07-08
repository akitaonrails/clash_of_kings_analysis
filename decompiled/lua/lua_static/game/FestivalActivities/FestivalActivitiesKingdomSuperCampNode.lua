
local FestivalActivitiesKingdomSuperCampNode = class("FestivalActivitiesKingdomSuperCampNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesKingdomSuperCampNode_ui"

-- ActvityId: 57418
-- Type: 34

function FestivalActivitiesKingdomSuperCampNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
end

function FestivalActivitiesKingdomSuperCampNode:create(actId, ccb_ui)
	local node = FestivalActivitiesKingdomSuperCampNode.new(actId, shareId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesKingdomSuperCampNode:initNode( )
	return true
end

function FestivalActivitiesKingdomSuperCampNode:initBase()
	Dprint('FestivalActivitiesKingdomSuperCampNode:initBase', self.actId)
	CCLoadSprite:call('loadDynamicResourceByName', 'SuperCamp_face')
	local _bgName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")

	local bg = nil
	if _bgName and _bgName ~= "" then
		if CCLoadSprite:call("getSF", _bgName .. ".png") then 
			bg = CCLoadSprite:createSprite(_bgName .. ".png")
		end
	end
	if bg == nil then
		bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
		bg:setScale(0.85)
	end		
	self.ui.m_bgNode:removeAllChildren()
	self.ui.m_bgNode:addChild(bg)

	local _items = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "item")
	if _items then
		local _tableData = {}
		for k,v in ipairs(string.split(_items, ';') or {}) do
			local _cell = {quiz = true, itemId = v}
			table.insert(_tableData, _cell)
		end
		self.ui:setTableViewDataSource("m_listTableView", _tableData)
	end
end

-- 点击信息
function FestivalActivitiesKingdomSuperCampNode:onClickBtnInfo()
	local text = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(text))
	PopupViewController:addPopupView(view)	
end

function FestivalActivitiesKingdomSuperCampNode:onClickGoto()
    local cmd = Drequire("game.command.IFFindResTileCmd").create(10, 1)
	cmd:send()
	PopupViewController:call("removeLastPopupView")
end

return FestivalActivitiesKingdomSuperCampNode