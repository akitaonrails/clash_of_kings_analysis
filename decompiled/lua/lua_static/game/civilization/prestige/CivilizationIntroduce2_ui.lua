----------------------------
-- Author: Elex
-- Date: 2017-07-10 16:48:47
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
local CivilizationIntroduce2_ui = class("CivilizationIntroduce2_ui")

--#ui propertys


--#function
function CivilizationIntroduce2_ui:create(owner, viewType)
	local ret = CivilizationIntroduce2_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("CivilizationIntroduce2.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationIntroduce2_ui:initLang()
end

function CivilizationIntroduce2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationIntroduce2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationIntroduce2_ui:onNameButton1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNameButton1", pSender, event)
end

function CivilizationIntroduce2_ui:onNameButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNameButton2", pSender, event)
end

function CivilizationIntroduce2_ui:onNameButton3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNameButton3", pSender, event)
end

function CivilizationIntroduce2_ui:onNameButton4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNameButton4", pSender, event)
end

function CivilizationIntroduce2_ui:onNameButton5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNameButton5", pSender, event)
end

return CivilizationIntroduce2_ui

