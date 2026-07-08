----------------------------
-- Author: Elex
-- Date: 2021-04-08 Thursday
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
local CrownAndArmedEntrance_ui = class("CrownAndArmedEntrance_ui")

--#ui propertys


--#function
function CrownAndArmedEntrance_ui:create(owner, viewType, paramTable)
	local ret = CrownAndArmedEntrance_ui.new()
	CustomUtility:LoadUi("CrownAndArmedEntrance.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CrownAndArmedEntrance_ui:initLang()
	ButtonSmoker:setText(self.m_crownEnterBtn, "5600026")
	ButtonSmoker:setText(self.m_armedEnterBtn, "132234")
end

function CrownAndArmedEntrance_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrownAndArmedEntrance_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CrownAndArmedEntrance_ui:onClickCrownEnterBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCrownEnterBtn", pSender, event)
end

function CrownAndArmedEntrance_ui:onClickArmedEnterBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickArmedEnterBtn", pSender, event)
end

return CrownAndArmedEntrance_ui

