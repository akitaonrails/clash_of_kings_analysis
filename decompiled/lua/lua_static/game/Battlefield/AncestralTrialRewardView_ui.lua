----------------------------
-- Author: Elex
-- Date: 2018-10-25 Thursday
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
local AncestralTrialRewardView_ui = class("AncestralTrialRewardView_ui")

--#ui propertys


--#function
function AncestralTrialRewardView_ui:create(owner, viewType, paramTable)
	local ret = AncestralTrialRewardView_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AncestralTrialRewardView_ui:initLang()
end

function AncestralTrialRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralTrialRewardView_ui:onTagButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTagButton1Click", pSender, event)
end

function AncestralTrialRewardView_ui:onTagButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTagButton2Click", pSender, event)
end

function AncestralTrialRewardView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function AncestralTrialRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.Battlefield.AncestralTrialRewardCell", 1, 3, "BattlefieldAncestralRewardCell")
end

function AncestralTrialRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AncestralTrialRewardView_ui

