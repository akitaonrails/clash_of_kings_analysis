----------------------------
-- Author: Elex
-- Date: 2017-07-10 16:33:01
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
local CivilizationIntroduce6_ui = class("CivilizationIntroduce6_ui")

--#ui propertys


--#function
function CivilizationIntroduce6_ui:create(owner, viewType)
	local ret = CivilizationIntroduce6_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("CivilizationIntroduce6.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationIntroduce6_ui:initLang()
end

function CivilizationIntroduce6_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationIntroduce6_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationIntroduce6_ui:onReturnBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnBtnClick", pSender, event)
end

return CivilizationIntroduce6_ui

