----------------------------
-- Author: Elex
-- Date: 2023-11-30 Thursday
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
local TerritoryTreeV2UpgradeView_ui = class("TerritoryTreeV2UpgradeView_ui")

--#ui propertys


--#function
function TerritoryTreeV2UpgradeView_ui:create(owner, viewType, paramTable)
	local ret = TerritoryTreeV2UpgradeView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerritoryTreeV2UpgradeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TerritoryTreeV2UpgradeView_ui:initLang()
end

function TerritoryTreeV2UpgradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerritoryTreeV2UpgradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerritoryTreeV2UpgradeView_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

return TerritoryTreeV2UpgradeView_ui

