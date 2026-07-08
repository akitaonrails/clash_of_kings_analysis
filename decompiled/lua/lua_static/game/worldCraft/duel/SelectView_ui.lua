----------------------------
-- Author: Elex
-- Date: 2020-06-18 Thursday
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
local SelectView_ui = class("SelectView_ui")

--#ui propertys


--#function
function SelectView_ui:create(owner, viewType, paramTable)
	local ret = SelectView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftSelectView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SelectView_ui:initLang()
	LabelSmoker:setText(self.m_nameText, "45000219")
	ButtonSmoker:setText(self.m_okBtn, "confirm")
	ButtonSmoker:setText(self.m_laterBtn, "45000217")
end

function SelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SelectView_ui:onClickOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOk", pSender, event)
end

function SelectView_ui:onClickLater(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLater", pSender, event)
end

function SelectView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.worldCraft.duel.SelectCell", 1, 4, "WorldCraftSelectCell")
end

function SelectView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SelectView_ui

