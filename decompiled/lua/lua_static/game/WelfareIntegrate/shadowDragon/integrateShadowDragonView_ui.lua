----------------------------
-- Author: Elex
-- Date: 2022-04-27 Wednesday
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
local integrateShadowDragonView_ui = class("integrateShadowDragonView_ui")

--#ui propertys


--#function
function integrateShadowDragonView_ui:create(owner, viewType, paramTable)
	local ret = integrateShadowDragonView_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("integrateShadowDragonView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateShadowDragonView_ui:initLang()
	LabelSmoker:setText(self.m_pointText, "52045086")
	LabelSmoker:setText(self.m_pLabelTTF60, "4249830")
	LabelSmoker:setText(self.m_desNameTxt, "176888")
end

function integrateShadowDragonView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateShadowDragonView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateShadowDragonView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function integrateShadowDragonView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function integrateShadowDragonView_ui:onClickSkill(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkill", pSender, event)
end

function integrateShadowDragonView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function integrateShadowDragonView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

return integrateShadowDragonView_ui

