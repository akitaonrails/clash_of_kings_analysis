----------------------------
-- Author: Elex
-- Date: 2021-01-12 Tuesday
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
local MedalList_ui = class("MedalList_ui")

--#ui propertys


--#function
function MedalList_ui:create(owner, viewType, paramTable)
	local ret = MedalList_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("Honor_MedalList.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MedalList_ui:initLang()
	LabelSmoker:setText(self.m_lblDesc, "137402")
	LabelSmoker:setText(self.m_titleTxt, "137402")
end

function MedalList_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MedalList_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MedalList_ui:onClickHonor(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHonor", pSender, event)
end

return MedalList_ui

