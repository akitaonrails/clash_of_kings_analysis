----------------------------
-- Author: Elex
-- Date: 2022-01-19 Wednesday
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
local ServerUpdateView_ui = class("ServerUpdateView_ui")

--#ui propertys


--#function
function ServerUpdateView_ui:create(owner, viewType, paramTable)
	local ret = ServerUpdateView_ui.new()
	CustomUtility:LoadUi("ServerUpdateViewNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ServerUpdateView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "102996")
end

function ServerUpdateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ServerUpdateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ServerUpdateView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return ServerUpdateView_ui

