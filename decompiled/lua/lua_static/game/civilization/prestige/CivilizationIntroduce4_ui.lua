----------------------------
-- Author: Elex
-- Date: 2017-07-10 16:57:26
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
local CivilizationIntroduce4_ui = class("CivilizationIntroduce4_ui")

--#ui propertys


--#function
function CivilizationIntroduce4_ui:create(owner, viewType)
	local ret = CivilizationIntroduce4_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(200, true)
	CustomUtility:DoRes(510, true)
	CustomUtility:LoadUi("CivilizationIntroduce4.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationIntroduce4_ui:initLang()
end

function CivilizationIntroduce4_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationIntroduce4_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationIntroduce4_ui:onIntroBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onIntroBtnClick", pSender, event)
end

function CivilizationIntroduce4_ui:onReturnBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnBtnClick", pSender, event)
end

return CivilizationIntroduce4_ui

