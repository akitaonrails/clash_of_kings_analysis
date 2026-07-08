----------------------------
-- Author: Elex
-- Date: 2022-07-28 Thursday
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
local TerritorialWarCrystalBaseView_ui = class("TerritorialWarCrystalBaseView_ui")

--#ui propertys


--#function
function TerritorialWarCrystalBaseView_ui:create(owner, viewType, paramTable)
	local ret = TerritorialWarCrystalBaseView_ui.new()
	CustomUtility:LoadUi("TerritorialWarCrystalBaseView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TerritorialWarCrystalBaseView_ui:initLang()
end

function TerritorialWarCrystalBaseView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerritorialWarCrystalBaseView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerritorialWarCrystalBaseView_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

return TerritorialWarCrystalBaseView_ui

