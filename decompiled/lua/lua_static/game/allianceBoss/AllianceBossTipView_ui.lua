----------------------------
-- Author: Elex
-- Date: 2019-01-10 Thursday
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
local AllianceBossTipView_ui = class("AllianceBossTipView_ui")

--#ui propertys


--#function
function AllianceBossTipView_ui:create(owner, viewType, paramTable)
	local ret = AllianceBossTipView_ui.new()
	CustomUtility:LoadUi("AllianceBossTipView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceBossTipView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "3200020")
end

function AllianceBossTipView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceBossTipView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceBossTipView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return AllianceBossTipView_ui

