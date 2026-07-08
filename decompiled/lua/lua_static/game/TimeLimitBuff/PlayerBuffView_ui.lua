----------------------------
-- Author: Elex
-- Date: 2020-06-28 Sunday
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
local PlayerBuffView_ui = class("PlayerBuffView_ui")

--#ui propertys


--#function
function PlayerBuffView_ui:create(owner, viewType, paramTable)
	local ret = PlayerBuffView_ui.new()
	CustomUtility:LoadUi("PlayerBuffView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PlayerBuffView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "104953")
end

function PlayerBuffView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PlayerBuffView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PlayerBuffView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return PlayerBuffView_ui

