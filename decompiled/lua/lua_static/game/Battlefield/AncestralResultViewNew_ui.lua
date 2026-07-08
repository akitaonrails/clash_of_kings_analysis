----------------------------
-- Author: Elex
-- Date: 2021-04-01 Thursday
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
local AncestralResultViewNew_ui = class("AncestralResultViewNew_ui")

--#ui propertys


--#function
function AncestralResultViewNew_ui:create(owner, viewType, paramTable)
	local ret = AncestralResultViewNew_ui.new()
	CustomUtility:DoRes(512, true)
	CustomUtility:LoadUi("BattlefieldAncestralResultNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AncestralResultViewNew_ui:initLang()
end

function AncestralResultViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralResultViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralResultViewNew_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function AncestralResultViewNew_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.Battlefield.AncestralResultCellNew", 1, 8, "BattlefieldAncestralResultCellNew")
end

function AncestralResultViewNew_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AncestralResultViewNew_ui

