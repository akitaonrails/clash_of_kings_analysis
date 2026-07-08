----------------------------
-- Author: Elex
-- Date: 2025-08-18 Monday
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
local SmashGoldCoinsLibaoCell_ui = class("SmashGoldCoinsLibaoCell_ui")

--#ui propertys


--#function
function SmashGoldCoinsLibaoCell_ui:create(owner, viewType, paramTable)
	local ret = SmashGoldCoinsLibaoCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SmashGoldCoinsLibaoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SmashGoldCoinsLibaoCell_ui:initLang()
end

function SmashGoldCoinsLibaoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SmashGoldCoinsLibaoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SmashGoldCoinsLibaoCell_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

return SmashGoldCoinsLibaoCell_ui

