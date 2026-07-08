----------------------------
-- Author: Elex
-- Date: 2019-04-04 Thursday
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
local TurntableRecordView_ui = class("TurntableRecordView_ui")

--#ui propertys


--#function
function TurntableRecordView_ui:create(owner, viewType, paramTable)
	local ret = TurntableRecordView_ui.new()
	CustomUtility:LoadUi("TurntableRecordView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TurntableRecordView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "560007")
	LabelSmoker:setText(self.m_pLabelTTF52, "560008")
	LabelSmoker:setText(self.m_pLabelTTF53, "560009")
end

function TurntableRecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TurntableRecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TurntableRecordView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function TurntableRecordView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.Turntable.TurntableRecordCell", 1, 5, "TurntableRecordCell")
end

function TurntableRecordView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TurntableRecordView_ui

