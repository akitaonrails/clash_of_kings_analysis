----------------------------
-- Author: Elex
-- Date: 2017-07-10 17:04:04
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
local CivilizationIntroduce5_ui = class("CivilizationIntroduce5_ui")

--#ui propertys


--#function
function CivilizationIntroduce5_ui:create(owner, viewType)
	local ret = CivilizationIntroduce5_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("CivilizationIntroduce5.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationIntroduce5_ui:initLang()
end

function CivilizationIntroduce5_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationIntroduce5_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationIntroduce5_ui:onIntroBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onIntroBtn1Click", pSender, event)
end

function CivilizationIntroduce5_ui:onIntroBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onIntroBtn2Click", pSender, event)
end

function CivilizationIntroduce5_ui:onReturnBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnBtnClick", pSender, event)
end

return CivilizationIntroduce5_ui

