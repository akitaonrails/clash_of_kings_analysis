----------------------------
-- Author: Elex
-- Date: 2018-10-11 Thursday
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
local AncestralTrialResultShareView_ui = class("AncestralTrialResultShareView_ui")

--#ui propertys


--#function
function AncestralTrialResultShareView_ui:create(owner, viewType, paramTable)
	local ret = AncestralTrialResultShareView_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralResultShare.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AncestralTrialResultShareView_ui:initLang()
	LabelSmoker:setText(self.m_popupTitleName, "107098")
end

function AncestralTrialResultShareView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialResultShareView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralTrialResultShareView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function AncestralTrialResultShareView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function AncestralTrialResultShareView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewReward0", "game.Battlefield.AncestralTrialResultCell", 0, 5, "BattlefieldAncestralResultCell")
	TableViewSmoker:createView(self, "m_tableViewReward1", "game.Battlefield.AncestralTrialResultCell", 0, 5, "BattlefieldAncestralResultCell")
	TableViewSmoker:createView(self, "m_tableViewReward2", "game.Battlefield.AncestralTrialResultCell", 0, 5, "BattlefieldAncestralResultCell")
end

function AncestralTrialResultShareView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AncestralTrialResultShareView_ui

