----------------------------
-- Author: Elex
-- Date: 2023-10-11 Wednesday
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
local ChristmasSockRecordView_ui = class("ChristmasSockRecordView_ui")

--#ui propertys


--#function
function ChristmasSockRecordView_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSockRecordView_ui.new()
	CustomUtility:LoadUi("ChristmasSockRecord.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ChristmasSockRecordView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "182107")
	LabelSmoker:setText(self.m_descTitle, "182107")
end

function ChristmasSockRecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSockRecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasSockRecordView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function ChristmasSockRecordView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.ChristmasSock.ChristmasSockRecordCell", 1, 30, "ChristmasSockeRecordCell")
end

function ChristmasSockRecordView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ChristmasSockRecordView_ui

