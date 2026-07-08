----------------------------
-- Author: Elex
-- Date: 2020-06-29 Monday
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
local FTDetailProps_ui = class("FTDetailProps_ui")

--#ui propertys


--#function
function FTDetailProps_ui:create(owner, viewType, paramTable)
	local ret = FTDetailProps_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTDetailProps.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTDetailProps_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9712324")
end

function FTDetailProps_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTDetailProps_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTDetailProps_ui:onClickLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLock", pSender, event)
end

return FTDetailProps_ui

