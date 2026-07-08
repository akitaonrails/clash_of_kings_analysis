----------------------------
-- Author: Elex
-- Date: 2023-06-16 Friday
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
local PVEHospital_ui = class("PVEHospital_ui")

--#ui propertys


--#function
function PVEHospital_ui:create(owner, viewType, paramTable)
	local ret = PVEHospital_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVEHospital.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEHospital_ui:initLang()
end

function PVEHospital_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEHospital_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEHospital_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function PVEHospital_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function PVEHospital_ui:onClickHeal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeal", pSender, event)
end

return PVEHospital_ui

