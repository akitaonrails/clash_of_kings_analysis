----------------------------
-- Author: Elex
-- Date: 2017-12-20 Wednesday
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
local SelectingView_ui = class("SelectingView_ui")

--#ui propertys


--#function
function SelectingView_ui:create(owner, viewType)
	local ret = SelectingView_ui.new()
	CustomUtility:LoadUi("SelectingView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function SelectingView_ui:initLang()
end

function SelectingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SelectingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SelectingView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

function SelectingView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView", "game.CommonPopup.SelectingView.SelectingCell", 1, 8, "SelectingCell")
end

function SelectingView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SelectingView_ui

