----------------------------
-- Author: Elex
-- Date: 2020-09-02 Wednesday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local KingReturnWaysIntroductionCell_ui = class("KingReturnWaysIntroductionCell_ui")

--#ui propertys


--#function
function KingReturnWaysIntroductionCell_ui:create(owner, viewType, paramTable)
	local ret = KingReturnWaysIntroductionCell_ui.new()
	CustomUtility:LoadUi("KingReturnWaysIntroductionCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingReturnWaysIntroductionCell_ui:initLang()
end

function KingReturnWaysIntroductionCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnWaysIntroductionCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnWaysIntroductionCell_ui:onClickBtnGetRewad(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGetRewad", pSender, event)
end

function KingReturnWaysIntroductionCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function KingReturnWaysIntroductionCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingReturnWaysIntroductionCell_ui

