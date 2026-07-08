----------------------------
-- Author: Elex
-- Date: 2018-09-05 Wednesday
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
local AncestralTrialRecordView_ui = class("AncestralTrialRecordView_ui")

--#ui propertys


--#function
function AncestralTrialRecordView_ui:create(owner, viewType, paramTable)
	local ret = AncestralTrialRecordView_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralRecordView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AncestralTrialRecordView_ui:initLang()
end

function AncestralTrialRecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialRecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralTrialRecordView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function AncestralTrialRecordView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

function AncestralTrialRecordView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.Battlefield.AncestralTrialRecordCell", 1, 3, "BattlefieldAncestralRecordCell")
end

function AncestralTrialRecordView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AncestralTrialRecordView_ui

