----------------------------
-- Author: Elex
-- Date: 2019-01-22 Tuesday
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
local TrainingTroopsInfoView_ui = class("TrainingTroopsInfoView_ui")

--#ui propertys


--#function
function TrainingTroopsInfoView_ui:create(owner, viewType, paramTable)
	local ret = TrainingTroopsInfoView_ui.new()
	CustomUtility:LoadUi("TrainingTroopsInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TrainingTroopsInfoView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "182107")
end

function TrainingTroopsInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TrainingTroopsInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TrainingTroopsInfoView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function TrainingTroopsInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.Training.troops.TrainingTroopsInfoCell", 1, 30, "TrainingTroopsInfoCell")
end

function TrainingTroopsInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TrainingTroopsInfoView_ui

