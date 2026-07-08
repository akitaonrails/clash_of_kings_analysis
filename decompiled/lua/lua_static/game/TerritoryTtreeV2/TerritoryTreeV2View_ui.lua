----------------------------
-- Author: Elex
-- Date: 2023-11-29 Wednesday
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
local TerritoryTreeV2View_ui = class("TerritoryTreeV2View_ui")

--#ui propertys


--#function
function TerritoryTreeV2View_ui:create(owner, viewType, paramTable)
	local ret = TerritoryTreeV2View_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerritoryTreeV2View.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TerritoryTreeV2View_ui:initLang()
end

function TerritoryTreeV2View_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerritoryTreeV2View_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerritoryTreeV2View_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function TerritoryTreeV2View_ui:onButtonExit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonExit", pSender, event)
end

function TerritoryTreeV2View_ui:onDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonate", pSender, event)
end

return TerritoryTreeV2View_ui

