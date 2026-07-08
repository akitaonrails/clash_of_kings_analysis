----------------------------
-- Author: Elex
-- Date: 2020-11-25 Wednesday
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
local FestivalActDragonRewardView_ui = class("FestivalActDragonRewardView_ui")

--#ui propertys


--#function
function FestivalActDragonRewardView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActDragonRewardView_ui.new()
	CustomUtility:LoadUi("FestivalActDragonRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActDragonRewardView_ui:initLang()
end

function FestivalActDragonRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActDragonRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActDragonRewardView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FestivalActDragonRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActDragonRewardCell", 1, 10, "FestivalActDragonRewardCell")
end

function FestivalActDragonRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActDragonRewardView_ui

