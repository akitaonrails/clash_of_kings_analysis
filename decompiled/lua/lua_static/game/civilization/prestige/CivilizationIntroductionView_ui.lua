----------------------------
-- Author: Elex
-- Date: 2017-07-10 16:33:22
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
local CivilizationIntroductionView_ui = class("CivilizationIntroductionView_ui")

--#ui propertys


--#function
function CivilizationIntroductionView_ui:create(owner, viewType)
	local ret = CivilizationIntroductionView_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("CivilizationIntroductionView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationIntroductionView_ui:initLang()
end

function CivilizationIntroductionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationIntroductionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationIntroductionView_ui:onNextBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNextBtnClick", pSender, event)
end

return CivilizationIntroductionView_ui

