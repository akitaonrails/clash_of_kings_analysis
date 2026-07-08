----------------------------
-- Author: Elex
-- Date: 2026-03-17 Tuesday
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
local BuildUpgradeViewLuaCell_ui = class("BuildUpgradeViewLuaCell_ui")

--#ui propertys


--#function
function BuildUpgradeViewLuaCell_ui:create(owner, viewType, paramTable)
	local ret = BuildUpgradeViewLuaCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BuildUpgradeViewLuaCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BuildUpgradeViewLuaCell_ui:initLang()
end

function BuildUpgradeViewLuaCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BuildUpgradeViewLuaCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BuildUpgradeViewLuaCell_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

function BuildUpgradeViewLuaCell_ui:onClickSwichBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSwichBtn", pSender, event)
end

return BuildUpgradeViewLuaCell_ui

