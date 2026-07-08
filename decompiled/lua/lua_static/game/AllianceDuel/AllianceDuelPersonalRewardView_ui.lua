----------------------------
-- Author: Elex
-- Date: 2019-10-22 Tuesday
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
local AllianceDuelPersonalRewardView_ui = class("AllianceDuelPersonalRewardView_ui")

--#ui propertys


--#function
function AllianceDuelPersonalRewardView_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelPersonalRewardView_ui.new()
	CustomUtility:LoadUi("AllianceDuelPersonalRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceDuelPersonalRewardView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "623908")
	LabelSmoker:setText(self.m_desLabel, "623911")
end

function AllianceDuelPersonalRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelPersonalRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelPersonalRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.AllianceDuel.AllianceDuelPersonalRewardCell", 1, 5, "AllianceDuelPersonalRewardCell")
end

function AllianceDuelPersonalRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceDuelPersonalRewardView_ui

