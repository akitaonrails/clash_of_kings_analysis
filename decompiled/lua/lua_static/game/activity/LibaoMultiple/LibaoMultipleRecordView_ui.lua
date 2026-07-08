----------------------------
-- Author: Elex
-- Date: 2023-06-25 Sunday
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
local LibaoMultipleRecordView_ui = class("LibaoMultipleRecordView_ui")

--#ui propertys


--#function
function LibaoMultipleRecordView_ui:create(owner, viewType, paramTable)
	local ret = LibaoMultipleRecordView_ui.new()
	CustomUtility:LoadUi("LibaoMultipleRecordView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function LibaoMultipleRecordView_ui:initLang()
end

function LibaoMultipleRecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LibaoMultipleRecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LibaoMultipleRecordView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function LibaoMultipleRecordView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.LibaoMultiple.LibaoMultipleRecordCell", 1, 10, "LibaoMultipleRecordCell")
end

function LibaoMultipleRecordView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return LibaoMultipleRecordView_ui

