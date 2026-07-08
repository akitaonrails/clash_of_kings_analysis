----------------------------
-- Author: Elex
-- Date: 2020-06-11 Thursday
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
local FTMainNoneNode_ui = class("FTMainNoneNode_ui")

--#ui propertys


--#function
function FTMainNoneNode_ui:create(owner, viewType, paramTable)
	local ret = FTMainNoneNode_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("FTMainNoneNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTMainNoneNode_ui:initLang()
	LabelSmoker:setText(self.m_lblDetail, "660002")
	LabelSmoker:setText(self.m_noneLbl, "9712313")
end

function FTMainNoneNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTMainNoneNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTMainNoneNode_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return FTMainNoneNode_ui

