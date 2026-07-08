----------------------------
-- Author: Elex
-- Date: 2021-03-29 Monday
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
local HeroBadgeMountView_ui = class("HeroBadgeMountView_ui")

--#ui propertys


--#function
function HeroBadgeMountView_ui:create(owner, viewType, paramTable)
	local ret = HeroBadgeMountView_ui.new()
	CustomUtility:LoadUi("HeroBadgeMountView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroBadgeMountView_ui:initLang()
	ButtonSmoker:setText(self.m_btnMount, "221265")
	ButtonSmoker:setText(self.m_btnDismount, "119003")
end

function HeroBadgeMountView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBadgeMountView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroBadgeMountView_ui:onClickMount(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMount", pSender, event)
end

function HeroBadgeMountView_ui:onClickDismount(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDismount", pSender, event)
end

function HeroBadgeMountView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return HeroBadgeMountView_ui

