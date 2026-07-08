----------------------------
-- Author: Elex
-- Date: 2019-11-04 Monday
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
local AllianceDuelGiveRewardRecordView_ui = class("AllianceDuelGiveRewardRecordView_ui")

--#ui propertys


--#function
function AllianceDuelGiveRewardRecordView_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelGiveRewardRecordView_ui.new()
	CustomUtility:LoadUi("AllianceDuelGiveRewardRecordView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceDuelGiveRewardRecordView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "623948")
end

function AllianceDuelGiveRewardRecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelGiveRewardRecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelGiveRewardRecordView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function AllianceDuelGiveRewardRecordView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.AllianceDuel.AllianceDuelGiveRewardRecordCell", 1, 5, "AllianceDuelGiveRewardRecordCell")
end

function AllianceDuelGiveRewardRecordView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceDuelGiveRewardRecordView_ui

