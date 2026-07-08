----------------------------
-- Author: Elex
-- Date: 2017-07-10 16:32:32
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
local CivilizationIntroduce1_ui = class("CivilizationIntroduce1_ui")

--#ui propertys


--#function
function CivilizationIntroduce1_ui:create(owner, viewType)
	local ret = CivilizationIntroduce1_ui.new()
	CustomUtility:DoRes(27, true)
	CustomUtility:LoadUi("CivilizationIntroduce1.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationIntroduce1_ui:initLang()
end

function CivilizationIntroduce1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationIntroduce1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationIntroduce1_ui:onReturnBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnBtnClick", pSender, event)
end

return CivilizationIntroduce1_ui

