----------------------------
-- Author: Elex
-- Date: 2023-02-23 Thursday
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
local TerritorialWarCastleView_ui = class("TerritorialWarCastleView_ui")

--#ui propertys


--#function
function TerritorialWarCastleView_ui:create(owner, viewType, paramTable)
	local ret = TerritorialWarCastleView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerritorialWarCastleView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TerritorialWarCastleView_ui:initLang()
end

function TerritorialWarCastleView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerritorialWarCastleView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerritorialWarCastleView_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

function TerritorialWarCastleView_ui:onFuncClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFuncClick", pSender, event)
end

return TerritorialWarCastleView_ui

