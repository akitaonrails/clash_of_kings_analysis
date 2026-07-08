----------------------------
-- Author: Elex
-- Date: 2019-07-30 Tuesday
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
local SuperCampRewardView_ui = class("SuperCampRewardView_ui")

--#ui propertys


--#function
function SuperCampRewardView_ui:create(owner, viewType, paramTable)
	local ret = SuperCampRewardView_ui.new()
	CustomUtility:LoadUi("SuperCampRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SuperCampRewardView_ui:initLang()
end

function SuperCampRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SuperCampRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SuperCampRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardsTableView", "game.CivFortress.Barrack.SuperCampRewardCell", 1, 3, "SuperCampRewardCell")
end

function SuperCampRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SuperCampRewardView_ui

