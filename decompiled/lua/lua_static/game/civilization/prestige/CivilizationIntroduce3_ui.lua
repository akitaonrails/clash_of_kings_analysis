----------------------------
-- Author: Elex
-- Date: 2017-07-10 16:50:25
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
local CivilizationIntroduce3_ui = class("CivilizationIntroduce3_ui")

--#ui propertys


--#function
function CivilizationIntroduce3_ui:create(owner, viewType)
	local ret = CivilizationIntroduce3_ui.new()
	CustomUtility:DoRes(204, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("CivilizationIntroduce3.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationIntroduce3_ui:initLang()
end

function CivilizationIntroduce3_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationIntroduce3_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationIntroduce3_ui:onArmyBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onArmyBtn1", pSender, event)
end

function CivilizationIntroduce3_ui:onArmyBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onArmyBtn2", pSender, event)
end

function CivilizationIntroduce3_ui:onArmyBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onArmyBtn3", pSender, event)
end

function CivilizationIntroduce3_ui:onArmyBtn4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onArmyBtn4", pSender, event)
end

function CivilizationIntroduce3_ui:onReturnBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnBtnClick", pSender, event)
end

return CivilizationIntroduce3_ui

