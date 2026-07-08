--[[ 
	怪物大军攻城
	2019.6.10	Awen
 ]]
local FestivalActivitiesMonsterTeamNode = class("FestivalActivitiesMonsterTeamNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesMonsterTeamNode_ui"

function FestivalActivitiesMonsterTeamNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
end

function FestivalActivitiesMonsterTeamNode:create(actId, ccb_ui)
	local node = FestivalActivitiesMonsterTeamNode.new(actId, shareId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesMonsterTeamNode:initNode( )
	return true
end

function FestivalActivitiesMonsterTeamNode:initBase()
	Dprint('FestivalActivitiesMonsterTeamNode:initBase', self.actId)
	CCLoadSprite:call('loadDynamicResourceByName', 'MonsterTeam_face')
	local _bgName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")

	local bg = nil
	if _bgName and _bgName ~= "" then
        if CCLoadSprite:call("getSF", _bgName .. ".png") then 
			bg = CCLoadSprite:createSprite(_bgName .. ".png")
		end
	end
	if bg == nil then
		CCLoadSprite:call("doResourceByCommonIndex", 506, true)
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
function FestivalActivitiesMonsterTeamNode:onClickBtnInfo()
    local text = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(text))
    PopupViewController:addPopupView(view)	
end

return FestivalActivitiesMonsterTeamNode