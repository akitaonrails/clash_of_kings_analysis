----------------------------
-- Author: Elex
-- Date: 2022-03-02 Wednesday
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
local GuideSpineDialog_ui = class("GuideSpineDialog_ui")

--#ui propertys


--#function
function GuideSpineDialog_ui:create(owner, viewType, paramTable)
	local ret = GuideSpineDialog_ui.new()
	CustomUtility:LoadUi("GuideSpineDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GuideSpineDialog_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF27, "52237222")
end

function GuideSpineDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GuideSpineDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GuideSpineDialog_ui:onClickBtnSkip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSkip", pSender, event)
end

return GuideSpineDialog_ui

