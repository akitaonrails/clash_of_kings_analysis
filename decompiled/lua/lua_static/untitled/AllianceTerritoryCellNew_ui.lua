----------------------------
-- Author: Elex
-- Date: 2023-11-06 Monday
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
local AllianceTerritoryCellNew_ui = class("AllianceTerritoryCellNew_ui")

--#ui propertys


--#function
function AllianceTerritoryCellNew_ui:create(owner, viewType, paramTable)
	local ret = AllianceTerritoryCellNew_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AllianceTerritoryCellNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceTerritoryCellNew_ui:initLang()
end

function AllianceTerritoryCellNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceTerritoryCellNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceTerritoryCellNew_ui:OnPlaceBtnClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "OnPlaceBtnClick1", pSender, event)
end

function AllianceTerritoryCellNew_ui:OnPlaceBtnClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "OnPlaceBtnClick2", pSender, event)
end

function AllianceTerritoryCellNew_ui:OnPlaceBtnClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "OnPlaceBtnClick3", pSender, event)
end

return AllianceTerritoryCellNew_ui

